`timescale 1ns / 1ps
module sobel_tb;

    // Input pixel declarations
    logic [7:0] p00, p01, p02;
    logic [7:0] p10, p11, p12;
    logic [7:0] p20, p21, p22;

    logic [10:0] threshold;

    // Output declaration
    logic [7:0] edge_pixel;

    // Instantiate the Sobel core
    sobel_core dut (
        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),

        .threshold(threshold),

        .edge_pixel(edge_pixel)
    );

    initial begin

        // Test 1: Strong vertical edge
        p00 = 10;  p01 = 10;  p02 = 200;
        p10 = 10;  p11 = 10;  p12 = 200;
        p20 = 10;  p21 = 10;  p22 = 200;

        threshold = 100;

        #10;

        $display("TEST 1: Expected = 255, Actual = %0d",
                  edge_pixel);

        // Test 2: No edge
        p00 = 100; p01 = 100; p02 = 100;
        p10 = 100; p11 = 100; p12 = 100;
        p20 = 100; p21 = 100; p22 = 100;

        #10;

        $display("TEST 2: Expected = 0, Actual = %0d",
                  edge_pixel);

        // Test 3: Strong horizontal edge
        p00 = 10;  p01 = 10;  p02 = 10;
        p10 = 10;  p11 = 10;  p12 = 10;
        p20 = 200; p21 = 200; p22 = 200;

        #10;

        $display("TEST 3: Expected = 255, Actual = %0d",
                  edge_pixel);

        // Test 4: Edge below threshold
        p00 = 10;  p01 = 10;  p02 = 20;
        p10 = 10;  p11 = 10;  p12 = 20;
        p20 = 10;  p21 = 10;  p22 = 20;

        threshold = 200;

        #10;

        $display("TEST 4: Expected = 0, Actual = %0d",
                  edge_pixel);

        $finish;

    end

endmodule
