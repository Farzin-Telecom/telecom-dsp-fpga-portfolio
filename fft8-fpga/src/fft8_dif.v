`timescale 1ns / 1ps

module fft8_dif (
    input  wire clk,
    input  wire rst,
    input  wire signed [15:0] xr0, xr1, xr2, xr3, xr4, xr5, xr6, xr7,
    input  wire signed [15:0] xi0, xi1, xi2, xi3, xi4, xi5, xi6, xi7,
    output reg  signed [15:0] Xr0, Xr1, Xr2, Xr3, Xr4, Xr5, Xr6, Xr7,
    output reg  signed [15:0] Xi0, Xi1, Xi2, Xi3, Xi4, Xi5, Xi6, Xi7,
    output reg  valid
);

    // Twiddle W8^1 = cos(-45) + j sin(-45) = 23170 - j*23170 (Q1.15)
    localparam signed [15:0] C45 = 16'sd23170;

    // Pipeline stages
    reg signed [31:0] s1r [0:7];
    reg signed [31:0] s1i [0:7];
    reg signed [31:0] s2r [0:7];
    reg signed [31:0] s2i [0:7];
    reg signed [31:0] s3r [0:7];
    reg signed [31:0] s3i [0:7];

    // Temp variables for butterflies
    reg signed [31:0] dr, di;
    reg signed [63:0] tmp_r, tmp_i;
    integer n;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (n = 0; n < 8; n = n + 1) begin
                s1r[n] <= 0; s1i[n] <= 0;
                s2r[n] <= 0; s2i[n] <= 0;
                s3r[n] <= 0; s3i[n] <= 0;
            end
            Xr0 <= 0; Xi0 <= 0; Xr1 <= 0; Xi1 <= 0;
            Xr2 <= 0; Xi2 <= 0; Xr3 <= 0; Xi3 <= 0;
            Xr4 <= 0; Xi4 <= 0; Xr5 <= 0; Xi5 <= 0;
            Xr6 <= 0; Xi6 <= 0; Xr7 <= 0; Xi7 <= 0;
            valid <= 1'b0;
        end else begin
            // ================= STAGE 1 (span 4) =================
            // n=0, W=1
            s1r[0] <= $signed(xr0) + $signed(xr4);
            s1i[0] <= $signed(xi0) + $signed(xi4);
            s1r[4] <= $signed(xr0) - $signed(xr4);
            s1i[4] <= $signed(xi0) - $signed(xi4);

            // n=1, W = C - jC
            dr = $signed(xr1) - $signed(xr5);
            di = $signed(xi1) - $signed(xi5);
            tmp_r = ($signed(dr) + $signed(di)) * $signed(C45);
            tmp_i = ($signed(di) - $signed(dr)) * $signed(C45);
            s1r[1] <= $signed(xr1) + $signed(xr5);
            s1i[1] <= $signed(xi1) + $signed(xi5);
            s1r[5] <= tmp_r >>> 15;
            s1i[5] <= tmp_i >>> 15;

            // n=2, W = -j
            dr = $signed(xr2) - $signed(xr6);
            di = $signed(xi2) - $signed(xi6);
            s1r[2] <= $signed(xr2) + $signed(xr6);
            s1i[2] <= $signed(xi2) + $signed(xi6);
            s1r[6] <= di;
            s1i[6] <= -dr;

            // n=3, W = -C - jC
            dr = $signed(xr3) - $signed(xr7);
            di = $signed(xi3) - $signed(xi7);
            tmp_r = ($signed(di) - $signed(dr)) * $signed(C45);
            tmp_i = -($signed(dr) + $signed(di)) * $signed(C45);
            s1r[3] <= $signed(xr3) + $signed(xr7);
            s1i[3] <= $signed(xi3) + $signed(xi7);
            s1r[7] <= tmp_r >>> 15;
            s1i[7] <= tmp_i >>> 15;

            // ================= STAGE 2 (span 2) =================
            // First half (0..3)
            s2r[0] <= s1r[0] + s1r[2];
            s2i[0] <= s1i[0] + s1i[2];
            s2r[2] <= s1r[0] - s1r[2];
            s2i[2] <= s1i[0] - s1i[2];

            dr = s1r[1] - s1r[3];
            di = s1i[1] - s1i[3];
            s2r[1] <= s1r[1] + s1r[3];
            s2i[1] <= s1i[1] + s1i[3];
            s2r[3] <= di;
            s2i[3] <= -dr;

            // Second half (4..7)
            s2r[4] <= s1r[4] + s1r[6];
            s2i[4] <= s1i[4] + s1i[6];
            s2r[6] <= s1r[4] - s1r[6];
            s2i[6] <= s1i[4] - s1i[6];

            dr = s1r[5] - s1r[7];
            di = s1i[5] - s1i[7];
            s2r[5] <= s1r[5] + s1r[7];
            s2i[5] <= s1i[5] + s1i[7];
            s2r[7] <= di;
            s2i[7] <= -dr;

            // ================= STAGE 3 (span 1) =================
            s3r[0] <= s2r[0] + s2r[1]; s3i[0] <= s2i[0] + s2i[1];
            s3r[1] <= s2r[0] - s2r[1]; s3i[1] <= s2i[0] - s2i[1];

            s3r[2] <= s2r[2] + s2r[3]; s3i[2] <= s2i[2] + s2i[3];
            s3r[3] <= s2r[2] - s2r[3]; s3i[3] <= s2i[2] - s2i[3];

            s3r[4] <= s2r[4] + s2r[5]; s3i[4] <= s2i[4] + s2i[5];
            s3r[5] <= s2r[4] - s2r[5]; s3i[5] <= s2i[4] - s2i[5];

            s3r[6] <= s2r[6] + s2r[7]; s3i[6] <= s2i[6] + s2i[7];
            s3r[7] <= s2r[6] - s2r[7]; s3i[7] <= s2i[6] - s2i[7];

            // ================= OUTPUT (natural order, scale 1/8) =================
            Xr0 <= s3r[0] >>> 3; Xi0 <= s3i[0] >>> 3;
            Xr1 <= s3r[4] >>> 3; Xi1 <= s3i[4] >>> 3;
            Xr2 <= s3r[2] >>> 3; Xi2 <= s3i[2] >>> 3;
            Xr3 <= s3r[6] >>> 3; Xi3 <= s3i[6] >>> 3;
            Xr4 <= s3r[1] >>> 3; Xi4 <= s3i[1] >>> 3;
            Xr5 <= s3r[5] >>> 3; Xi5 <= s3i[5] >>> 3;
            Xr6 <= s3r[3] >>> 3; Xi6 <= s3i[3] >>> 3;
            Xr7 <= s3r[7] >>> 3; Xi7 <= s3i[7] >>> 3;

            valid <= 1'b1;
        end
    end
endmodule