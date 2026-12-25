///////////////////////////////////////////////////////////////////////////////////////////////////
// Company: <Name>
//
// File: lcd_controller.v
// File history:
//      <Revision number>: <Date>: <Comments>
//      <Revision number>: <Date>: <Comments>
//      <Revision number>: <Date>: <Comments>
//
// Description: 
//
// <Description here>
//
// Targeted device: <Family::PolarFireSoC> <Die::MPFS095T> <Package::FCSG325>
// Author: <Name>
//
/////////////////////////////////////////////////////////////////////////////////////////////////// 

`timescale 1ns / 1ps

module lcd_controller_top (
    input  wire        clk_sys,      // Connected to OUT0_FABCLK_0 (125 MHz)
    input  wire        rst_n,        // Connected to FABRIC_RESET_N

    // Native SRAM Port B Interface (From PF_SRAM_AHBL_AXI)
    output reg  [16:0] sram_b_addr,  // Connect to B_ADDR[16:0]
    input  wire [31:0] sram_b_dout,  // Connect to B_DOUT[31:0]

    // Physical ILI9488 Interface (To Leopard Imaging Board)
    output reg         lcd_rst,      // NEW: Hardware controlled reset
    output reg         lcd_cs,       // Connect to cs_o
    output reg         lcd_rs,       // Connect to dc_o
    output reg         lcd_wr,       // Connect to lcd_wr_o
    output wire        lcd_rd,       // Tie high (1'b1) 
    output reg  [7:0]  lcd_d         // Connect to data_o[7:0]
);

    // =========================================================================
    // System Parameters
    // =========================================================================
    localparam SYS_CLK_FREQ = 125000000; // 125 MHz
    localparam DLY_120MS    = (SYS_CLK_FREQ / 1000) * 120;
    localparam DLY_20MS     = (SYS_CLK_FREQ / 1000) * 20;
    localparam MAX_ADDR     = 17'd76799; // 320x480 = 153600 pixels / 2 

    reg        tx_start;
    reg  [7:0] tx_data;
    reg        tx_is_cmd;
    reg        tx_busy;

    // =========================================================================
    // Main FSM States
    // =========================================================================
    localparam 
        ST_HW_RST_LOW  = 4'd0,
        ST_HW_RST_HIGH = 4'd1,
        ST_INIT_SEQ    = 4'd2,
        ST_CASET       = 4'd3,
        ST_PASET       = 4'd4,
        ST_RAMWR       = 4'd5,
        ST_SRAM_REQ    = 4'd6,
        ST_SRAM_ACK    = 4'd7,
        ST_SEND_PIX    = 4'd8,
        ST_TX_WAIT     = 4'd9,
        ST_DELAY_WAIT  = 4'd10;

    reg [3:0]  main_state;
    reg [3:0]  return_state;
    reg [3:0]  seq_step;
    reg [24:0] delay_cnt;

    assign lcd_rd = 1'b1; 

    // =========================================================================
    // TX State Machine - 125 MHz Adjusted (56ns write cycle)
    // =========================================================================
    reg [2:0] tx_state;
    localparam TX_IDLE=0, TX_SETUP=1, TX_LOW_1=2, TX_LOW_2=3, TX_LOW_3=4, TX_HIGH_1=5, TX_HIGH_2=6, TX_HIGH_3=7;

    always @(posedge clk_sys or negedge rst_n) begin
        if (!rst_n) begin
            tx_state <= TX_IDLE;
            lcd_cs   <= 1'b1;
            lcd_wr   <= 1'b1;
            lcd_rs   <= 1'b1;
            lcd_d    <= 8'h00;
            tx_busy  <= 1'b0;
        end else begin
            case (tx_state)
                TX_IDLE: begin
                    if (tx_start) begin
                        lcd_cs  <= 1'b0;
                        lcd_rs  <= ~tx_is_cmd; 
                        lcd_d   <= tx_data;
                        tx_state<= TX_SETUP;
                        tx_busy <= 1'b1;
                    end else begin
                        lcd_cs  <= 1'b1;
                        lcd_wr  <= 1'b1;
                        tx_busy <= 1'b0;
                    end
                end
                TX_SETUP:  begin lcd_wr <= 1'b0; tx_state <= TX_LOW_1; end
                TX_LOW_1:  tx_state <= TX_LOW_2;
                TX_LOW_2:  tx_state <= TX_LOW_3;
                TX_LOW_3:  begin lcd_wr <= 1'b1; tx_state <= TX_HIGH_1; end
                TX_HIGH_1: tx_state <= TX_HIGH_2; 
                TX_HIGH_2: tx_state <= TX_HIGH_3; 
                TX_HIGH_3: tx_state <= TX_IDLE;   
            endcase
        end
    end

    // =========================================================================
    // Master Display FSM
    // =========================================================================
    always @(posedge clk_sys or negedge rst_n) begin
        if (!rst_n) begin
            main_state   <= ST_HW_RST_LOW;
            delay_cnt    <= DLY_20MS; // Start with 20ms reset pulse
            lcd_rst      <= 1'b0;     // Drive display reset low
            seq_step     <= 0;
            sram_b_addr  <= 0;
            tx_start     <= 0;
        end else begin
            case (main_state)
                
                // -------------------------------------------------------------
                // Hardware Reset Sequence
                // -------------------------------------------------------------
                ST_HW_RST_LOW: begin
                    lcd_rst <= 1'b0;
                    if (delay_cnt == 0) begin
                        lcd_rst    <= 1'b1; // Release reset
                        delay_cnt  <= DLY_120MS; // Wait 120ms for ILI9488 to wake up
                        main_state <= ST_HW_RST_HIGH;
                    end else delay_cnt <= delay_cnt - 1;
                end

                ST_HW_RST_HIGH: begin
                    lcd_rst <= 1'b1;
                    if (delay_cnt == 0) begin
                        main_state <= ST_INIT_SEQ;
                        seq_step   <= 0;
                    end else delay_cnt <= delay_cnt - 1;
                end

// -------------------------------------------------------------
                // Initialization Sequence (Sleep Out -> Config -> Display On)
                // -------------------------------------------------------------
                ST_INIT_SEQ: begin
                    case (seq_step)
                        0: begin tx_is_cmd <= 1; tx_data <= 8'h11; tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_INIT_SEQ; seq_step <= 1; end // Sleep Out
                        1: begin delay_cnt <= DLY_120MS; main_state <= ST_DELAY_WAIT; return_state <= ST_INIT_SEQ; seq_step <= 2; end
                        
                        2: begin tx_is_cmd <= 1; tx_data <= 8'h3A; tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_INIT_SEQ; seq_step <= 3; end // Pixel Format
                        3: begin tx_is_cmd <= 0; tx_data <= 8'h55; tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_INIT_SEQ; seq_step <= 4; end // 16-bit
                        
                        // NEW: Memory Access Control (36h)
                        4: begin tx_is_cmd <= 1; tx_data <= 8'h36; tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_INIT_SEQ; seq_step <= 5; end // MADCTL
                        5: begin tx_is_cmd <= 0; tx_data <= 8'h28; tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_INIT_SEQ; seq_step <= 6; end // 00h = RGB Mode
                        
                        6: begin tx_is_cmd <= 1; tx_data <= 8'h29; tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_INIT_SEQ; seq_step <= 7; end // Display ON
                        7: begin delay_cnt <= DLY_20MS; main_state <= ST_DELAY_WAIT; return_state <= ST_INIT_SEQ; seq_step <= 8; end
                        8: begin main_state <= ST_CASET; seq_step <= 0; end
                    endcase
                end

                // -------------------------------------------------------------
                // Column Address Set (0 to 319)
                // -------------------------------------------------------------
                ST_CASET: begin
                    case (seq_step)
                        0: begin tx_is_cmd <= 1; tx_data <= 8'h2A; tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_CASET; seq_step <= 1; end
                        1: begin tx_is_cmd <= 0; tx_data <= 8'h00; tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_CASET; seq_step <= 2; end
                        2: begin tx_is_cmd <= 0; tx_data <= 8'h00; tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_CASET; seq_step <= 3; end
                        3: begin tx_is_cmd <= 0; tx_data <= 8'h01; tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_CASET; seq_step <= 4; end
                        4: begin tx_is_cmd <= 0; tx_data <= 8'hDF; tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_CASET; seq_step <= 5; end
                        5: begin main_state <= ST_PASET; seq_step <= 0; end
                    endcase
                end

                // -------------------------------------------------------------
                // Page Address Set (0 to 479)
                // -------------------------------------------------------------
                ST_PASET: begin
                    case (seq_step)
                        0: begin tx_is_cmd <= 1; tx_data <= 8'h2B; tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_PASET; seq_step <= 1; end
                        1: begin tx_is_cmd <= 0; tx_data <= 8'h00; tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_PASET; seq_step <= 2; end
                        2: begin tx_is_cmd <= 0; tx_data <= 8'h00; tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_PASET; seq_step <= 3; end
                        3: begin tx_is_cmd <= 0; tx_data <= 8'h01; tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_PASET; seq_step <= 4; end
                        4: begin tx_is_cmd <= 0; tx_data <= 8'h3F; tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_PASET; seq_step <= 5; end
                        5: begin main_state <= ST_RAMWR; seq_step <= 0; end
                    endcase
                end

                // -------------------------------------------------------------
                // Memory Write Command (2Ch)
                // -------------------------------------------------------------
                ST_RAMWR: begin
                    if (seq_step == 0) begin
                        tx_is_cmd <= 1; tx_data <= 8'h2C; tx_start <= 1;
                        main_state <= ST_TX_WAIT; return_state <= ST_RAMWR; seq_step <= 1;
                    end else begin
                        main_state <= ST_SRAM_REQ;
                    end
                end

                ST_SRAM_REQ: main_state <= ST_SRAM_ACK; // Give SRAM time to output data

                ST_SRAM_ACK: begin
                    main_state <= ST_SEND_PIX;
                    seq_step   <= 0;
                end

                // -------------------------------------------------------------
                // Deserialize 32-bit SRAM output into 4 sequential 8-bit TX writes
                // -------------------------------------------------------------
                ST_SEND_PIX: begin
                    case (seq_step)
                        0: begin tx_is_cmd <= 0; tx_data <= sram_b_dout[15:8];  tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_SEND_PIX; seq_step <= 1; end
                        1: begin tx_is_cmd <= 0; tx_data <= sram_b_dout[7:0];   tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_SEND_PIX; seq_step <= 2; end
                        2: begin tx_is_cmd <= 0; tx_data <= sram_b_dout[31:24]; tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_SEND_PIX; seq_step <= 3; end
                        3: begin tx_is_cmd <= 0; tx_data <= sram_b_dout[23:16]; tx_start <= 1; main_state <= ST_TX_WAIT; return_state <= ST_SEND_PIX; seq_step <= 4; end
                        4: begin
                            sram_b_addr <= sram_b_addr + 1;
                            if (sram_b_addr == MAX_ADDR) begin
                                sram_b_addr <= 0;
                                main_state  <= ST_CASET; 
                            end else begin
                                main_state  <= ST_SRAM_REQ;
                            end
                        end
                    endcase
                end

                ST_TX_WAIT: begin
                    tx_start <= 0; 
                    if (!tx_busy && tx_start == 0) main_state <= return_state;
                end

                ST_DELAY_WAIT: begin
                    if (delay_cnt == 0) main_state <= return_state;
                    else delay_cnt <= delay_cnt - 1;
                end

                default: main_state <= ST_HW_RST_LOW;
            endcase
        end
    end

endmodule