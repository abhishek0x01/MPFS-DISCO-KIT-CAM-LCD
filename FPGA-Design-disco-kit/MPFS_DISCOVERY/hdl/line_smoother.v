`timescale 1ns / 1ps

module line_smoother #(
    parameter integer LINE_WORDS  = 320, // 1280 px / 4 px per packed word = 320 words
    parameter integer GAP_TIMEOUT = 256, // ~2.1 us at 120 MHz (> mid-line gaps, << H-blank)
    parameter integer ADDR_W      = 9    // 512 words max per bank
)(
    input  wire        clk,
    input  wire        reset_n,

    input  wire        frame_valid_i,
    input  wire        line_valid_i,
    input  wire [31:0] data_i,

    output reg         frame_valid_o,
    output reg         line_valid_o,
    output reg  [31:0] data_o
);

    localparam [ADDR_W:0]   LINE_WORDS_LP  = LINE_WORDS;
    localparam [ADDR_W-1:0] LINE_LAST_WORD = LINE_WORDS_LP[ADDR_W-1:0] - 1'b1;
    localparam [15:0]       GAP_TIMEOUT_LP = GAP_TIMEOUT;
    localparam [15:0]       GAP_LAST_CNT   = GAP_TIMEOUT_LP - 16'd1;

    // Ping-pong RAM: 2 banks x 512 words x 32 bits (1024 x 32 total)
    // Kept outside async-reset processes for clean LSRAM inference.
    reg [31:0] line_mem [0:(1 << (ADDR_W + 1)) - 1];

    // 1-pixel/clk -> 4-pixel/word packer state (data_i[7:0] = P0, P1, P2, P3)
    reg [1:0]  pix_sub;
    reg [7:0]  p0_reg;
    reg [7:0]  p1_reg;
    reg [7:0]  p2_reg;

    // Write side state
    reg               wr_bank;
    reg [ADDR_W-1:0]  wr_cnt;
    reg [15:0]        gap_cnt;
    reg               fv_d;

    // Bank handshake
    reg [1:0]         bank_full;
    reg [ADDR_W:0]    bank_len [0:1];

    // Read (replay) side state
    reg               rd_bank;
    reg               rd_active;
    reg [ADDR_W:0]    rd_cnt;
    reg [ADDR_W:0]    rd_len;
    reg [31:0]        rd_data_reg;
    reg               rd_valid_reg;

    // Tail counter to hold frame_valid_o past the end of the last line
    reg [4:0]         fv_tail_cnt;

    wire        fv_fall            = fv_d & ~frame_valid_i;
    wire        pix_wr_en          = line_valid_i && !bank_full[wr_bank];
    wire        word_wr_en         = pix_wr_en && (pix_sub == 2'd3);
    wire [31:0] packed_word        = {data_i[7:0], p2_reg, p1_reg, p0_reg};

    wire        line_in_progress   = (wr_cnt != {ADDR_W{1'b0}}) || (pix_sub != 2'd0);
    wire        commit_by_timeout  = (!line_valid_i) && (wr_cnt >= 16) && (gap_cnt == GAP_LAST_CNT);
    wire        commit_by_fv_fall  = (!line_valid_i) && fv_fall && (wr_cnt >= 16);
    wire        discard_short_line = (!line_valid_i) && line_in_progress && (wr_cnt < 16) &&
                                     (fv_fall || (gap_cnt == GAP_LAST_CNT));

    wire        rd_start           = (!rd_active) && bank_full[rd_bank];
    wire        rd_en              = rd_start || rd_active;
    wire [ADDR_W:0] rd_addr        = rd_start ? {rd_bank, {ADDR_W{1'b0}}}
                                              : {rd_bank, rd_cnt[ADDR_W-1:0]};
    wire        rd_finishing       = rd_active && (rd_cnt == (rd_len - 1'b1));

    // Dedicated RAM write block (no async reset)
    always @(posedge clk) begin
        if (word_wr_en) begin
            line_mem[{wr_bank, wr_cnt}] <= packed_word;
        end
    end

    // Dedicated RAM read block (no async reset)
    always @(posedge clk) begin
        if (rd_en) begin
            rd_data_reg <= line_mem[rd_addr];
        end
    end

    // Pixel packer, write pointers, gap timeout, and bank commit logic
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            pix_sub     <= 2'd0;
            p0_reg      <= 8'd0;
            p1_reg      <= 8'd0;
            p2_reg      <= 8'd0;
            wr_bank     <= 1'b0;
            wr_cnt      <= {ADDR_W{1'b0}};
            gap_cnt     <= 16'd0;
            fv_d        <= 1'b0;
            bank_full   <= 2'b00;
            bank_len[0] <= {(ADDR_W+1){1'b0}};
            bank_len[1] <= {(ADDR_W+1){1'b0}};
        end else begin
            fv_d <= frame_valid_i;

            if (rd_finishing) begin
                bank_full[rd_bank] <= 1'b0;
            end

            if (pix_wr_en) begin
                gap_cnt <= 16'd0;
                case (pix_sub)
                    2'd0: begin
                        p0_reg  <= data_i[7:0];
                        pix_sub <= 2'd1;
                    end
                    2'd1: begin
                        p1_reg  <= data_i[7:0];
                        pix_sub <= 2'd2;
                    end
                    2'd2: begin
                        p2_reg  <= data_i[7:0];
                        pix_sub <= 2'd3;
                    end
                    default: begin
                        pix_sub <= 2'd0;
                        if (wr_cnt == LINE_LAST_WORD) begin
                            bank_len[wr_bank]  <= LINE_WORDS_LP;
                            bank_full[wr_bank] <= 1'b1;
                            wr_bank            <= ~wr_bank;
                            wr_cnt             <= {ADDR_W{1'b0}};
                        end else begin
                            wr_cnt <= wr_cnt + 1'b1;
                        end
                    end
                endcase
            end else if (!line_valid_i && line_in_progress) begin
                if (commit_by_timeout || commit_by_fv_fall) begin
                    bank_len[wr_bank]  <= {1'b0, wr_cnt};
                    bank_full[wr_bank] <= 1'b1;
                    wr_bank            <= ~wr_bank;
                    wr_cnt             <= {ADDR_W{1'b0}};
                    pix_sub            <= 2'd0;
                    gap_cnt            <= 16'd0;
                end else if (discard_short_line) begin
                    wr_cnt  <= {ADDR_W{1'b0}};
                    pix_sub <= 2'd0;
                    gap_cnt <= 16'd0;
                end else begin
                    gap_cnt <= gap_cnt + 16'd1;
                end
            end else begin
                gap_cnt <= 16'd0;
            end
        end
    end

    // Read control and output register stage
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            rd_bank      <= 1'b0;
            rd_active    <= 1'b0;
            rd_cnt       <= {(ADDR_W+1){1'b0}};
            rd_len       <= {(ADDR_W+1){1'b0}};
            rd_valid_reg <= 1'b0;
            line_valid_o <= 1'b0;
            data_o       <= 32'd0;
        end else begin
            if (!rd_active) begin
                if (bank_full[rd_bank]) begin
                    rd_active    <= 1'b1;
                    rd_len       <= bank_len[rd_bank];
                    rd_cnt       <= {{ADDR_W{1'b0}}, 1'b1};
                    rd_valid_reg <= 1'b1;
                end else begin
                    rd_valid_reg <= 1'b0;
                end
            end else begin
                rd_valid_reg <= 1'b1;
                if (rd_cnt == (rd_len - 1'b1)) begin
                    rd_active <= 1'b0;
                    rd_bank   <= ~rd_bank;
                    rd_cnt    <= {(ADDR_W+1){1'b0}};
                end else begin
                    rd_cnt <= rd_cnt + 1'b1;
                end
            end

            line_valid_o <= rd_valid_reg;
            data_o       <= rd_data_reg;
        end
    end

    // Stretch frame_valid_o until the last buffered line finishes draining
    wire pipe_busy = line_in_progress || (bank_full != 2'b00) ||
                     rd_active || rd_valid_reg || line_valid_o;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            frame_valid_o <= 1'b0;
            fv_tail_cnt   <= 5'd0;
        end else begin
            if (frame_valid_i || pipe_busy) begin
                frame_valid_o <= 1'b1;
                fv_tail_cnt   <= 5'd16;
            end else if (fv_tail_cnt != 5'd0) begin
                frame_valid_o <= 1'b1;
                fv_tail_cnt   <= fv_tail_cnt - 1'b1;
            end else begin
                frame_valid_o <= 1'b0;
            end
        end
    end

endmodule
