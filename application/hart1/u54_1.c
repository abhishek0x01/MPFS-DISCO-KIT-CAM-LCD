/*******************************************************************************
 * Copyright 2019 Microchip FPGA Embedded Systems Solutions.
 *
 * SPDX-License-Identifier: MIT
 *
 * @file u54_1.c
 * @author Microchip FPGA Embedded Systems Solutions
 * @brief Application code running on u54_1 (Parallel LCD Color Bars & Black Screen)
 *
 */

#include "stdlib.h"
#include "mpfs_hal/mss_hal.h"
#include "drivers/mss/mss_mmuart/mss_uart.h"
#include "inc/common.h"
#include "drivers/mss/mss_gpio/mss_gpio.h"
#include "inc/uart_mapping.h"

extern struct mss_uart_instance* p_uartmap_u54_1;

const uint8_t g_message1[] =
        "\r\n\r\n\r\n **** PolarFire SoC Parallel LCD Demo example ****\r\n\r\n\r\n";

const uint8_t g_message2[] = "\r\n\
 _______________________________________\r\n\
|    PolarFire SoC Parallel LCD Panel   |\r\n\
| Menu:                                 |\r\n\
| 1. Display Color Bars                 |\r\n\
| 2. Display Black Screen               |\r\n\
|_______________________________________|\r\n\
 Enter your choice:                      \r\n";

#define RX_BUFF_SIZE    10U

uint8_t g_rx_buff[RX_BUFF_SIZE] = {0};
volatile uint8_t g_rx_size = 0U;

/* Corrected BGR565 Colors for your specific panel */
#define COLOR_BLACK   0x0000
#define COLOR_WHITE   0xFFFF
#define COLOR_BLUE    0xF800
#define COLOR_GREEN   0x07E0
#define COLOR_RED     0x001F
#define COLOR_YELLOW  0x07FF
#define COLOR_CYAN    0xFFE0
#define COLOR_MAGENTA 0xF81F

/* Landscape Mode (0x68 MADCTL configuration) */
#define DISPLAY_WIDTH  480U
#define DISPLAY_HEIGHT 320U
#define FRAMEBUFFER_WORDS ((DISPLAY_WIDTH * DISPLAY_HEIGHT) / 2U)

/* AXI Base Address for the PF_SRAM_AHBL_AXI */
volatile uint32_t* frame_buffer = (volatile uint32_t*)0x60080000;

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

    __enable_irq();

    (void) mss_config_clk_rst(MSS_PERIPH_MMUART_U54_1, (uint8_t) 1, PERIPHERAL_ON);
    (void) mss_config_clk_rst(MSS_PERIPH_MMUART_U54_2, (uint8_t) 1, PERIPHERAL_ON);
    (void) mss_config_clk_rst(MSS_PERIPH_MMUART_U54_3, (uint8_t) 1, PERIPHERAL_ON);
    (void) mss_config_clk_rst(MSS_PERIPH_MMUART_U54_4, (uint8_t) 1, PERIPHERAL_ON);
    (void) mss_config_clk_rst(MSS_PERIPH_CFM, (uint8_t) 1, PERIPHERAL_ON);
    (void) mss_config_clk_rst(MSS_PERIPH_GPIO2, (uint8_t) MPFS_HAL_FIRST_HART, PERIPHERAL_ON);
    (void) mss_config_clk_rst(MSS_PERIPH_FIC0, (uint8_t) 1, PERIPHERAL_ON);

    MSS_UART_init(p_uartmap_u54_1,
                  MSS_UART_115200_BAUD,
                  MSS_UART_DATA_8_BITS | MSS_UART_NO_PARITY | MSS_UART_ONE_STOP_BIT);

    MSS_UART_polled_tx(p_uartmap_u54_1, g_message1, sizeof(g_message1));
    MSS_UART_polled_tx(p_uartmap_u54_1, g_message2, sizeof(g_message2));

    draw_color_bars();

    while (1u)
    {
        g_rx_size = MSS_UART_get_rx(p_uartmap_u54_1, g_rx_buff, sizeof(g_rx_buff));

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
                default:
                    MSS_UART_polled_tx_string(p_uartmap_u54_1, g_rx_buff);
                    break;
            }
            g_rx_size = 0;
        }
    }
}

