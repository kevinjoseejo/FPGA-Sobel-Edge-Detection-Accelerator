`timescale 1ns / 1ps

module sobel_top_pipelined #(
    parameter IMAGE_WIDTH  = 640,
    parameter IMAGE_HEIGHT = 480
)(
    input logic clk,
    input logic rst_n,

    input logic pixel_valid,
    input logic [7:0] pixel_in,

    input logic [10:0] threshold,

    output logic edge_valid,
    output logic [7:0] edge_pixel
);

    // Window generator signals

    logic window_valid;

    logic [7:0] p00, p01, p02;
    logic [7:0] p10, p11, p12;
    logic [7:0] p20, p21, p22;


    // ==========================================
    // MODULE 1: WINDOW GENERATOR
    // ==========================================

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


    // ==========================================
    // MODULE 2: PIPELINED SOBEL CORE
    // ==========================================

    sobel_pipeline sobel_pipe_inst (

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

endmodule