/*******************************************************************************
 * Copyright 2019 Microchip FPGA Embedded Systems Solutions.
 *
 * SPDX-License-Identifier: MIT
 *
 * @file u54_1.c
 * @author Abhishek
 * @brief Application code running on u54_1
 *        (Parallel LCD Demo + IMX219 Camera Enable/I2C1 + FIC_2 DDR4 -> LCD)
 *
 */

#include <stdint.h>
#include "stdlib.h"
#include "mpfs_hal/mss_hal.h"
#include "drivers/mss/mss_mmuart/mss_uart.h"
#include "drivers/mss/mss_gpio/mss_gpio.h"
#include "drivers/mss/mss_i2c/mss_i2c.h"
#include "inc/common.h"
#include "inc/uart_mapping.h"

extern struct mss_uart_instance *p_uartmap_u54_1;

const uint8_t g_message1[] =
    "\r\n\r\n\r\n **** PolarFire SoC Parallel LCD + IMX219 Camera Demo ****\r\n\r\n";

const uint8_t g_message2[] = "\r\n\
 ______________________________________________\r\n\
|      PolarFire SoC LCD & Camera Panel        |\r\n\
| Menu:                                        |\r\n\
| 1. Display Color Bars                        |\r\n\
| 2. Display Black Screen                      |\r\n\
| 3. Probe IMX219 Chip ID (I2C1 @ 0x10)        |\r\n\
| 4. Init & Start IMX219 (1280x720 RAW10, 2-ln)|\r\n\
| 5. Start IMX219 Test Pattern (Color Bars)    |\r\n\
| 6. Stop IMX219 Stream                        |\r\n\
| 7. Check DDR4 Rows (0x88000000 FB0..FB3)     |\r\n\
| 8. Repeat 50 I2C1 Probes (Scope Capture)     |\r\n\
| 9. Scan I2C1 Bus (0x08..0x77)                |\r\n\
| 0. Dump Midline & Show 1 Cam Frame on LCD    |\r\n\
| L. Live Camera Preview on LCD (key to stop)  |\r\n\
|______________________________________________|\r\n\
 Enter your choice: ";

#define RX_BUFF_SIZE 10U

uint8_t g_rx_buff[RX_BUFF_SIZE] = {0};
volatile uint8_t g_rx_size = 0U;

/* RGB565 colors matching panel bar test */
#define COLOR_BLACK   0x0000U
#define COLOR_WHITE   0xFFFFU
#define COLOR_RED     0xF800U
#define COLOR_GREEN   0x07E0U
#define COLOR_BLUE    0x001FU
#define COLOR_YELLOW  0xFFE0U
#define COLOR_CYAN    0x07FFU
#define COLOR_MAGENTA 0xF81FU

/* Landscape Mode (0x68 MADCTL configuration) */
#define DISPLAY_WIDTH     480U
#define DISPLAY_HEIGHT    320U
#define FRAMEBUFFER_WORDS ((DISPLAY_WIDTH * DISPLAY_HEIGHT) / 2U)

/* AXI Base Address for the PF_SRAM_AHBL_AXI */
volatile uint32_t *frame_buffer = (volatile uint32_t *)0x60080000UL;

/* IMX219 Camera Configuration */
#define CAM_EN_GPIO_INST        GPIO2_LO
#define CAM_EN_GPIO_PIN         MSS_GPIO_15
#define CAM_I2C_INST            (&g_mss_i2c1_lo)
#define MASTER_SER_ADDR         0x21U
#define IMX219_I2C_ADDR         0x10U
#define IMX219_CHIP_ID_EXPECTED 0x0219U

/*
 * Camera DDR4 bases matching DDR_Write frame_ddr_addr_i = 8'h88
 * (4 rotating 32 MB slots):
 *   - SEG0_0 cached alias:     0x88000000, 0x8A000000, 0x8C000000, 0x8E000000
 *   - SEG1_2 non-cached alias: 0xC8000000, 0xCA000000, 0xCC000000, 0xCE000000
 */
#define CAM_DDR_CACHED_BASE   0x88000000UL
#define CAM_DDR_UNCACHED_BASE 0xC8000000UL
#define CAM_DDR_READ_BASE     CAM_DDR_CACHED_BASE

#define CAM_DDR_SLOT_STRIDE   0x02000000UL
#define CAM_DDR_NUM_SLOTS     4U
#define CAM_DDR_SENTINEL      0xDEADBEEFUL

/* Line stride from c_LINE_GAP = x"2000" in DDR_write_controller.vhd */
#define CAM_LINE_STRIDE_BYTES 0x2000U
#define CAM_LINE_STRIDE_WORDS (CAM_LINE_STRIDE_BYTES / 4U) /* 2048 words/line */

