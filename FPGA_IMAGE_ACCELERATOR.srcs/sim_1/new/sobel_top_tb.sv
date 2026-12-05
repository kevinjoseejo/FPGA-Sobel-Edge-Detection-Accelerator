
`timescale 1ns / 1ps

module sobel_top_tb;

    // Clock and reset
    logic clk;
    logic rst_n;

    // Input pixel stream
    logic pixel_valid;
    logic [7:0] pixel_in;

    // Threshold
    logic [10:0] threshold;

    // Output signals
    logic edge_valid;
    logic [7:0] edge_pixel;

    // Test counters
    integer window_count;
    integer error_count;

    integer row;
    integer col;


    // Instantiate complete Sobel accelerator
    sobel_top #(
        .IMAGE_WIDTH(5),
        .IMAGE_HEIGHT(5)
    ) dut (

        .clk(clk),
        .rst_n(rst_n),

        .pixel_valid(pixel_valid),
        .pixel_in(pixel_in),

        .threshold(threshold),

        .edge_valid(edge_valid),
        .edge_pixel(edge_pixel)
    );


    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end


    // Task to send one pixel
    task automatic send_pixel(input logic [7:0] value);

        logic [7:0] expected_edge;

        begin

            @(negedge clk);

            pixel_valid = 1;
            pixel_in = value;

            @(posedge clk);
            #1;

            // Check output whenever valid
            if (edge_valid) begin

                // Third window in each row has no edge
                if ((window_count % 3) == 2)
                    expected_edge = 8'd0;
                else
                    expected_edge = 8'd255;

                window_count = window_count + 1;

                $display(
                    "Window %0d : Actual = %0d, Expected = %0d",
                    window_count,
                    edge_pixel,
                    expected_edge
                );

                if (edge_pixel !== expected_edge) begin

                    $display("ERROR: Output mismatch!");
                    error_count = error_count + 1;

                end

            end

        end

    endtask


    // Main test
    initial begin

        // Initialize signals
        rst_n = 0;
        pixel_valid = 0;
        pixel_in = 0;

        threshold = 11'd100;

        window_count = 0;
        error_count = 0;


        // Apply reset
        repeat(2) @(posedge clk);

        @(negedge clk);
        rst_n = 1;


        // Send 5x5 image
        // Each row: 10, 10, 200, 200, 200

        for (row = 0; row < 5; row = row + 1) begin

            for (col = 0; col < 5; col = col + 1) begin

                if (col < 2)
                    send_pixel(8'd10);
                else
                    send_pixel(8'd200);

            end

        end


        // Stop input stream
        @(negedge clk);

        pixel_valid = 0;
        pixel_in = 0;

        #10;


        // Display final results
        $display("--------------------------------");
        $display("Total valid outputs = %0d", window_count);
        $display("Total errors = %0d", error_count);

        if ((window_count == 9) && (error_count == 0))
            $display("INTEGRATED SOBEL TEST PASSED");
        else
            $display("INTEGRATED SOBEL TEST FAILED");

        $display("--------------------------------");

        $finish;

    end

endmodule
