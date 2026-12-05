`timescale 1ns / 1ps

module sobel_top_pipelined_tb;

    // Image dimensions
    parameter IMAGE_WIDTH  = 64;
    parameter IMAGE_HEIGHT = 64;
    parameter TOTAL_PIXELS = IMAGE_WIDTH * IMAGE_HEIGHT;

    // Clock and reset
    logic clk;
    logic rst_n;

    // Input signals
    logic pixel_valid;
    logic [7:0] pixel_in;

    logic [10:0] threshold;

    // Output signals
    logic edge_valid;
    logic [7:0] edge_pixel;

    // Image memory
    logic [7:0] image_memory [0:TOTAL_PIXELS-1];

    // Counters
    integer output_count;
    integer i;

    // File handle
    integer output_file;


    // DUT
    sobel_top_pipelined #(
        .IMAGE_WIDTH(IMAGE_WIDTH),
        .IMAGE_HEIGHT(IMAGE_HEIGHT)
    ) dut (

        .clk(clk),
        .rst_n(rst_n),

        .pixel_valid(pixel_valid),
        .pixel_in(pixel_in),

        .threshold(threshold),

        .edge_valid(edge_valid),
        .edge_pixel(edge_pixel)

    );


    // Clock generation
    initial begin

        clk = 0;

        forever #5 clk = ~clk;

    end


    // Send one pixel
    task automatic send_pixel(input logic [7:0] value);

        begin

            @(negedge clk);

            pixel_valid = 1'b1;
            pixel_in = value;

        end

    endtask


    // Capture valid outputs
    always @(posedge clk) begin

        #1;

        if (rst_n && edge_valid) begin

            output_count = output_count + 1;

            $fdisplay(output_file, "%02h", edge_pixel);

        end

    end


    // Main test sequence
    initial begin

        // Initialize signals
        rst_n = 0;

        pixel_valid = 0;
        pixel_in = 0;

        threshold = 11'd100;

        output_count = 0;


        // Read image pixels
        $readmemh(
            "C:/vlsi_lab/FPGA_IMAGE_ACCELERATOR/images/input_pixels.mem",
            image_memory
        );


        // Open output file
        output_file = $fopen(
            "C:/vlsi_lab/FPGA_IMAGE_ACCELERATOR/images/rtl_output.mem",
            "w"
        );

        if (output_file == 0) begin

            $display("ERROR: Cannot open RTL output file");

            $finish;

        end


        // Reset
        repeat(2) @(posedge clk);

        @(negedge clk);

        rst_n = 1;


        // Send all 4096 image pixels
        for (i = 0; i < TOTAL_PIXELS; i = i + 1) begin

            send_pixel(image_memory[i]);

        end


        // Stop input
        @(negedge clk);

        pixel_valid = 0;
        pixel_in = 0;


        // Allow pipeline to finish
        repeat(10) @(negedge clk);


        // Display results
        $display("-----------------------------------");

        $display("REAL IMAGE SOBEL SIMULATION");

        $display("Image dimensions: %0d x %0d",
                 IMAGE_WIDTH, IMAGE_HEIGHT);

        $display("Total input pixels: %0d", TOTAL_PIXELS);

        $display("Total valid outputs: %0d", output_count);

        $display("Expected valid outputs: %0d",
                 (IMAGE_WIDTH-2)*(IMAGE_HEIGHT-2));

        $display("-----------------------------------");


        if (output_count == (IMAGE_WIDTH-2)*(IMAGE_HEIGHT-2))

            $display("REAL IMAGE SIMULATION PASSED");

        else

            $display("REAL IMAGE SIMULATION FAILED");


        $fclose(output_file);

        $finish;

    end

endmodule