/*******************************************************************************
 * Copyright 2019 Microchip FPGA Embedded Systems Solutions.
 *
 * SPDX-License-Identifier: MIT
 *
 * @file u54_1.c
 * @author Abhishek
 * @brief PolarFire SoC Parallel LCD + IMX219 Camera Controller (GUI-controlled)
 *
 */

#include <stddef.h>
#include <stdint.h>
#include "mpfs_hal/mss_hal.h"
#include "drivers/mss/mss_mmuart/mss_uart.h"
#include "drivers/mss/mss_gpio/mss_gpio.h"
#include "drivers/mss/mss_i2c/mss_i2c.h"
#include "inc/common.h"
#include "inc/uart_mapping.h"

extern struct mss_uart_instance *p_uartmap_u54_1;

/* UART command parser buffers ("!<cmd>\n") */
#define RX_BUFF_SIZE  32U
#define CMD_BUFF_SIZE 24U

static uint8_t g_rx_buff[RX_BUFF_SIZE];
static char g_cmd_buf[CMD_BUFF_SIZE];
static uint8_t g_cmd_len    = 0U;
static uint8_t g_cmd_active = 0U;

/* Runtime state */
static uint16_t g_chip_id      = 0U;
static uint8_t g_stream_active = 0U;
static uint8_t g_live_preview  = 0U;
static uint8_t g_showing_cam   = 0U;

/* RGB565 colors for panel color bars */
#define COLOR_BLACK   0x0000U
#define COLOR_WHITE   0xFFFFU
#define COLOR_RED     0xF800U
#define COLOR_GREEN   0x07E0U
#define COLOR_BLUE    0x001FU
#define COLOR_YELLOW  0xFFE0U
#define COLOR_CYAN    0x07FFU
#define COLOR_MAGENTA 0xF81FU

/* Parallel LCD geometry & AXI SRAM framebuffer */
#define DISPLAY_WIDTH  480U
#define DISPLAY_HEIGHT 320U
#define LCD_FB_BASE    0x60080000UL

static volatile uint32_t *const g_lcd_fb = (volatile uint32_t *)LCD_FB_BASE;

/* IMX219 GPIO & I2C1 interface */
#define CAM_EN_GPIO_INST        GPIO2_LO
#define CAM_EN_GPIO_PIN         MSS_GPIO_15
#define CAM_I2C_INST            (&g_mss_i2c1_lo)
#define MASTER_SER_ADDR         0x21U
#define IMX219_I2C_ADDR         0x10U
#define IMX219_CHIP_ID_EXPECTED 0x0219U

/* Camera DDR4 FB0 base (SEG0_0 coherent alias) & line stride (c_LINE_GAP = 0x2000) */
#define CAM_DDR_READ_BASE     0x88000000UL
#define CAM_LINE_STRIDE_WORDS (0x2000U / 4U)

/* Software ISP parameters (Q8 fixed-point gains: 256 = 1.00x) */
#define CAM_BLACK_LEVEL  16
#define ISP_GAIN_MIN     128
#define ISP_GAIN_MAX     768
#define ISP_DEFAULT_WB_R 410
#define ISP_DEFAULT_WB_G 272
#define ISP_DEFAULT_WB_B 272

static int32_t g_wb_r      = ISP_DEFAULT_WB_R;
static int32_t g_wb_g      = ISP_DEFAULT_WB_G;
static int32_t g_wb_b      = ISP_DEFAULT_WB_B;
static uint8_t g_use_ccm   = 1U;
static uint8_t g_use_gamma = 1U;
static uint8_t g_h_flip    = 1U;
static uint8_t g_gamma_lut[256];

typedef struct
{
    uint16_t reg;
    uint8_t val;
} imx219_reg_t;

