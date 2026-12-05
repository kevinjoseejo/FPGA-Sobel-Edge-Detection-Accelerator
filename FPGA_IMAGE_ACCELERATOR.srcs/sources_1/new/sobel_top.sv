`timescale 1ns / 1ps

module sobel_top #(
    parameter IMAGE_WIDTH  = 640,
    parameter IMAGE_HEIGHT = 480
)(
    input logic clk,
    input logic rst_n,

    // Input pixel stream
    input logic pixel_valid,
    input logic [7:0] pixel_in,

    // Sobel threshold
    input logic [10:0] threshold,

    // Edge output
    output logic edge_valid,
    output logic [7:0] edge_pixel
);

    // 3x3 window signals
    logic window_valid;

    logic [7:0] p00, p01, p02;
    logic [7:0] p10, p11, p12;
    logic [7:0] p20, p21, p22;


    // Module 1: Window Generator
    window_generator #(
        .IMAGE_WIDTH(IMAGE_WIDTH),
        .IMAGE_HEIGHT(IMAGE_HEIGHT)
    ) window_inst (

        .clk(clk),
        .rst_n(rst_n),

        .pixel_valid(pixel_valid),
        .pixel_in(pixel_in),

        .window_valid(window_valid),

        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22)
    );


    // Module 2: Sobel Computation Core
    sobel_core sobel_inst (

        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),

        .threshold(threshold),

        .edge_pixel(edge_pixel)
    );


    // Output validity
    assign edge_valid = window_valid;

endmodule

