`timescale 1ns / 1ps

module sobel_pipeline (
    input logic clk,
    input logic rst_n,

    input logic window_valid,

    input logic [7:0] p00, p01, p02,
    input logic [7:0] p10, p11, p12,
    input logic [7:0] p20, p21, p22,

    input logic [10:0] threshold,

    output logic edge_valid,
    output logic [7:0] edge_pixel
);

    // ==========================================
    // STAGE 1: WEIGHTED PIXEL SUMS
    // ==========================================

    logic [9:0] right_sum;
    logic [9:0] left_sum;
    logic [9:0] bottom_sum;
    logic [9:0] top_sum;

    logic valid_stage1;
    logic [10:0] threshold_stage1;

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            right_sum <= 0;
            left_sum <= 0;
            bottom_sum <= 0;
            top_sum <= 0;

            valid_stage1 <= 0;
            threshold_stage1 <= 0;

        end

        else begin

            valid_stage1 <= window_valid;

            if (window_valid) begin

                right_sum <= {2'b00, p02}
                           + ({2'b00, p12} << 1)
                           + {2'b00, p22};

                left_sum <= {2'b00, p00}
                          + ({2'b00, p10} << 1)
                          + {2'b00, p20};

                bottom_sum <= {2'b00, p20}
                            + ({2'b00, p21} << 1)
                            + {2'b00, p22};

                top_sum <= {2'b00, p00}
                         + ({2'b00, p01} << 1)
                         + {2'b00, p02};

                threshold_stage1 <= threshold;

            end
        end
    end


    // ==========================================
    // STAGE 2: GRADIENT CALCULATION
    // ==========================================

    logic signed [10:0] gx;
    logic signed [10:0] gy;

    logic valid_stage2;
    logic [10:0] threshold_stage2;

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            gx <= 0;
            gy <= 0;

            valid_stage2 <= 0;
            threshold_stage2 <= 0;

        end

        else begin

            valid_stage2 <= valid_stage1;

            if (valid_stage1) begin

                gx <= $signed({1'b0, right_sum})
                    - $signed({1'b0, left_sum});

                gy <= $signed({1'b0, bottom_sum})
                    - $signed({1'b0, top_sum});

                threshold_stage2 <= threshold_stage1;

            end
        end
    end


    // ==========================================
    // STAGE 3: ABSOLUTE VALUE
    // ==========================================

    logic [10:0] abs_gx;
    logic [10:0] abs_gy;

    logic valid_stage3;
    logic [10:0] threshold_stage3;

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            abs_gx <= 0;
            abs_gy <= 0;

            valid_stage3 <= 0;
            threshold_stage3 <= 0;

        end

        else begin

            valid_stage3 <= valid_stage2;

            if (valid_stage2) begin

                abs_gx <= gx[10] ? -gx : gx;
                abs_gy <= gy[10] ? -gy : gy;

                threshold_stage3 <= threshold_stage2;

            end
        end
    end


    // ==========================================
    // STAGE 4: MAGNITUDE CALCULATION
    // ==========================================

    logic [11:0] magnitude;
    logic [11:0] magnitude_reg;

    logic valid_stage4;
    logic [10:0] threshold_stage4;

    always_comb begin

        magnitude = {1'b0, abs_gx}
                  + {1'b0, abs_gy};

    end


    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            magnitude_reg <= 0;

            valid_stage4 <= 0;
            threshold_stage4 <= 0;

        end

        else begin

            valid_stage4 <= valid_stage3;

            if (valid_stage3) begin

                magnitude_reg <= magnitude;

                threshold_stage4 <= threshold_stage3;

            end
        end
    end


    // ==========================================
    // STAGE 5: THRESHOLD COMPARISON
    // ==========================================

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            edge_pixel <= 0;
            edge_valid <= 0;

        end

        else begin

            edge_valid <= valid_stage4;

            if (valid_stage4) begin

                if (magnitude_reg >= {1'b0, threshold_stage4})
                    edge_pixel <= 8'd255;

                else
                    edge_pixel <= 8'd0;

            end
        end
    end

endmodule