/* IMX219 1280x720 RAW10, 2-lane CSI-2, 24 MHz EXTCLK */
static const imx219_reg_t g_imx219_init_720p_raw10[] =
{
    /* Startup sequence */
    {0x30EB, 0x05}, {0x30EB, 0x0C}, {0x300A, 0xFF},
    {0x300B, 0xFF}, {0x30EB, 0x05}, {0x30EB, 0x09},

    /* 2-lane CSI-2, manual D-PHY, 24.0 MHz EXTCLK */
    {0x0114, 0x01}, {0x0128, 0x01}, {0x012A, 0x18}, {0x012B, 0x00},

    /* Manual D-PHY timings (448 Mbps/lane) */
    {0x0118, 0x00}, {0x0119, 0xAF}, /* TCLK_POST  */
    {0x011A, 0x00}, {0x011B, 0x3F}, /* THS_PREP   */
    {0x011C, 0x00}, {0x011D, 0x77}, /* THS_ZERO   */
    {0x011E, 0x00}, {0x011F, 0x3F}, /* THS_TRAIL  */
    {0x0120, 0x00}, {0x0121, 0x3F}, /* TCLK_TRAIL */
    {0x0122, 0x00}, {0x0123, 0x3F}, /* TCLK_PREP  */
    {0x0124, 0x00}, {0x0125, 0xEF}, /* TCLK_ZERO  */
    {0x0126, 0x00}, {0x0127, 0x2F}, /* TLPX       */

    /* Frame length = 1763, Line length = 3448 (~14.7 fps) */
    {0x0160, 0x06}, {0x0161, 0xE3}, {0x0162, 0x0D}, {0x0163, 0x78},

    /* 1280x720 center crop (X_STA=1000, X_END=2279, Y_STA=872, Y_END=1591) */
    {0x0164, 0x03}, {0x0165, 0xE8},
    {0x0166, 0x08}, {0x0167, 0xE7},
    {0x0168, 0x03}, {0x0169, 0x68},
    {0x016A, 0x06}, {0x016B, 0x37},
    {0x016C, 0x05}, {0x016D, 0x00}, /* X_OUTPUT_SIZE = 1280 */
    {0x016E, 0x02}, {0x016F, 0xD0}, /* Y_OUTPUT_SIZE = 720  */

    {0x0170, 0x01}, {0x0171, 0x01}, {0x0172, 0x00},
    {0x0174, 0x00}, {0x0175, 0x00}, {0x0176, 0x00}, {0x0177, 0x00},

    /* RAW10 data format */
    {0x018C, 0x0A}, {0x018D, 0x0A},

    /* Exposure & gain */
    {0x015A, 0x04}, {0x015B, 0x00},
    {0x0157, 0xC0}, {0x0158, 0x01}, {0x0159, 0x00},

    /* PLL: 24/3 = 8 MHz; VT/OP = 448 MHz (448 Mbps/lane) */
    {0x0301, 0x0A}, {0x0303, 0x01}, {0x0304, 0x03}, {0x0305, 0x03},
    {0x0306, 0x00}, {0x0307, 0x38},
    {0x0309, 0x0A}, {0x030B, 0x01}, {0x030C, 0x00}, {0x030D, 0x38},

    /* Test pattern off */
    {0x0600, 0x00}, {0x0601, 0x00},

    /* Sony IMX219 analog / D-PHY init registers */
    {0x455E, 0x00}, {0x471E, 0x4B}, {0x4767, 0x0F}, {0x4750, 0x14},
    {0x4540, 0x00}, {0x47B4, 0x14}, {0x4713, 0x30}, {0x478B, 0x10},
    {0x478F, 0x10}, {0x4793, 0x10}, {0x4797, 0x0E}, {0x479B, 0x0E},
};

/* ============================================================================
 * Minimal UART & Math Helpers
 * ========================================================================== */
static void uart_puts(const char *s)
{
    MSS_UART_polled_tx_string(p_uartmap_u54_1, (const uint8_t *)s);
}

static void uart_put_hex(uint32_t val, uint8_t digits)
{
    static const char hex[] = "0123456789ABCDEF";
    char buf[9];

    if (digits > 8U)
    {
        digits = 8U;
    }
    for (int i = (int)digits - 1; i >= 0; i--)
    {
        buf[i] = hex[val & 0xFU];
        val >>= 4U;
    }
    buf[digits] = '\0';
    uart_puts(buf);
}