static volatile mss_i2c_status_t g_last_i2c_status = MSS_I2C_SUCCESS;
static volatile uint32_t g_i2c_cb_count = 0U;

typedef struct
{
    uint16_t reg;
    uint8_t val;
} imx219_reg_t;

/*
 * IMX219 1280x720, RAW10, 2-lane CSI-2, assuming 24 MHz sensor EXTCLK.
 */
static const imx219_reg_t g_imx219_init_720p_raw10[] =
{
    /* Common startup sequence */
    {0x30EB, 0x05},
    {0x30EB, 0x0C},
    {0x300A, 0xFF},
    {0x300B, 0xFF},
    {0x30EB, 0x05},
    {0x30EB, 0x09},

    /* 2-lane CSI-2, manual D-PHY, 24.0 MHz EXTCLK */
    {0x0114, 0x01},
    {0x0128, 0x01},
    {0x012A, 0x18},
    {0x012B, 0x00},

    /* Manual D-PHY timings (widened for 448 Mbps/lane) */
    {0x0118, 0x00}, {0x0119, 0xAF}, /* TCLK_POST  */
    {0x011A, 0x00}, {0x011B, 0x3F}, /* THS_PREP   */
    {0x011C, 0x00}, {0x011D, 0x77}, /* THS_ZERO   */
    {0x011E, 0x00}, {0x011F, 0x3F}, /* THS_TRAIL  */
    {0x0120, 0x00}, {0x0121, 0x3F}, /* TCLK_TRAIL */
    {0x0122, 0x00}, {0x0123, 0x3F}, /* TCLK_PREP  */
    {0x0124, 0x00}, {0x0125, 0xEF}, /* TCLK_ZERO  */
    {0x0126, 0x00}, {0x0127, 0x2F}, /* TLPX       */

    /* Frame length = 1763, Line length = 3448 (~14.7 fps at 89.6 MP/s) */
    {0x0160, 0x06},
    {0x0161, 0xE3},
    {0x0162, 0x0D},
    {0x0163, 0x78},

    /* 1280x720 center crop (unbinned) - IMX219 order: X_STA, X_END, Y_STA, Y_END */
    {0x0164, 0x03},
    {0x0165, 0xE8}, /* X_ADD_STA = 1000 */
    {0x0166, 0x08},
    {0x0167, 0xE7}, /* X_ADD_END = 2279 (2279 - 1000 + 1 = 1280) */
    {0x0168, 0x03},
    {0x0169, 0x68}, /* Y_ADD_STA = 872  */
    {0x016A, 0x06},
    {0x016B, 0x37}, /* Y_ADD_END = 1591 (1591 - 872 + 1 = 720) */
    {0x016C, 0x05},
    {0x016D, 0x00}, /* X_OUTPUT_SIZE = 1280 */
    {0x016E, 0x02},
    {0x016F, 0xD0}, /* Y_OUTPUT_SIZE = 720  */

    {0x0170, 0x01},
    {0x0171, 0x01},
    {0x0172, 0x00},
    {0x0174, 0x00},
    {0x0175, 0x00},
    {0x0176, 0x00},
    {0x0177, 0x00},

    /* RAW10 output matching mipicsi2rxdecoderPF_C1 (g_DATAWIDTH = 10) */
    {0x018C, 0x0A},
    {0x018D, 0x0A},

    /* Exposure & gain */
    {0x015A, 0x04},
    {0x015B, 0x00},
    {0x0157, 0xC0},
    {0x0158, 0x01},
    {0x0159, 0x00},

    /* PLL: 24/3 = 8 MHz; VT = 448/10 (44.8 MHz/pipe), OP = 448 Mbps/lane */
    {0x0301, 0x0A},
    {0x0303, 0x01},
    {0x0304, 0x03},
    {0x0305, 0x03},
    {0x0306, 0x00},
    {0x0307, 0x38}, /* PLL_VT_MPY = 56 */
    {0x0309, 0x0A},
    {0x030B, 0x01}, /* OPPXCK_DIV = 10 (RAW10) */
    {0x030C, 0x00},
    {0x030D, 0x38}, /* PLL_OP_MPY = 56 (448 Mbps/lane) */

    /* Test pattern off (overridden by option 5) */
    {0x0600, 0x00},
    {0x0601, 0x00},

    /* Sony IMX219 analog / D-PHY init registers from working PIC64GX imx219.c */
    {0x455E, 0x00},
    {0x471E, 0x4B},
    {0x4767, 0x0F},
    {0x4750, 0x14},
    {0x4540, 0x00},
    {0x47B4, 0x14},
    {0x4713, 0x30},
    {0x478B, 0x10},
    {0x478F, 0x10},
    {0x4793, 0x10},
    {0x4797, 0x0E},
    {0x479B, 0x0E},
};

