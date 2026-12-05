`timescale 1ns / 1ps

module sobel_core (
    input  logic [7:0] p00, p01, p02,
    input  logic [7:0] p10, p11, p12,
    input  logic [7:0] p20, p21, p22,

    input  logic [10:0] threshold,

    output logic [7:0] edge_pixel
);

    // Extend unsigned pixels to 12-bit signed values
    logic signed [11:0] gx;
    logic signed [11:0] gy;

    logic signed [11:0] abs_gx;
    logic signed [11:0] abs_gy;

    logic [11:0] magnitude;

    // Calculate horizontal gradient
    always_comb begin
        gx = ( $signed({4'b0000, p02})
             + ($signed({4'b0000, p12}) <<< 1)
             + $signed({4'b0000, p22}) )
           - ( $signed({4'b0000, p00})
             + ($signed({4'b0000, p10}) <<< 1)
             + $signed({4'b0000, p20}) );

        // Calculate vertical gradient
        gy = ( $signed({4'b0000, p20})
             + ($signed({4'b0000, p21}) <<< 1)
             + $signed({4'b0000, p22}) )
           - ( $signed({4'b0000, p00})
             + ($signed({4'b0000, p01}) <<< 1)
             + $signed({4'b0000, p02}) );

        // Absolute values
        abs_gx = (gx < 0) ? -gx : gx;
        abs_gy = (gy < 0) ? -gy : gy;

        // Approximate gradient magnitude
        magnitude = abs_gx + abs_gy;

        // Apply threshold
        if (magnitude >= threshold)
            edge_pixel = 8'd255;
        else
            edge_pixel = 8'd0;
    end

endmodule