static void uart_put_dec(uint32_t val)
{
    char rev[11];
    char out[11];
    uint32_t n = 0U;

    if (val == 0U)
    {
        uart_puts("0");
        return;
    }
    while (val > 0U)
    {
        rev[n++] = (char)('0' + (val % 10U));
        val /= 10U;
    }
    for (uint32_t i = 0U; i < n; i++)
    {
        out[i] = rev[n - 1U - i];
    }
    out[n] = '\0';
    uart_puts(out);
}

static uint32_t parse_u32(const char *s, uint8_t *ok)
{
    uint32_t val  = 0U;
    uint8_t found = 0U;

    while ((*s == ' ') || (*s == '='))
    {
        s++;
    }
    while ((*s >= '0') && (*s <= '9'))
    {
        val = (val * 10U) + (uint32_t)(*s - '0');
        found = 1U;
        s++;
    }

    *ok = found;
    return val;
}

static inline int32_t clamp_gain(int32_t g)
{
    if (g < ISP_GAIN_MIN) return ISP_GAIN_MIN;
    if (g > ISP_GAIN_MAX) return ISP_GAIN_MAX;
    return g;
}

static inline uint8_t clamp_u8(int32_t v)
{
    if (v < 0)   return 0U;
    if (v > 255) return 255U;
    return (uint8_t)v;
}

static void delay_approx_ms(uint32_t ms)
{
    for (uint32_t m = 0U; m < ms; m++)
    {
        for (volatile uint32_t i = 0U; i < 60000U; i++)
        {
            __asm volatile("nop");
        }
    }
}

/* ============================================================================
 * GUI Telemetry
 * ========================================================================== */
static void cam_print_state(void)
{
    uart_puts("[STATE] LIVE=");
    uart_put_dec((uint32_t)g_live_preview);
    uart_puts(" STREAM=");
    uart_put_dec((uint32_t)g_stream_active);
    uart_puts(" CHIP=0x");
    uart_put_hex((uint32_t)g_chip_id, 4U);
    uart_puts("\r\n");
}

static void cam_print_isp_status(void)
{
    uart_puts("[ISP] R=");
    uart_put_dec((uint32_t)g_wb_r);
    uart_puts(" G=");
    uart_put_dec((uint32_t)g_wb_g);
    uart_puts(" B=");
    uart_put_dec((uint32_t)g_wb_b);
    uart_puts(" CCM=");
    uart_put_dec((uint32_t)g_use_ccm);
    uart_puts(" GAMMA=");
    uart_put_dec((uint32_t)g_use_gamma);
    uart_puts(" HFLIP=");
    uart_put_dec((uint32_t)g_h_flip);
    uart_puts("\r\n");
}

/* ============================================================================
 * LCD Color Bars
 * ========================================================================== */
static void draw_color_bars(void)
{
    static const uint16_t palette[8] = {
        COLOR_WHITE, COLOR_YELLOW, COLOR_CYAN, COLOR_GREEN,
        COLOR_MAGENTA, COLOR_RED, COLOR_BLUE, COLOR_BLACK
    };
    uint32_t word_index = 0U;

    for (uint32_t band = 0U; band < 8U; band++)
    {
        uint32_t color_word = ((uint32_t)palette[band] << 16U) | (uint32_t)palette[band];
        for (uint32_t i = 0U; i < 9600U; i++)
        {
            g_lcd_fb[word_index++] = color_word;
        }
    }

    __asm volatile("fence" ::: "memory");
}

/* ============================================================================
 * Software ISP & DDR4 YUYV -> LCD RGB565 Renderer
 * ========================================================================== */