/* ============================================================================
 * Minimal UART Helpers (no stdio/newlib overhead)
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

static void delay_approx_ms(uint32_t ms)
{
    /* Approximate busy-wait assuming ~600 MHz CPU clock */
    for (uint32_t m = 0U; m < ms; m++)
    {
        for (volatile uint32_t i = 0U; i < 60000U; i++)
        {
            __asm volatile("nop");
        }
    }
}

/* ============================================================================
 * Existing LCD Functions
 * ========================================================================== */
static void fill_screen(uint16_t color)
{
    uint32_t color_word = ((uint32_t)color << 16U) | (uint32_t)color;

    for (uint32_t i = 0U; i < FRAMEBUFFER_WORDS; i++)
    {
        frame_buffer[i] = color_word;
    }

    __asm volatile("fence" ::: "memory");
}

void draw_color_bars(void)
{
    uint32_t word_index = 0U;
    uint16_t palette[8] = {
        COLOR_WHITE, COLOR_YELLOW, COLOR_CYAN, COLOR_GREEN,
        COLOR_MAGENTA, COLOR_RED, COLOR_BLUE, COLOR_BLACK};

    for (int band = 0; band < 8; band++)
    {
        uint32_t color_word = ((uint32_t)palette[band] << 16U) | (uint32_t)palette[band];
        for (int i = 0; i < 9600; i++)
        {
            frame_buffer[word_index++] = color_word;
        }
    }

    __asm volatile("fence" ::: "memory");
}

void draw_black_screen(void)
{
    fill_screen(COLOR_BLACK);
}

/* ============================================================================
 * YUYV (DDR4) -> RGB565 (LCD SRAM) Helpers
 * ========================================================================== */
static inline uint8_t clamp_u8(int32_t v)
{
    if (v < 0)
    {
        return 0U;
    }
    if (v > 255)
    {
        return 255U;
    }
    return (uint8_t)v;
}

static inline uint16_t ycbcr_to_rgb565(uint8_t y, uint8_t cb, uint8_t cr)
{
    int32_t c = (int32_t)y - 16;
    int32_t d = (int32_t)cb - 128;
    int32_t e = (int32_t)cr - 128;

    int32_t r = clamp_u8((298 * c + 409 * e + 128) >> 8);
    int32_t g = clamp_u8((298 * c - 100 * d - 208 * e + 128) >> 8);
    int32_t b = clamp_u8((298 * c + 516 * d + 128) >> 8);

    /* RGB565 matching COLOR_RED=0xF800, COLOR_GREEN=0x07E0, COLOR_BLUE=0x001F */
    return (uint16_t)((((uint32_t)r & 0xF8U) << 8U) |
                      (((uint32_t)g & 0xFCU) << 3U) |
                      (((uint32_t)b & 0xF8U) >> 3U));
}

/* Sample one YUYV pixel (src_x: 0..1279) from a row of 0xCrY1CbY0 words. */
static inline uint16_t sample_yuyv_rgb565(const volatile uint32_t *row, uint32_t src_x)
{
    uint32_t w = row[src_x >> 1U];
    uint8_t y = (uint8_t)((src_x & 1U) ? ((w >> 16U) & 0xFFU) : (w & 0xFFU));
    uint8_t cb = (uint8_t)((w >> 8U) & 0xFFU);
    uint8_t cr = (uint8_t)((w >> 24U) & 0xFFU);
    return ycbcr_to_rgb565(y, cb, cr);
}

/* Dump 8 evenly spaced points across row y = 360 (centers of 160-px bars). */
static void cam_dump_midline_bars(uint32_t fb_base)
{
    const volatile uint32_t *row =
        (const volatile uint32_t *)(uintptr_t)(fb_base + (360U * CAM_LINE_STRIDE_BYTES));

    uart_puts("\r\n[CAM] Midline y=360 @ 0x");
    uart_put_hex(fb_base, 8U);
    uart_puts(":\r\n");

    for (uint32_t i = 0U; i < 8U; i++)
    {
        uint32_t x = (i * 160U) + 80U;
        uint32_t w = row[x >> 1U];
        uint8_t y0 = (uint8_t)(w & 0xFFU);
        uint8_t cb = (uint8_t)((w >> 8U) & 0xFFU);
        uint8_t cr = (uint8_t)((w >> 24U) & 0xFFU);

        uart_puts("  x=");
        uart_put_dec(x);
        uart_puts(": 0x");
        uart_put_hex(w, 8U);
        uart_puts(" (Y=0x");
        uart_put_hex(y0, 2U);
        uart_puts(" Cb=0x");
        uart_put_hex(cb, 2U);
        uart_puts(" Cr=0x");
        uart_put_hex(cr, 2U);
        uart_puts(")\r\n");
    }
}

