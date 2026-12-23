`timescale 1ns / 1ps

module fir_filter #(
    parameter DATA_WIDTH  = 16,
    parameter COEFF_WIDTH = 16,
    parameter TAPS        = 8
)(
    input  wire clk,
    input  wire rst,
    input  wire signed [DATA_WIDTH-1:0]  x_in,
    output reg  signed [DATA_WIDTH-1:0]  y_out,
    output reg                            valid
);

    // ضرایب فیلتر در فرمت Q1.15: [1, 2, 3, 4, 4, 3, 2, 1] / 20
    // مجموع ضرایب = 32768 (بهره DC برابر 1)
    localparam signed [15:0] C0 = 16'sd1638;
    localparam signed [15:0] C1 = 16'sd3277;
    localparam signed [15:0] C2 = 16'sd4915;
    localparam signed [15:0] C3 = 16'sd6554;
    localparam signed [15:0] C4 = 16'sd6554;
    localparam signed [15:0] C5 = 16'sd4915;
    localparam signed [15:0] C6 = 16'sd3277;
    localparam signed [15:0] C7 = 16'sd1638;

    // خط تاخیر (Tapped Delay Line)
    reg signed [DATA_WIDTH-1:0] d0, d1, d2, d3, d4, d5, d6, d7;

    // حاصل‌ضرب‌ها و جمع‌کننده
    reg signed [31:0] p0, p1, p2, p3, p4, p5, p6, p7;
    reg signed [39:0] acc;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            d0 <= 0; d1 <= 0; d2 <= 0; d3 <= 0;
            d4 <= 0; d5 <= 0; d6 <= 0; d7 <= 0;
            p0 <= 0; p1 <= 0; p2 <= 0; p3 <= 0;
            p4 <= 0; p5 <= 0; p6 <= 0; p7 <= 0;
            acc <= 0;
            y_out <= 0;
            valid <= 1'b0;
        end else begin
            // شیفت دادن نمونه‌ها
            d0 <= x_in;
            d1 <= d0; d2 <= d1; d3 <= d2;
            d4 <= d3; d5 <= d4; d6 <= d5; d7 <= d6;

            // ضرب تپ‌ها در ضرایب
            p0 <= d0 * C0;
            p1 <= d1 * C1;
            p2 <= d2 * C2;
            p3 <= d3 * C3;
            p4 <= d4 * C4;
            p5 <= d5 * C5;
            p6 <= d6 * C6;
            p7 <= d7 * C7;

            // جمع کل حاصل‌ضرب‌ها
            acc <= p0 + p1 + p2 + p3 + p4 + p5 + p6 + p7;

            // برگرداندن از Q1.15 به 16 بیت + اشباع (Saturation)
            if (acc > 40'sd1073741823)
                y_out <= 16'sd32767;
            else if (acc < -40'sd1073741824)
                y_out <= -16'sd32768;
            else
                y_out <= acc[30:15];

            valid <= 1'b1;
        end
    end

endmodule