static void cam_init_gamma_lut(void)
{
    static const uint8_t kx[] = {
        0U, 2U, 4U, 8U, 16U, 32U, 48U, 64U, 80U, 96U,
        112U, 128U, 144U, 160U, 176U, 192U, 208U, 224U, 240U, 255U
    };
    static const uint8_t ky[] = {
        0U, 21U, 34U, 50U, 71U, 99U, 120U, 137U, 152U, 165U,
        177U, 188U, 198U, 207U, 216U, 225U, 233U, 241U, 248U, 255U
    };
    const uint32_t segs = (uint32_t)(sizeof(kx) / sizeof(kx[0])) - 1U;

    for (uint32_t s = 0U; s < segs; s++)
    {
        uint32_t x0 = kx[s], x1 = kx[s + 1U];
        uint32_t y0 = ky[s], y1 = ky[s + 1U];
        uint32_t dx = x1 - x0;

        for (uint32_t x = x0; x <= x1; x++)
        {
            g_gamma_lut[x] = (uint8_t)(y0 + (((x - x0) * (y1 - y0) + (dx >> 1U)) / dx));
        }
    }
}

static inline uint16_t ycbcr_to_rgb565(uint8_t y, uint8_t cb, uint8_t cr)
{
    int32_t c = (int32_t)y - 16;
    int32_t d = (int32_t)cb - 128;
    int32_t e = (int32_t)cr - 128;

    int32_t r = (int32_t)clamp_u8((298 * c + 409 * e + 128) >> 8);
    int32_t g = (int32_t)clamp_u8((298 * c - 100 * d - 208 * e + 128) >> 8);
    int32_t b = (int32_t)clamp_u8((298 * c + 516 * d + 128) >> 8);

    r = (r > CAM_BLACK_LEVEL) ? (r - CAM_BLACK_LEVEL) : 0;
    g = (g > CAM_BLACK_LEVEL) ? (g - CAM_BLACK_LEVEL) : 0;
    b = (b > CAM_BLACK_LEVEL) ? (b - CAM_BLACK_LEVEL) : 0;

    r = (r * g_wb_r) >> 8;
    g = (g * g_wb_g) >> 8;
    b = (b * g_wb_b) >> 8;

    if (g_use_ccm != 0U)
    {
        int32_t rc = (422 * r - 128 * g -  38 * b + 128) >> 8;
        int32_t gc = (-64 * r + 371 * g -  51 * b + 128) >> 8;
        int32_t bc = (-13 * r - 128 * g + 397 * b + 128) >> 8;
        r = (int32_t)clamp_u8(rc);
        g = (int32_t)clamp_u8(gc);
        b = (int32_t)clamp_u8(bc);
    }
    else
    {
        r = (int32_t)clamp_u8(r);
        g = (int32_t)clamp_u8(g);
        b = (int32_t)clamp_u8(b);
    }

    uint8_t rg = (g_use_gamma != 0U) ? g_gamma_lut[r] : (uint8_t)r;
    uint8_t gg = (g_use_gamma != 0U) ? g_gamma_lut[g] : (uint8_t)g;
    uint8_t bg = (g_use_gamma != 0U) ? g_gamma_lut[b] : (uint8_t)b;

    return (uint16_t)((((uint32_t)rg & 0xF8U) << 8U) |
                      (((uint32_t)gg & 0xFCU) << 3U) |
                      (((uint32_t)bg & 0xF8U) >> 3U));
}

static inline uint16_t sample_yuyv_rgb565(const volatile uint32_t *row, uint32_t src_x)
{
    uint32_t w = row[src_x >> 1U];
    uint8_t y  = (uint8_t)((src_x & 1U) ? ((w >> 16U) & 0xFFU) : (w & 0xFFU));
    uint8_t cb = (uint8_t)((w >> 8U) & 0xFFU);
    uint8_t cr = (uint8_t)((w >> 24U) & 0xFFU);
    return ycbcr_to_rgb565(y, cb, cr);
}

