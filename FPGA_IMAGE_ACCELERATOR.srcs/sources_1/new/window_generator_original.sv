`timescale 1ns / 1ps

module window_generator_original #(
    parameter IMAGE_WIDTH  = 640,
    parameter IMAGE_HEIGHT = 480
)(
    input logic clk,
    input logic rst_n,

    input logic pixel_valid,
    input logic [7:0] pixel_in,

    output logic window_valid,

    output logic [7:0] p00, p01, p02,
    output logic [7:0] p10, p11, p12,
    output logic [7:0] p20, p21, p22
);

    // Column and row counters
    localparam COL_W = $clog2(IMAGE_WIDTH);
    localparam ROW_W = $clog2(IMAGE_HEIGHT);

    logic [COL_W-1:0] col_count;
    logic [ROW_W-1:0] row_count;

    // Two line buffers
    logic [7:0] linebuf1 [0:IMAGE_WIDTH-1];
    logic [7:0] linebuf2 [0:IMAGE_WIDTH-1];

    // Pixels read from the line buffers
    logic [7:0] prev_row_pixel;
    logic [7:0] prev2_row_pixel;

    // Horizontal shift registers
    logic [7:0] top0, top1, top2;
    logic [7:0] mid0, mid1, mid2;
    logic [7:0] bot0, bot1, bot2;

    // Read the previous two rows
    always_comb begin
        prev_row_pixel  = linebuf1[col_count];
        prev2_row_pixel = linebuf2[col_count];
    end

    // Connect shift registers to output window
    assign p00 = top0;
    assign p01 = top1;
    assign p02 = top2;

    assign p10 = mid0;
    assign p11 = mid1;
    assign p12 = mid2;

    assign p20 = bot0;
    assign p21 = bot1;
    assign p22 = bot2;

    // Update memories and sliding window
    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            col_count <= 0;
            row_count <= 0;
            window_valid <= 0;

            top0 <= 0; top1 <= 0; top2 <= 0;
            mid0 <= 0; mid1 <= 0; mid2 <= 0;
            bot0 <= 0; bot1 <= 0; bot2 <= 0;

        end
        else begin

            window_valid <= 0;

            if (pixel_valid) begin

                // Update line buffers
                linebuf2[col_count] <= prev_row_pixel;
                linebuf1[col_count] <= pixel_in;

                // Shift top row
                top0 <= top1;
                top1 <= top2;
                top2 <= prev2_row_pixel;

                // Shift middle row
                mid0 <= mid1;
                mid1 <= mid2;
                mid2 <= prev_row_pixel;

                // Shift bottom row
                bot0 <= bot1;
                bot1 <= bot2;
                bot2 <= pixel_in;

                // A valid 3x3 window exists from row 2, column 2
                if ((row_count >= 2) && (col_count >= 2))
                    window_valid <= 1;

                // Update pixel position
                if (col_count == IMAGE_WIDTH - 1) begin

                    col_count <= 0;

                    if (row_count == IMAGE_HEIGHT - 1)
                        row_count <= 0;
                    else
                        row_count <= row_count + 1;

                end
                else begin
                    col_count <= col_count + 1;
                end

            end
        end
    end
endmodule