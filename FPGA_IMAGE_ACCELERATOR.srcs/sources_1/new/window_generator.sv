`timescale 1ns / 1ps

module window_generator #(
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

    // ==========================================
    // COUNTER WIDTHS
    // ==========================================

    localparam COL_W = (IMAGE_WIDTH <= 1) ? 1 : $clog2(IMAGE_WIDTH);
    localparam ROW_W = (IMAGE_HEIGHT <= 1) ? 1 : $clog2(IMAGE_HEIGHT);


    // ==========================================
    // PIXEL POSITION COUNTERS
    // ==========================================

    logic [COL_W-1:0] col_count;
    logic [ROW_W-1:0] row_count;


    // ==========================================
    // BRAM-BASED LINE BUFFERS
    // ==========================================

    (* ram_style = "block" *)
    logic [7:0] linebuf1 [0:IMAGE_WIDTH-1];

    (* ram_style = "block" *)
    logic [7:0] linebuf2 [0:IMAGE_WIDTH-1];


    // Synchronous BRAM read outputs

    logic [7:0] prev_row_pixel;
    logic [7:0] prev2_row_pixel;


    // ==========================================
    // PIPELINE ALIGNMENT REGISTERS
    // ==========================================

    logic [7:0] pixel_d1;

    logic [COL_W-1:0] col_d1;
    logic [ROW_W-1:0] row_d1;

    logic valid_d1;


    // ==========================================
    // HORIZONTAL SHIFT REGISTERS
    // ==========================================

    logic [7:0] top0, top1, top2;
    logic [7:0] mid0, mid1, mid2;
    logic [7:0] bot0, bot1, bot2;


    // ==========================================
    // BRAM READ AND WRITE OPERATIONS
    // ==========================================

    always_ff @(posedge clk) begin

        // Read previous row and two-rows-old data
        if (pixel_valid) begin

            prev_row_pixel  <= linebuf1[col_count];
            prev2_row_pixel <= linebuf2[col_count];

            // Store incoming pixel in first line buffer
            linebuf1[col_count] <= pixel_in;

        end

        // Store previous-row data in second line buffer
        // using the delayed BRAM read result.

        if (valid_d1) begin

            linebuf2[col_d1] <= prev_row_pixel;

        end

    end


    // ==========================================
    // PIXEL AND ADDRESS PIPELINE
    // ==========================================

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            valid_d1 <= 1'b0;

            pixel_d1 <= 0;

            col_d1 <= 0;
            row_d1 <= 0;

        end

        else begin

            valid_d1 <= pixel_valid;

            if (pixel_valid) begin

                pixel_d1 <= pixel_in;

                col_d1 <= col_count;
                row_d1 <= row_count;

            end

        end

    end


    // ==========================================
    // WINDOW GENERATION
    // ==========================================

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            top0 <= 0;
            top1 <= 0;
            top2 <= 0;

            mid0 <= 0;
            mid1 <= 0;
            mid2 <= 0;

            bot0 <= 0;
            bot1 <= 0;
            bot2 <= 0;

            window_valid <= 0;

        end

        else begin

            window_valid <= 0;

            if (valid_d1) begin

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
                bot2 <= pixel_d1;


                // Generate valid 3x3 window
                if ((row_d1 >= 2) && (col_d1 >= 2))
                    window_valid <= 1'b1;

            end

        end

    end


    // ==========================================
    // PIXEL POSITION COUNTERS
    // ==========================================

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            col_count <= 0;
            row_count <= 0;

        end

        else if (pixel_valid) begin

            if (col_count == IMAGE_WIDTH - 1) begin

                col_count <= 0;

                if (row_count == IMAGE_HEIGHT - 1)
                    row_count <= 0;

                else
                    row_count <= row_count + 1'b1;

            end

            else begin

                col_count <= col_count + 1'b1;

            end

        end

    end


    // ==========================================
    // WINDOW OUTPUT CONNECTIONS
    // ==========================================

    assign p00 = top0;
    assign p01 = top1;
    assign p02 = top2;

    assign p10 = mid0;
    assign p11 = mid1;
    assign p12 = mid2;

    assign p20 = bot0;
    assign p21 = bot1;
    assign p22 = bot2;

endmodule