static void cam_auto_white_balance(uint32_t fb_base)
{
    const volatile uint32_t *src = (const volatile uint32_t *)(uintptr_t)fb_base;
    uint64_t sum_r = 0U, sum_g = 0U, sum_b = 0U;

    for (uint32_t y = 280U; y < 440U; y += 2U)
    {
        const volatile uint32_t *row = src + (y * CAM_LINE_STRIDE_WORDS);
        for (uint32_t x = 512U; x < 768U; x += 2U)
        {
            uint32_t w = row[x >> 1U];
            int32_t c  = (int32_t)(w & 0xFFU) - 16;
            int32_t d  = (int32_t)((w >> 8U) & 0xFFU) - 128;
            int32_t e  = (int32_t)((w >> 24U) & 0xFFU) - 128;

            int32_t r = (int32_t)clamp_u8((298 * c + 409 * e + 128) >> 8) - CAM_BLACK_LEVEL;
            int32_t g = (int32_t)clamp_u8((298 * c - 100 * d - 208 * e + 128) >> 8) - CAM_BLACK_LEVEL;
            int32_t b = (int32_t)clamp_u8((298 * c + 516 * d + 128) >> 8) - CAM_BLACK_LEVEL;

            if (r > 0) sum_r += (uint64_t)r;
            if (g > 0) sum_g += (uint64_t)g;
            if (b > 0) sum_b += (uint64_t)b;
        }
    }

    if ((sum_r > 1024U) && (sum_g > 1024U) && (sum_b > 1024U))
    {
        g_wb_r = clamp_gain((int32_t)((sum_g * (uint64_t)g_wb_g) / sum_r));
        g_wb_b = clamp_gain((int32_t)((sum_g * (uint64_t)g_wb_g) / sum_b));
    }

    cam_print_isp_status();
}

static void cam_render_frame_to_lcd(uint32_t fb_base)
{
    const volatile uint32_t *src = (const volatile uint32_t *)(uintptr_t)fb_base;

    for (uint32_t dy = 0U; dy < DISPLAY_HEIGHT; dy++)
    {
        uint32_t src_y = (dy * 9U) / 4U;
        const volatile uint32_t *row = src + (src_y * CAM_LINE_STRIDE_WORDS);
        volatile uint32_t *out = g_lcd_fb + (dy * (DISPLAY_WIDTH / 2U));

        for (uint32_t dx = 0U; dx < DISPLAY_WIDTH; dx += 2U)
        {
            uint32_t sx0 = (dx * 8U) / 3U;
            uint32_t sx1 = ((dx + 1U) * 8U) / 3U;

            if (g_h_flip != 0U)
            {
                sx0 = 1279U - sx0;
                sx1 = 1279U - sx1;
            }

            uint16_t p0 = sample_yuyv_rgb565(row, sx0);
            uint16_t p1 = sample_yuyv_rgb565(row, sx1);
            out[dx >> 1U] = ((uint32_t)p1 << 16U) | (uint32_t)p0;
        }
    }

    __asm volatile("fence" ::: "memory");
}

/* ============================================================================
 * IMX219 I2C1 Control
 * ========================================================================== */
static void cam_i2c1_init(void)
{
    MSS_I2C_init(CAM_I2C_INST, MASTER_SER_ADDR, MSS_I2C_PCLK_DIV_960);
}

static mss_i2c_status_t cam_i2c1_wait_done(void)
{
    uint32_t timeout = 2000000U;
    mss_i2c_status_t status;

    do
    {
        status = MSS_I2C_get_status(CAM_I2C_INST);
        timeout--;
    } while ((status == MSS_I2C_IN_PROGRESS) && (timeout > 0U));

    if (timeout == 0U)
    {
        PLIC_DisableIRQ(I2C1_MAIN_PLIC);
        cam_i2c1_init();
        PLIC_EnableIRQ(I2C1_MAIN_PLIC);
        return MSS_I2C_TIMED_OUT;
    }

    return status;
}

static mss_i2c_status_t imx219_write_reg(uint16_t reg, uint8_t val)
{
    uint8_t tx_buf[3] = {
        (uint8_t)((reg >> 8U) & 0xFFU),
        (uint8_t)(reg & 0xFFU),
        val
    };

    MSS_I2C_write(CAM_I2C_INST, IMX219_I2C_ADDR, tx_buf, 3U, MSS_I2C_RELEASE_BUS);
    return cam_i2c1_wait_done();
}

