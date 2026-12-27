/*******************************************************************************
 * Copyright 2019 Microchip FPGA Embedded Systems Solutions.
 *
 * SPDX-License-Identifier: MIT
 *
 * @file u54_1.c
 * @author Microchip FPGA Embedded Systems Solutions
 * @brief Application code running on u54_1
 *        (Parallel LCD Demo + IMX219 Camera Enable/I2C1 + FIC_2 DDR4 Check)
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

extern struct mss_uart_instance* p_uartmap_u54_1;

const uint8_t g_message1[] =
        "\r\n\r\n\r\n **** PolarFire SoC Parallel LCD + IMX219 Camera Demo ****\r\n\r\n";

const uint8_t g_message2[] = "\r\n\
 ______________________________________________\r\n\
|      PolarFire SoC LCD & Camera Panel        |\r\n\
| Menu:                                        |\r\n\
| 1. Display Color Bars                        |\r\n\
| 2. Display Black Screen                      |\r\n\
| 3. Probe IMX219 Chip ID (I2C1 @ 0x10)        |\r\n\
| 4. Init & Start IMX219 (1280x720 RAW8, 2-ln) |\r\n\
| 5. Start IMX219 Test Pattern (Color Bars)    |\r\n\
| 6. Stop IMX219 Stream                        |\r\n\
| 7. Write Sentinel & Check DDR4 (0x88000000)  |\r\n\
|______________________________________________|\r\n\
 Enter your choice: ";

#define RX_BUFF_SIZE            10U

uint8_t g_rx_buff[RX_BUFF_SIZE] = {0};
volatile uint8_t g_rx_size = 0U;

/* Corrected BGR565 Colors for your specific panel */
#define COLOR_BLACK             0x0000
#define COLOR_WHITE             0xFFFF
#define COLOR_BLUE              0xF800
#define COLOR_GREEN             0x07E0
#define COLOR_RED               0x001F
#define COLOR_YELLOW            0x07FF
#define COLOR_CYAN              0xFFE0
#define COLOR_MAGENTA           0xF81F

/* Landscape Mode (0x68 MADCTL configuration) */
#define DISPLAY_WIDTH           480U
#define DISPLAY_HEIGHT          320U
#define FRAMEBUFFER_WORDS       ((DISPLAY_WIDTH * DISPLAY_HEIGHT) / 2U)

/* AXI Base Address for the PF_SRAM_AHBL_AXI */
volatile uint32_t* frame_buffer = (volatile uint32_t*)0x60080000UL;

/* IMX219 Camera Configuration */
#define CAM_EN_GPIO_INST        GPIO1_LO
#define CAM_EN_GPIO_PIN         MSS_GPIO_15
#define CAM_I2C_INST            (&g_mss_i2c1_lo)
#define IMX219_I2C_ADDR         0x10U
#define IMX219_CHIP_ID_EXPECTED 0x0219U

/*
 * Camera DDR4 base matching DDR_Write frame_ddr_addr_i = 8'h88
 * (4 rotating 32 MB slots: 0x88000000, 0x8A000000, 0x8C000000, 0x8E000000).
 * Switch to 0xC8000000UL if your memory map exposes the non-cached alias and
 * reads return stale CPU-cached sentinel words.
 */
#define CAM_DDR_READ_BASE       0x88000000UL
#define CAM_DDR_SLOT_STRIDE     0x02000000UL
#define CAM_DDR_NUM_SLOTS       4U
#define CAM_DDR_SENTINEL        0xDEADBEEFUL

typedef struct
{
    uint16_t reg;
    uint8_t  val;
} imx219_reg_t;

/*
 * IMX219 1280x720, RAW8, 2-lane CSI-2, assuming 24 MHz sensor EXTCLK.
 * - For RAW10 (if IMX219_IF_TOP expects RAW10): set 0x018C/0x018D = 0x0A
 *   and 0x0309 (OPPXCK_DIV) = 0x0A.
 * - If COREAXI4INTERCONNECT_C0 truncates lines at 2048 bytes (256 x 64-bit
 *   beats), test 1024 px width (X_ADD_STA=0x0468, X_ADD_END=0x0867,
 *   X_OUTPUT_SIZE=0x0400).
 */
