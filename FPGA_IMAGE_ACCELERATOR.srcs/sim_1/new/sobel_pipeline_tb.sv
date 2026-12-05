`timescale 1ns / 1ps

module sobel_pipeline_tb;

    logic clk;
    logic rst_n;

    logic window_valid;

    logic [7:0] p00, p01, p02;
    logic [7:0] p10, p11, p12;
    logic [7:0] p20, p21, p22;

    logic [10:0] threshold;

    logic edge_valid;
    logic [7:0] edge_pixel;

    integer cycle_count = 0;
    integer output_count = 0;
    integer error_count = 0;

    integer gx_ref, gy_ref;
    integer magnitude_ref;

    logic [7:0] expected_pixel [0:31];
    logic expected_valid [0:31];

    // DUT
    sobel_pipeline dut (
        .clk(clk),
        .rst_n(rst_n),

        .window_valid(window_valid),

        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),

        .threshold(threshold),

        .edge_valid(edge_valid),
        .edge_pixel(edge_pixel)
    );


    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end


    // Input task
    task automatic send_window(
        input logic [7:0] a00, a01, a02,
        input logic [7:0] a10, a11, a12,
        input logic [7:0] a20, a21, a22
    );

        begin
            @(negedge clk);

            window_valid = 1;

            p00 = a00; p01 = a01; p02 = a02;
            p10 = a10; p11 = a11; p12 = a12;
            p20 = a20; p21 = a21; p22 = a22;
        end

    endtask


    // Reference model and output checking
    always @(posedge clk) begin

        expected_valid[cycle_count] = window_valid;

        if (window_valid) begin

            gx_ref = (p02 + 2*p12 + p22)
                   - (p00 + 2*p10 + p20);

            gy_ref = (p20 + 2*p21 + p22)
                   - (p00 + 2*p01 + p02);

            magnitude_ref = (gx_ref < 0 ? -gx_ref : gx_ref)
                          + (gy_ref < 0 ? -gy_ref : gy_ref);

            if (magnitude_ref >= threshold)
                expected_pixel[cycle_count] = 255;
            else
                expected_pixel[cycle_count] = 0;

        end

        #1;

        // Three-stage pipeline:
        // Input accepted at cycle N.
        // Output registered at cycle N+2.

        if (cycle_count >= 2) begin

            if (edge_valid !== expected_valid[cycle_count-2]) begin

                $display("ERROR: Valid mismatch at cycle %0d",
                         cycle_count);

                error_count = error_count + 1;

            end

            else if (edge_valid) begin

                output_count = output_count + 1;

                $display(
                    "Output %0d: Actual = %0d, Expected = %0d",
                    output_count,
                    edge_pixel,
                    expected_pixel[cycle_count-2]
                );

                if (edge_pixel !== expected_pixel[cycle_count-2]) begin

                    $display("ERROR: Pixel mismatch!");

                    error_count = error_count + 1;

                end

            end

        end

        cycle_count = cycle_count + 1;

    end


    // Test sequence
    initial begin

        rst_n = 0;
        window_valid = 0;

        threshold = 100;

        p00 = 0; p01 = 0; p02 = 0;
        p10 = 0; p11 = 0; p12 = 0;
        p20 = 0; p21 = 0; p22 = 0;

        repeat(2) @(posedge clk);

        @(negedge clk);
        rst_n = 1;


        // TEST 1: Vertical edge

        send_window(
            10,10,200,
            10,10,200,
            10,10,200
        );


        // TEST 2: Horizontal edge

        send_window(
            10,10,10,
            10,10,10,
            200,200,200
        );


        // TEST 3: Uniform region

        send_window(
            50,50,50,
            50,50,50,
            50,50,50
        );


        // TEST 4: Weak edge below threshold

        send_window(
            100,100,120,
            100,100,120,
            100,100,120
        );


        // Stop sending windows and drain pipeline

        @(negedge clk);
        window_valid = 0;

        repeat(4) @(negedge clk);


        $display("--------------------------------");
        $display("Total outputs = %0d", output_count);
        $display("Total errors  = %0d", error_count);
        $display("--------------------------------");

        if ((output_count == 4) && (error_count == 0))
            $display("PIPELINED SOBEL TEST PASSED");
        else
            $display("PIPELINED SOBEL TEST FAILED");

        $finish;

    end

endmodule