static mss_i2c_status_t imx219_read_reg(uint16_t reg, uint8_t *val)
{
    uint8_t addr_buf[2] = {
        (uint8_t)((reg >> 8U) & 0xFFU),
        (uint8_t)(reg & 0xFFU)
    };

    MSS_I2C_write_read(CAM_I2C_INST, IMX219_I2C_ADDR, addr_buf, 2U, val, 1U, MSS_I2C_RELEASE_BUS);
    return cam_i2c1_wait_done();
}

static uint8_t imx219_probe_id(void)
{
    uint8_t id_hi = 0U, id_lo = 0U;

    if ((imx219_read_reg(0x0000U, &id_hi) != MSS_I2C_SUCCESS) ||
        (imx219_read_reg(0x0001U, &id_lo) != MSS_I2C_SUCCESS))
    {
        g_chip_id = 0U;
        uart_puts("[CAM] IMX219 I2C1 probe failed.\r\n");
        return 0U;
    }

    g_chip_id = ((uint16_t)id_hi << 8U) | (uint16_t)id_lo;
    uart_puts("[CAM] IMX219 Chip ID = 0x");
    uart_put_hex((uint32_t)g_chip_id, 4U);
    if (g_chip_id == IMX219_CHIP_ID_EXPECTED)
    {
        uart_puts(" (OK)\r\n");
        return 1U;
    }

    uart_puts(" (ERR)\r\n");
    return 0U;
}

static uint8_t imx219_init_and_start(void)
{
    if (!imx219_probe_id())
    {
        g_stream_active = 0U;
        return 0U;
    }

    /* Software reset and enter standby */
    (void)imx219_write_reg(0x0103U, 0x01U);
    delay_approx_ms(10U);
    if (imx219_write_reg(0x0100U, 0x00U) != MSS_I2C_SUCCESS)
    {
        uart_puts("[CAM] Standby failed.\r\n");
        g_stream_active = 0U;
        return 0U;
    }

    const uint32_t count = (uint32_t)(sizeof(g_imx219_init_720p_raw10) /
                                      sizeof(g_imx219_init_720p_raw10[0]));
    for (uint32_t i = 0U; i < count; i++)
    {
        if (imx219_write_reg(g_imx219_init_720p_raw10[i].reg,
                             g_imx219_init_720p_raw10[i].val) != MSS_I2C_SUCCESS)
        {
            uart_puts("[CAM] Init write failed at 0x");
            uart_put_hex(g_imx219_init_720p_raw10[i].reg, 4U);
            uart_puts("\r\n");
            g_stream_active = 0U;
            return 0U;
        }
    }

    if (imx219_write_reg(0x0100U, 0x01U) != MSS_I2C_SUCCESS)
    {
        uart_puts("[CAM] Stream start failed.\r\n");
        g_stream_active = 0U;
        return 0U;
    }

    g_stream_active = 1U;
    uart_puts("[CAM] Initialized and streaming (1280x720 RAW10, 2-lane).\r\n");
    return 1U;
}

/* ============================================================================
 * GUI Command Dispatcher ("!<cmd>\n")
 *   !1          Display Color Bar       !W          Auto White Balance
 *   !2          Show 1 Frame            !R<val>     Red WB gain (128..768)
 *   !3          Live                    !G<val>     Green WB gain (128..768)
 *   !4          Stop Live               !B<val>     Blue WB gain (128..768)
 *   !S          Sync [STATE] & [ISP]    !C<0|1>     3x3 CCM enable
 *   !D          Reset ISP defaults      !Y<0|1>     sRGB Gamma LUT enable
 *                                       !M<0|1>     Horizontal Un-Mirror
 * ========================================================================== */
