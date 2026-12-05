`timescale 1ns / 1ps

module window_generator_tb;

    // Clock and reset
    logic clk;
    logic rst_n;

    // Input pixel stream
    logic pixel_valid;
    logic [7:0] pixel_in;

    // Output window
    logic window_valid;

    logic [7:0] p00, p01, p02;
    logic [7:0] p10, p11, p12;
    logic [7:0] p20, p21, p22;

    integer window_count;

    // Instantiate the window generator with a 5x5 image
    window_generator #(
        .IMAGE_WIDTH(5),
        .IMAGE_HEIGHT(5)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),

        .pixel_valid(pixel_valid),
        .pixel_in(pixel_in),

        .window_valid(window_valid),

        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22)
    );

    // Generate a clock with 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Task to send one pixel
    task automatic send_pixel(input logic [7:0] value);
        begin
            @(negedge clk);
            pixel_valid = 1;
            pixel_in = value;

            @(posedge clk);
            #1;

            if (window_valid) begin
                window_count = window_count + 1;

                $display("--------------------------------");
                $display("Window %0d", window_count);

                $display("%0d %0d %0d", p00, p01, p02);
                $display("%0d %0d %0d", p10, p11, p12);
                $display("%0d %0d %0d", p20, p21, p22);
            end
        end
    endtask

    // Main test
    integer i;

    initial begin

        rst_n = 0;
        pixel_valid = 0;
        pixel_in = 0;
        window_count = 0;

        // Apply reset
        repeat(2) @(posedge clk);

        @(negedge clk);
        rst_n = 1;

        // Send the 5x5 image pixels: 1 to 25
        for (i = 1; i <= 25; i = i + 1) begin
            send_pixel(i);
        end

        // Stop sending pixels
        @(negedge clk);
        pixel_valid = 0;
        pixel_in = 0;

        #10;

        $display("--------------------------------");
        $display("Total valid windows = %0d", window_count);

        if (window_count == 9)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        $finish;
    end

endmodule