/* Scale 1280x720 YUYV from DDR4 to 480x320 RGB565 in LCD SRAM. */
static void cam_render_frame_to_lcd(uint32_t fb_base)
{
    const volatile uint32_t *src = (const volatile uint32_t *)(uintptr_t)fb_base;

    for (uint32_t dy = 0U; dy < DISPLAY_HEIGHT; dy++)
    {
        uint32_t src_y = (dy * 9U) / 4U; /* 0..717 inside 720p frame */
        const volatile uint32_t *row = src + (src_y * CAM_LINE_STRIDE_WORDS);
        volatile uint32_t *out = frame_buffer + (dy * (DISPLAY_WIDTH / 2U));

        for (uint32_t dx = 0U; dx < DISPLAY_WIDTH; dx += 2U)
        {
            uint16_t p0 = sample_yuyv_rgb565(row, (dx * 8U) / 3U);
            uint16_t p1 = sample_yuyv_rgb565(row, ((dx + 1U) * 8U) / 3U);
            out[dx >> 1U] = ((uint32_t)p1 << 16U) | (uint32_t)p0;
        }
    }

    __asm volatile("fence" ::: "memory");
}

static void cam_show_single_frame(uint32_t fb_base)
{
    const volatile uint32_t *fb = (const volatile uint32_t *)(uintptr_t)fb_base;

    if (fb[0] == CAM_DDR_SENTINEL)
    {
        uart_puts("\r\n[CAM] Note: FB0 @ 0x");
        uart_put_hex(fb_base, 8U);
        uart_puts(" still holds sentinel; check option 7.\r\n");
    }

    cam_dump_midline_bars(fb_base);
    uart_puts("[CAM] Rendering frame from 0x");
    uart_put_hex(fb_base, 8U);
    uart_puts(" to LCD...\r\n");
    cam_render_frame_to_lcd(fb_base);
    uart_puts("[CAM] Done.\r\n");
}

static void cam_live_stream_to_lcd(uint32_t fb_base)
{
    uart_puts("\r\n[CAM] Live LCD preview from 0x");
    uart_put_hex(fb_base, 8U);
    uart_puts(" (press any key to stop)...\r\n");

    while (1U)
    {
        cam_render_frame_to_lcd(fb_base);
        if (MSS_UART_get_rx(p_uartmap_u54_1, g_rx_buff, sizeof(g_rx_buff)) > 0U)
        {
            g_rx_size = 0U;
            break;
        }
    }

    uart_puts("[CAM] Live preview stopped.\r\n");
    MSS_UART_polled_tx(p_uartmap_u54_1, g_message2, sizeof(g_message2) - 1U);
}

/* ============================================================================
 * I2C1 Helpers
 * ========================================================================== */
void i2c1_completion_handler(mss_i2c_instance_t *instance, mss_i2c_status_t status)
{
    (void)instance;
    g_last_i2c_status = status;
    g_i2c_cb_count++;
}

static void cam_i2c1_init(void)
{
    /*
     * PCLK_DIV_960 keeps SCL conservative (~104-156 kHz for 100-150 MHz PCLK),
     * safely within IMX219's 400 kHz Fast-Mode limit.
     */
    MSS_I2C_init(CAM_I2C_INST, MASTER_SER_ADDR, MSS_I2C_PCLK_DIV_960);
    MSS_I2C_register_transfer_completion_handler(CAM_I2C_INST, i2c1_completion_handler);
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
        /* Recover controller state cleanly so subsequent menu actions can retry */
        PLIC_DisableIRQ(I2C1_MAIN_PLIC);
        cam_i2c1_init();
        PLIC_EnableIRQ(I2C1_MAIN_PLIC);
        return MSS_I2C_TIMED_OUT;
    }

    return status;
}

static mss_i2c_status_t imx219_write_reg(uint16_t reg, uint8_t val)
{
    uint8_t tx_buf[3];

    tx_buf[0] = (uint8_t)((reg >> 8U) & 0xFFU);
    tx_buf[1] = (uint8_t)(reg & 0xFFU);
    tx_buf[2] = val;

    MSS_I2C_write(CAM_I2C_INST,
                  IMX219_I2C_ADDR,
                  tx_buf,
                  (uint16_t)sizeof(tx_buf),
                  MSS_I2C_RELEASE_BUS);

    return cam_i2c1_wait_done();
}