static void refresh_if_still_cam(void)
{
    if ((g_showing_cam != 0U) && (g_live_preview == 0U))
    {
        cam_render_frame_to_lcd((uint32_t)CAM_DDR_READ_BASE);
    }
}

static void handle_gui_command(const char *cmd)
{
    uint8_t ok = 0U;
    uint32_t val;

    switch (cmd[0])
    {
    case '1': /* Display Color Bar */
        g_live_preview = 0U;
        g_showing_cam  = 0U;
        draw_color_bars();
        uart_puts("[LCD] Color bars displayed.\r\n");
        cam_print_state();
        break;

    case '2': /* Show 1 Frame */
        g_live_preview = 0U;
        if (g_stream_active == 0U)
        {
            (void)imx219_init_and_start();
            delay_approx_ms(120U);
        }
        cam_render_frame_to_lcd((uint32_t)CAM_DDR_READ_BASE);
        g_showing_cam = 1U;
        uart_puts("[CAM] Single frame captured to LCD.\r\n");
        cam_print_state();
        break;

    case '3': /* Live */
        if (g_stream_active == 0U)
        {
            (void)imx219_init_and_start();
        }
        g_live_preview = 1U;
        g_showing_cam  = 1U;
        uart_puts("[CAM] Live preview started.\r\n");
        cam_print_state();
        break;

    case '4': /* Stop Live */
        g_live_preview = 0U;
        uart_puts("[CAM] Live preview stopped.\r\n");
        cam_print_state();
        break;

    case 'W': case 'w': /* Auto White Balance */
        cam_auto_white_balance((uint32_t)CAM_DDR_READ_BASE);
        refresh_if_still_cam();
        break;

    case 'R': case 'r':
        val = parse_u32(&cmd[1], &ok);
        if (ok != 0U)
        {
            g_wb_r = clamp_gain((int32_t)val);
            cam_print_isp_status();
            refresh_if_still_cam();
        }
        break;

    case 'G': case 'g':
        val = parse_u32(&cmd[1], &ok);
        if (ok != 0U)
        {
            g_wb_g = clamp_gain((int32_t)val);
            cam_print_isp_status();
            refresh_if_still_cam();
        }
        break;

    case 'B': case 'b':
        val = parse_u32(&cmd[1], &ok);
        if (ok != 0U)
        {
            g_wb_b = clamp_gain((int32_t)val);
            cam_print_isp_status();
            refresh_if_still_cam();
        }
        break;

    case 'C': case 'c':
        val = parse_u32(&cmd[1], &ok);
        if (ok != 0U)
        {
            g_use_ccm = (val != 0U) ? 1U : 0U;
            cam_print_isp_status();
            refresh_if_still_cam();
        }
        break;

    case 'Y': case 'y':
        val = parse_u32(&cmd[1], &ok);
        if (ok != 0U)
        {
            g_use_gamma = (val != 0U) ? 1U : 0U;
            cam_print_isp_status();
            refresh_if_still_cam();
        }
        break;

    case 'M': case 'm':
        val = parse_u32(&cmd[1], &ok);
        if (ok != 0U)
        {
            g_h_flip = (val != 0U) ? 1U : 0U;
            cam_print_isp_status();
            refresh_if_still_cam();
        }
        break;

    case 'D': case 'd': /* Reset ISP defaults */
        g_wb_r      = ISP_DEFAULT_WB_R;
        g_wb_g      = ISP_DEFAULT_WB_G;
        g_wb_b      = ISP_DEFAULT_WB_B;
        g_use_ccm   = 1U;
        g_use_gamma = 1U;
        g_h_flip    = 1U;
        cam_print_isp_status();
        refresh_if_still_cam();
        break;

    case 'S': case 's': /* Sync GUI state */
        cam_print_state();
        cam_print_isp_status();
        break;

    default:
        break;
    }
}