static const imx219_reg_t g_imx219_init_720p_raw8[] =
{
    /* Common startup sequence */
    {0x30EB, 0x05},
    {0x30EB, 0x0C},
    {0x300A, 0xFF},
    {0x300B, 0xFF},
    {0x30EB, 0x05},
    {0x30EB, 0x09},

    /* 2-lane CSI-2, auto D-PHY, 24.0 MHz EXTCLK */
    {0x0114, 0x01},
    {0x0128, 0x00},
    {0x012A, 0x18},
    {0x012B, 0x00},

    /* Frame length = 1763, Line length = 3448 (~30 fps at 182.4 MP/s VT) */
    {0x0160, 0x06},
    {0x0161, 0xE3},
    {0x0162, 0x0D},
    {0x0163, 0x78},

    /* 1280x720 center crop (no binning) from 3280x2464 */
    {0x0164, 0x03}, {0x0165, 0xE8}, /* X_ADD_STA = 1000 */
    {0x0166, 0x03}, {0x0167, 0x68}, /* Y_ADD_STA = 872  */
    {0x0168, 0x08}, {0x0169, 0xE7}, /* X_ADD_END = 2279 */
    {0x016A, 0x06}, {0x016B, 0x37}, /* Y_ADD_END = 1591 */
    {0x016C, 0x05}, {0x016D, 0x00}, /* X_OUTPUT_SIZE = 1280 */
    {0x016E, 0x02}, {0x016F, 0xD0}, /* Y_OUTPUT_SIZE = 720  */

    {0x0170, 0x01}, /* X_ODD_INC_A */
    {0x0171, 0x01}, /* Y_ODD_INC_A */
    {0x0172, 0x00}, /* IMG_ORIENTATION (0x03 for 180 deg flip) */
    {0x0174, 0x00}, /* BINNING_MODE_H_A */
    {0x0175, 0x00}, /* BINNING_MODE_V_A */

    /* RAW8 output format */
    {0x018C, 0x08},
    {0x018D, 0x08},

    /* Default exposure & analog gain */
    {0x015A, 0x04}, {0x015B, 0x00}, /* COARSE_INT_TIME_A = 1024 */
    {0x0157, 0xD0},                 /* ANA_GAIN_GLOBAL_A (~5.3x) */

    /* PLL: VT = 456 MHz / 5 = 91.2 MHz, OP = 912 MHz (912 Mbps/lane) */
    {0x0301, 0x05}, /* VTPXCK_DIV */
    {0x0303, 0x01}, /* VTSYCK_DIV */
    {0x0304, 0x03}, /* PREPLLCK_VT_DIV */
    {0x0305, 0x03}, /* PREPLLCK_OP_DIV */
    {0x0306, 0x00}, {0x0307, 0x39}, /* PLL_VT_MPY = 57 */
    {0x0309, 0x08}, /* OPPXCK_DIV = 8 (RAW8) */
    {0x030B, 0x01}, /* OPSYCK_DIV */
    {0x030C, 0x00}, {0x030D, 0x72}, /* PLL_OP_MPY = 114 */

    /* Normal image output (no test pattern) */
    {0x0600, 0x00},
    {0x0601, 0x00},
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
    uint32_t color_word = ((uint32_t)color << 16) | (uint32_t)color;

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
        COLOR_MAGENTA, COLOR_RED, COLOR_BLUE, COLOR_BLACK
    };

    for (int band = 0; band < 8; band++)
    {
        uint32_t color_word = ((uint32_t)palette[band] << 16) | (uint32_t)palette[band];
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
 * Camera Power Enable (GPIO1_15) & I2C1 Helpers
 * ========================================================================== */
static void cam_power_init(uint8_t enable)
{
    /* Remove MSS_GPIO_init() if another driver already configures GPIO1 pins */
    MSS_GPIO_init(CAM_EN_GPIO_INST);
    MSS_GPIO_config(CAM_EN_GPIO_INST, CAM_EN_GPIO_PIN, MSS_GPIO_OUTPUT_MODE);
    MSS_GPIO_set_output(CAM_EN_GPIO_INST, CAM_EN_GPIO_PIN, enable ? 1U : 0U);
    delay_approx_ms(20U);
}

static void cam_i2c1_init(void)
{
    /*
     * PCLK_DIV_960 keeps SCL conservative (~104-156 kHz for 100-150 MHz PCLK),
     * safely within IMX219's 400 kHz Fast-Mode limit.
     */
    MSS_I2C_init(CAM_I2C_INST, 0x00U, MSS_I2C_PCLK_DIV_960);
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
        /* Recover controller state so subsequent menu actions can retry */
        cam_i2c1_init();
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

static mss_i2c_status_t imx219_read_reg(uint16_t reg, uint8_t *val)
{
    uint8_t addr_buf[2];

    addr_buf[0] = (uint8_t)((reg >> 8U) & 0xFFU);
    addr_buf[1] = (uint8_t)(reg & 0xFFU);

    MSS_I2C_write_read(CAM_I2C_INST,
                       IMX219_I2C_ADDR,
                       addr_buf,
                       (uint16_t)sizeof(addr_buf),
                       val,
                       1U,
                       MSS_I2C_RELEASE_BUS);

    return cam_i2c1_wait_done();
}

static uint8_t imx219_probe_id(void)
{
    uint8_t id_hi = 0U;
    uint8_t id_lo = 0U;
    mss_i2c_status_t st;

    st = imx219_read_reg(0x0000U, &id_hi);
    if (st != MSS_I2C_SUCCESS)
    {
        uart_puts("\r\n[CAM] I2C1 read 0x0000 failed, status=0x");
        uart_put_hex((uint32_t)st, 2U);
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

    uint32_t count = (uint32_t)(sizeof(g_imx219_init_720p_raw8) /
                                sizeof(g_imx219_init_720p_raw8[0]));

    for (uint32_t i = 0U; i < count; i++)
    {
        st = imx219_write_reg(g_imx219_init_720p_raw8[i].reg,
                              g_imx219_init_720p_raw8[i].val);
        if (st != MSS_I2C_SUCCESS)
        {
            uart_puts("[CAM] Write failed at reg 0x");
            uart_put_hex(g_imx219_init_720p_raw8[i].reg, 4U);
            uart_puts(", status=0x");
            uart_put_hex((uint32_t)st, 2U);
            uart_puts("\r\n");
            return;
        }
    }

    if (enable_test_pattern)
    {
        /* 0x0002 = IMX219 color bar test pattern */
        (void)imx219_write_reg(0x0600U, 0x00U);
        (void)imx219_write_reg(0x0601U, 0x02U);
    }

    st = imx219_write_reg(0x0100U, 0x01U);
    if (st == MSS_I2C_SUCCESS)
    {
        uart_puts(enable_test_pattern ?
                  "[CAM] Streaming started (color-bar test pattern).\r\n" :
                  "[CAM] Streaming started (1280x720 RAW8, 2-lane).\r\n");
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
    uart_puts((st == MSS_I2C_SUCCESS) ?
              "\r\n[CAM] Stream stopped (standby).\r\n" :
              "\r\n[CAM] Stop command failed.\r\n");
}

static void check_camera_ddr_slots(void)
{
    uart_puts("\r\n[DDR] Seeding sentinel 0xDEADBEEF into FB0..FB3...\r\n");

    for (uint32_t slot = 0U; slot < CAM_DDR_NUM_SLOTS; slot++)
    {
        volatile uint32_t *ptr = (volatile uint32_t *)(CAM_DDR_READ_BASE +
                                                       (slot * CAM_DDR_SLOT_STRIDE));
        for (uint32_t w = 0U; w < 16U; w++)
        {
            ptr[w] = CAM_DDR_SENTINEL;
        }
    }

    __asm volatile("fence" ::: "memory");
    delay_approx_ms(200U);
    __asm volatile("fence" ::: "memory");

    for (uint32_t slot = 0U; slot < CAM_DDR_NUM_SLOTS; slot++)
    {
        uint32_t addr = (uint32_t)(CAM_DDR_READ_BASE + (slot * CAM_DDR_SLOT_STRIDE));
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

        uart_puts(changed ? "[MODIFIED]\r\n" : "[UNCHANGED]\r\n");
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

    PLIC_init();
    PLIC_SetPriority(I2C1_MAIN_PLIC, 2U);
    PLIC_EnableIRQ(I2C1_MAIN_PLIC);
    set_csr(mie, MIP_MEIP);
    __enable_irq();

    (void) mss_config_clk_rst(MSS_PERIPH_MMUART_U54_1, (uint8_t) 1, PERIPHERAL_ON);
    (void) mss_config_clk_rst(MSS_PERIPH_MMUART_U54_2, (uint8_t) 1, PERIPHERAL_ON);
    (void) mss_config_clk_rst(MSS_PERIPH_MMUART_U54_3, (uint8_t) 1, PERIPHERAL_ON);
    (void) mss_config_clk_rst(MSS_PERIPH_MMUART_U54_4, (uint8_t) 1, PERIPHERAL_ON);
    (void) mss_config_clk_rst(MSS_PERIPH_CFM, (uint8_t) 1, PERIPHERAL_ON);
    (void) mss_config_clk_rst(MSS_PERIPH_GPIO1, (uint8_t) MPFS_HAL_FIRST_HART, PERIPHERAL_ON);
    (void) mss_config_clk_rst(MSS_PERIPH_GPIO2, (uint8_t) MPFS_HAL_FIRST_HART, PERIPHERAL_ON);
    (void) mss_config_clk_rst(MSS_PERIPH_I2C1, (uint8_t) MPFS_HAL_FIRST_HART, PERIPHERAL_ON);
    (void) mss_config_clk_rst(MSS_PERIPH_FIC0, (uint8_t) 1, PERIPHERAL_ON);
    (void) mss_config_clk_rst(MSS_PERIPH_FIC2, (uint8_t) 1, PERIPHERAL_ON);

    MSS_UART_init(p_uartmap_u54_1,
                  MSS_UART_115200_BAUD,
                  MSS_UART_DATA_8_BITS | MSS_UART_NO_PARITY | MSS_UART_ONE_STOP_BIT);

    MSS_UART_polled_tx(p_uartmap_u54_1, g_message1, sizeof(g_message1) - 1U);

    /* Keep existing LCD boot output working even if camera is disconnected */
    draw_color_bars();

    /* Power-enable IMX219 via GPIO1_15 and bring up I2C1 */
    cam_power_init(1U);
    uart_puts("[CAM] GPIO1_15 set HIGH.\r\n");
    cam_i2c1_init();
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
                default:
                    MSS_UART_polled_tx(p_uartmap_u54_1, g_rx_buff, g_rx_size);
                    break;
            }
            g_rx_size = 0;
        }
    }
}