static mss_i2c_status_t cam_i2c1_read_reg_at(uint8_t dev_addr, uint16_t reg, uint8_t *val)
{
    uint8_t addr_buf[2];

    addr_buf[0] = (uint8_t)((reg >> 8U) & 0xFFU);
    addr_buf[1] = (uint8_t)(reg & 0xFFU);

    MSS_I2C_write_read(CAM_I2C_INST,
                       dev_addr,
                       addr_buf,
                       (uint16_t)sizeof(addr_buf),
                       val,
                       1U,
                       MSS_I2C_RELEASE_BUS);

    return cam_i2c1_wait_done();
}

static mss_i2c_status_t imx219_read_reg(uint16_t reg, uint8_t *val)
{
    return cam_i2c1_read_reg_at(IMX219_I2C_ADDR, reg, val);
}

static uint8_t imx219_probe_id(void)
{
    uint8_t id_hi = 0U;
    uint8_t id_lo = 0U;
    uint32_t cb_before = g_i2c_cb_count;
    mss_i2c_status_t st;

    st = imx219_read_reg(0x0000U, &id_hi);
    if (st != MSS_I2C_SUCCESS)
    {
        uart_puts("\r\n[CAM] I2C1 read 0x0000 failed, status=0x");
        uart_put_hex((uint32_t)st, 2U);
        uart_puts(", cb_delta=0x");
        uart_put_hex(g_i2c_cb_count - cb_before, 2U);
        uart_puts(", last_cb=0x");
        uart_put_hex((uint32_t)g_last_i2c_status, 2U);
        uart_puts("\r\n");
        return 0U;
    }

    st = imx219_read_reg(0x0001U, &id_lo);
    if (st != MSS_I2C_SUCCESS)
    {
        uart_puts("\r\n[CAM] I2C1 read 0x0001 failed, status=0x");
        uart_put_hex((uint32_t)st, 2U);
        uart_puts("\r\n");
        return 0U;
    }

    uint16_t chip_id = ((uint16_t)id_hi << 8U) | (uint16_t)id_lo;
    uart_puts("\r\n[CAM] IMX219 Chip ID = 0x");
    uart_put_hex(chip_id, 4U);
    if (chip_id == IMX219_CHIP_ID_EXPECTED)
    {
        uart_puts(" (OK)\r\n");
        return 1U;
    }
    uart_puts(" (unexpected, expected 0x0219)\r\n");
    return 0U;
}

static void cam_i2c1_burst_probe(void)
{
    uint8_t dummy = 0U;
    uint32_t cb_before = g_i2c_cb_count;
    uint32_t timeouts = 0U;
    mss_i2c_status_t last_st = MSS_I2C_SUCCESS;

    uart_puts("\r\n[CAM] Sending 50 I2C1 probes to 0x10 for scope capture...\r\n");
    for (uint32_t k = 0U; k < 50U; k++)
    {
        last_st = imx219_read_reg(0x0000U, &dummy);
        if (last_st == MSS_I2C_TIMED_OUT)
        {
            timeouts++;
            if (timeouts >= 3U)
            {
                uart_puts("[CAM] Aborting burst early after 3 timeouts.\r\n");
                break;
            }
        }
        delay_approx_ms(10U);
    }

    uart_puts("[CAM] Done. last_status=0x");
    uart_put_hex((uint32_t)last_st, 2U);
    uart_puts(", cb_delta=0x");
    uart_put_hex(g_i2c_cb_count - cb_before, 2U);
    uart_puts("\r\n");
}

static void cam_i2c1_scan(void)
{
    uint8_t val = 0U;
    uint32_t found = 0U;

    uart_puts("\r\n[CAM] Scanning I2C1 (0x08..0x77)...\r\n");
    for (uint8_t addr = 0x08U; addr <= 0x77U; addr++)
    {
        mss_i2c_status_t st = cam_i2c1_read_reg_at(addr, 0x0000U, &val);
        if (st == MSS_I2C_SUCCESS)
        {
            uart_puts("  ACK at 0x");
            uart_put_hex((uint32_t)addr, 2U);
            uart_puts(" (reg 0x0000 = 0x");
            uart_put_hex((uint32_t)val, 2U);
            uart_puts(")\r\n");
            found++;
        }
        else if (st == MSS_I2C_TIMED_OUT)
        {
            uart_puts("  TIMEOUT at 0x");
            uart_put_hex((uint32_t)addr, 2U);
            uart_puts(" (aborting scan — check PLIC/BIBUF/SCL-SDA).\r\n");
            return;
        }
    }

    if (found == 0U)
    {
        uart_puts("  No devices ACKed (bus responded cleanly with NACK).\r\n");
    }
}