static void uart_poll_and_dispatch(void)
{
    size_t rx_len = MSS_UART_get_rx(p_uartmap_u54_1, g_rx_buff, sizeof(g_rx_buff));

    while (rx_len > 0U)
    {
        for (size_t i = 0U; i < rx_len; i++)
        {
            uint8_t ch = g_rx_buff[i];

            if (g_cmd_active != 0U)
            {
                if ((ch == (uint8_t)'\r') || (ch == (uint8_t)'\n'))
                {
                    g_cmd_buf[g_cmd_len] = '\0';
                    g_cmd_active = 0U;
                    g_cmd_len    = 0U;
                    handle_gui_command(g_cmd_buf);
                }
                else if (g_cmd_len < (CMD_BUFF_SIZE - 1U))
                {
                    g_cmd_buf[g_cmd_len++] = (char)ch;
                }
                else
                {
                    g_cmd_active = 0U;
                    g_cmd_len    = 0U;
                }
            }
            else if (ch == (uint8_t)'!')
            {
                g_cmd_active = 1U;
                g_cmd_len    = 0U;
            }
        }

        rx_len = MSS_UART_get_rx(p_uartmap_u54_1, g_rx_buff, sizeof(g_rx_buff));
    }
}

/* ============================================================================
 * Main Application Entry (u54_1)
 * ========================================================================== */
void u54_1(void)
{
    clear_soft_interrupt();
    set_csr(mie, MIP_MSIP);

#if (IMAGE_LOADED_BY_BOOTLOADER == 0)
    do
    {
        __asm("wfi");
    } while (0 == (read_csr(mip) & MIP_MSIP));

    clear_soft_interrupt();
#endif

    (void)mss_config_clk_rst(MSS_PERIPH_MMUART_U54_1, (uint8_t)1, PERIPHERAL_ON);
    (void)mss_config_clk_rst(MSS_PERIPH_GPIO2, (uint8_t)MPFS_HAL_FIRST_HART, PERIPHERAL_ON);
    (void)mss_config_clk_rst(MSS_PERIPH_I2C1, (uint8_t)MPFS_HAL_FIRST_HART, PERIPHERAL_ON);
    (void)mss_config_clk_rst(MSS_PERIPH_FIC0, (uint8_t)1, PERIPHERAL_ON);
    (void)mss_config_clk_rst(MSS_PERIPH_FIC2, (uint8_t)1, PERIPHERAL_ON);

    MSS_UART_init(p_uartmap_u54_1,
                  MSS_UART_115200_BAUD,
                  MSS_UART_DATA_8_BITS | MSS_UART_NO_PARITY | MSS_UART_ONE_STOP_BIT);

    cam_init_gamma_lut();
    draw_color_bars();

    /* Configure camera enable pin (GPIO2_15) and I2C1 interrupt path */
    MSS_GPIO_init(CAM_EN_GPIO_INST);
    MSS_GPIO_config(CAM_EN_GPIO_INST, CAM_EN_GPIO_PIN, MSS_GPIO_OUTPUT_MODE);
    cam_i2c1_init();

    PLIC_init();
    PLIC_SetPriority(I2C1_MAIN_PLIC, 2U);
    PLIC_EnableIRQ(I2C1_MAIN_PLIC);
    set_csr(mie, MIP_MEIP);
    __enable_irq();

    /* Power-up / reset pulse on GPIO2_15 */
    MSS_GPIO_set_output(CAM_EN_GPIO_INST, CAM_EN_GPIO_PIN, 1U);
    delay_approx_ms(20U);
    MSS_GPIO_set_output(CAM_EN_GPIO_INST, CAM_EN_GPIO_PIN, 0U);
    delay_approx_ms(20U);
    MSS_GPIO_set_output(CAM_EN_GPIO_INST, CAM_EN_GPIO_PIN, 1U);
    delay_approx_ms(20U);

    /* Probe Chip ID, configure IMX219, and start streaming so camera is ready */
    (void)imx219_init_and_start();

    cam_print_state();
    cam_print_isp_status();

    while (1U)
    {
        uart_poll_and_dispatch();

        if (g_live_preview != 0U)
        {
            cam_render_frame_to_lcd((uint32_t)CAM_DDR_READ_BASE);
        }
    }
}