static void imx219_configure_and_start(uint8_t enable_test_pattern)
{
    mss_i2c_status_t st;

    if (!imx219_probe_id())
    {
        uart_puts("[CAM] Aborting init: sensor not detected on I2C1.\r\n");
        return;
    }

    /* Software reset and enter standby */
    (void)imx219_write_reg(0x0103U, 0x01U);
    delay_approx_ms(10U);
    st = imx219_write_reg(0x0100U, 0x00U);
    if (st != MSS_I2C_SUCCESS)
    {
        uart_puts("[CAM] Failed to enter standby, status=0x");
        uart_put_hex((uint32_t)st, 2U);
        uart_puts("\r\n");
        return;
    }

    uint32_t count = (uint32_t)(sizeof(g_imx219_init_720p_raw10) /
                                sizeof(g_imx219_init_720p_raw10[0]));

    for (uint32_t i = 0U; i < count; i++)
    {
        st = imx219_write_reg(g_imx219_init_720p_raw10[i].reg,
                              g_imx219_init_720p_raw10[i].val);
        if (st != MSS_I2C_SUCCESS)
        {
            uart_puts("[CAM] Write failed at reg 0x");
            uart_put_hex(g_imx219_init_720p_raw10[i].reg, 4U);
            uart_puts(", status=0x");
            uart_put_hex((uint32_t)st, 2U);
            uart_puts("\r\n");
            return;
        }
    }

    if (enable_test_pattern)
{
    (void)imx219_write_reg(0x0620U, 0x00U); (void)imx219_write_reg(0x0621U, 0x00U);
    (void)imx219_write_reg(0x0622U, 0x00U); (void)imx219_write_reg(0x0623U, 0x00U);
    (void)imx219_write_reg(0x0624U, 0x05U); (void)imx219_write_reg(0x0625U, 0x00U);
    (void)imx219_write_reg(0x0626U, 0x02U); (void)imx219_write_reg(0x0627U, 0xD0U);
    (void)imx219_write_reg(0x0600U, 0x00U);
    (void)imx219_write_reg(0x0601U, 0x02U);
}


    st = imx219_write_reg(0x0100U, 0x01U);

    uint8_t rb_mode = 0U, rb_fmt = 0U, rb_div = 0U, rb_mpy = 0U;
    uint8_t rb_crop[8] = {0};
    uint8_t rb_tp_hi = 0U, rb_tp_lo = 0U;

    (void)imx219_read_reg(0x0100U, &rb_mode);
    (void)imx219_read_reg(0x018CU, &rb_fmt);
    (void)imx219_read_reg(0x0309U, &rb_div);
    (void)imx219_read_reg(0x030DU, &rb_mpy);
    for (uint16_t r = 0U; r < 8U; r++)
    {
        (void)imx219_read_reg((uint16_t)(0x0164U + r), &rb_crop[r]);
    }
    (void)imx219_read_reg(0x0600U, &rb_tp_hi);
    (void)imx219_read_reg(0x0601U, &rb_tp_lo);

    uart_puts("[CAM] RB 0100/018C/0309/030D = ");
    uart_put_hex(rb_mode, 2U);
    uart_puts(" ");
    uart_put_hex(rb_fmt, 2U);
    uart_puts(" ");
    uart_put_hex(rb_div, 2U);
    uart_puts(" ");
    uart_put_hex(rb_mpy, 2U);
    uart_puts("\r\n");

    uart_puts("[CAM] RB 0164..016B = ");
    for (uint32_t r = 0U; r < 8U; r++)
    {
        uart_put_hex(rb_crop[r], 2U);
        uart_puts((r < 7U) ? " " : "\r\n");
    }

    uart_puts("[CAM] RB 0600/0601 = ");
    uart_put_hex(rb_tp_hi, 2U);
    uart_puts(" ");
    uart_put_hex(rb_tp_lo, 2U);
    uart_puts("\r\n");

    if (st == MSS_I2C_SUCCESS)
    {
        uart_puts(enable_test_pattern
                      ? "[CAM] Streaming started (color-bar test pattern).\r\n"
                      : "[CAM] Streaming started (1280x720 RAW10, 2-lane).\r\n");
    }
    else
    {
        uart_puts("[CAM] Failed to start stream, status=0x");
        uart_put_hex((uint32_t)st, 2U);
        uart_puts("\r\n");
    }
}

static void imx219_stop(void)
{
    mss_i2c_status_t st = imx219_write_reg(0x0100U, 0x00U);
    uart_puts((st == MSS_I2C_SUCCESS)
                  ? "\r\n[CAM] Stream stopped (standby).\r\n"
                  : "\r\n[CAM] Stop command failed.\r\n");
}

static uint32_t print_ddr_slots_at(uint32_t base_addr)
{
    uint32_t any_changed = 0U;

    for (uint32_t slot = 0U; slot < CAM_DDR_NUM_SLOTS; slot++)
    {
        uint32_t addr = (uint32_t)(base_addr + (slot * CAM_DDR_SLOT_STRIDE));
        volatile uint32_t *ptr = (volatile uint32_t *)(uintptr_t)addr;
        uint32_t changed = 0U;

        uart_puts("  FB");
        uart_put_hex(slot, 1U);
        uart_puts(" @ 0x");
        uart_put_hex(addr, 8U);
        uart_puts(": ");

        for (uint32_t w = 0U; w < 4U; w++)
        {
            uint32_t v = ptr[w];
            if (v != CAM_DDR_SENTINEL)
            {
                changed = 1U;
            }
            uart_put_hex(v, 8U);
            uart_puts(" ");
        }

        any_changed |= changed;
        uart_puts(changed ? "[MODIFIED]\r\n" : "[UNCHANGED]\r\n");
    }

    return any_changed;
}

static void check_camera_ddr_slots(void)
{
    static const uint32_t test_rows[] = {
        0U, 1U, 2U, 3U, 4U, 5U, 6U, 7U, 8U, 15U, 31U, 32U, 64U, 360U
    };
    static const uint32_t sample_xs[] = {
        0U, 512U, 956U, 960U, 1020U, 1024U, 1028U, 1200U
    };
    const uint32_t num_rows = (uint32_t)(sizeof(test_rows) / sizeof(test_rows[0]));
    const uint32_t num_xs   = (uint32_t)(sizeof(sample_xs) / sizeof(sample_xs[0]));
    const uint32_t base     = (uint32_t)CAM_DDR_READ_BASE;

    uart_puts("\r\n[DDR] Seeding 0xDEADBEEF across FB0..FB3 y=0 and FB0 rows @ 0x");
    uart_put_hex(base, 8U);
    uart_puts("...\r\n");

    for (uint32_t slot = 0U; slot < CAM_DDR_NUM_SLOTS; slot++)
    {
        volatile uint32_t *fb_y0 =
            (volatile uint32_t *)(uintptr_t)(base + (slot * CAM_DDR_SLOT_STRIDE));
        for (uint32_t w = 0U; w < 16U; w++)
        {
            fb_y0[w] = CAM_DDR_SENTINEL;
        }
    }

    for (uint32_t r = 0U; r < num_rows; r++)
    {
        volatile uint32_t *row =
            (volatile uint32_t *)(uintptr_t)(base + (test_rows[r] * CAM_LINE_STRIDE_BYTES));
        for (uint32_t w = 0U; w < 8U; w++)
        {
            row[w]        = CAM_DDR_SENTINEL; /* x = 0..15 */
            row[512U + w] = CAM_DDR_SENTINEL; /* x = 1024..1039 (byte offset 0x800) */
        }
    }

    __asm volatile("fence" ::: "memory");
    delay_approx_ms(800U);
    __asm volatile("fence" ::: "memory");

    uart_puts("[DDR] FB0 row-write test (cached 0x");
    uart_put_hex(base, 8U);
    uart_puts("):\r\n");
    for (uint32_t r = 0U; r < num_rows; r++)
    {
        uint32_t y = test_rows[r];
        volatile uint32_t *row =
            (volatile uint32_t *)(uintptr_t)(base + (y * CAM_LINE_STRIDE_BYTES));
        uint32_t w0  = row[0];
        uint32_t w1  = row[1];
        uint32_t wx0 = row[512];
        uint32_t wx1 = row[513];
        uint32_t chg = ((w0 != CAM_DDR_SENTINEL) || (w1 != CAM_DDR_SENTINEL) ||
                        (wx0 != CAM_DDR_SENTINEL) || (wx1 != CAM_DDR_SENTINEL));

        uart_puts("  y=");
        uart_put_dec(y);
        uart_puts(" (0x");
        uart_put_hex(base + (y * CAM_LINE_STRIDE_BYTES), 8U);
        uart_puts("): x0=");
        uart_put_hex(w0, 8U);
        uart_puts(" ");
        uart_put_hex(w1, 8U);
        uart_puts(" | x1024=");
        uart_put_hex(wx0, 8U);
        uart_puts(" ");
        uart_put_hex(wx1, 8U);
        uart_puts(chg ? " [MODIFIED]\r\n" : " [UNCHANGED]\r\n");
    }

    uart_puts("[DDR] FB0..FB3 y=0 (cached 0x");
    uart_put_hex(base, 8U);
    uart_puts("):\r\n");
    (void)print_ddr_slots_at(base);

    for (uint32_t t = 0U; t < 2U; t++)
    {
        uint32_t y = (t == 0U) ? 0U : 360U;
        volatile uint32_t *row =
            (volatile uint32_t *)(uintptr_t)(base + (y * CAM_LINE_STRIDE_BYTES));
        uart_puts("[DDR] y=");
        uart_put_dec(y);
        uart_puts(" profile:\r\n");
        for (uint32_t i = 0U; i < num_xs; i++)
        {
            uint32_t x = sample_xs[i];
            uart_puts("  x=");
            uart_put_dec(x);
            uart_puts(": 0x");
            uart_put_hex(row[x >> 1U], 8U);
        }
        uart_puts("\r\n");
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
    (void)mss_config_clk_rst(MSS_PERIPH_MMUART_U54_2, (uint8_t)1, PERIPHERAL_ON);
    (void)mss_config_clk_rst(MSS_PERIPH_MMUART_U54_3, (uint8_t)1, PERIPHERAL_ON);
    (void)mss_config_clk_rst(MSS_PERIPH_MMUART_U54_4, (uint8_t)1, PERIPHERAL_ON);
    (void)mss_config_clk_rst(MSS_PERIPH_CFM, (uint8_t)1, PERIPHERAL_ON);
    (void)mss_config_clk_rst(MSS_PERIPH_GPIO1, (uint8_t)MPFS_HAL_FIRST_HART, PERIPHERAL_ON);
    (void)mss_config_clk_rst(MSS_PERIPH_GPIO2, (uint8_t)MPFS_HAL_FIRST_HART, PERIPHERAL_ON);
    (void)mss_config_clk_rst(MSS_PERIPH_I2C1, (uint8_t)MPFS_HAL_FIRST_HART, PERIPHERAL_ON);
    (void)mss_config_clk_rst(MSS_PERIPH_FIC0, (uint8_t)1, PERIPHERAL_ON);
    (void)mss_config_clk_rst(MSS_PERIPH_FIC2, (uint8_t)1, PERIPHERAL_ON);

    MSS_UART_init(p_uartmap_u54_1,
                  MSS_UART_115200_BAUD,
                  MSS_UART_DATA_8_BITS | MSS_UART_NO_PARITY | MSS_UART_ONE_STOP_BIT);

    MSS_UART_polled_tx(p_uartmap_u54_1, g_message1, sizeof(g_message1) - 1U);

    /* Confirm LCD path at boot even when camera is disconnected */
    draw_color_bars();

    /* Configure camera enable pin (GPIO2_15) */
    MSS_GPIO_init(CAM_EN_GPIO_INST);
    MSS_GPIO_config(CAM_EN_GPIO_INST, CAM_EN_GPIO_PIN, MSS_GPIO_OUTPUT_MODE);

    /* Initialize I2C1 before enabling PLIC and machine external interrupts */
    cam_i2c1_init();

    PLIC_init();
    PLIC_SetPriority(I2C1_MAIN_PLIC, 2U);
    PLIC_EnableIRQ(I2C1_MAIN_PLIC);
    set_csr(mie, MIP_MEIP);
    __enable_irq();

    /* Reset/enable pulse on GPIO2_15 */
    MSS_GPIO_set_output(CAM_EN_GPIO_INST, CAM_EN_GPIO_PIN, 1U);
    delay_approx_ms(20U);
    MSS_GPIO_set_output(CAM_EN_GPIO_INST, CAM_EN_GPIO_PIN, 0U);
    delay_approx_ms(20U);
    MSS_GPIO_set_output(CAM_EN_GPIO_INST, CAM_EN_GPIO_PIN, 1U);
    delay_approx_ms(20U);

    uart_puts("[CAM] GPIO2_15 set HIGH.\r\n");
    (void)imx219_probe_id();

    MSS_UART_polled_tx(p_uartmap_u54_1, g_message2, sizeof(g_message2) - 1U);

    while (1u)
    {
        g_rx_size = (uint8_t)MSS_UART_get_rx(p_uartmap_u54_1, g_rx_buff, sizeof(g_rx_buff));

        if (g_rx_size > 0u)
        {
            switch (g_rx_buff[0u])
            {
            case '1':
                draw_color_bars();
                break;
            case '2':
                draw_black_screen();
                break;
            case '3':
                (void)imx219_probe_id();
                break;
            case '4':
                imx219_configure_and_start(0U);
                break;
            case '5':
                imx219_configure_and_start(1U);
                break;
            case '6':
                imx219_stop();
                break;
            case '7':
                check_camera_ddr_slots();
                break;
            case '8':
                cam_i2c1_burst_probe();
                break;
            case '9':
                cam_i2c1_scan();
                break;
            case '0':
                cam_show_single_frame((uint32_t)CAM_DDR_READ_BASE);
                break;
            case 'L':
            case 'l':
                cam_live_stream_to_lcd((uint32_t)CAM_DDR_READ_BASE);
                break;
            default:
                MSS_UART_polled_tx(p_uartmap_u54_1, g_rx_buff, g_rx_size);
                break;
            }
            g_rx_size = 0U;
        }
    }
}
