`timescale 1ns / 1ps

module tb_fft8_dif;

    reg clk, rst;
    reg signed [15:0] xr0,xr1,xr2,xr3,xr4,xr5,xr6,xr7;
    reg signed [15:0] xi0,xi1,xi2,xi3,xi4,xi5,xi6,xi7;
    wire signed [15:0] Xr0,Xr1,Xr2,Xr3,Xr4,Xr5,Xr6,Xr7;
    wire signed [15:0] Xi0,Xi1,Xi2,Xi3,Xi4,Xi5,Xi6,Xi7;
    wire valid;

    fft8_dif dut (
        .clk(clk), .rst(rst),
        .xr0(xr0), .xr1(xr1), .xr2(xr2), .xr3(xr3),
        .xr4(xr4), .xr5(xr5), .xr6(xr6), .xr7(xr7),
        .xi0(xi0), .xi1(xi1), .xi2(xi2), .xi3(xi3),
        .xi4(xi4), .xi5(xi5), .xi6(xi6), .xi7(xi7),
        .Xr0(Xr0), .Xr1(Xr1), .Xr2(Xr2), .Xr3(Xr3),
        .Xr4(Xr4), .Xr5(Xr5), .Xr6(Xr6), .Xr7(Xr7),
        .Xi0(Xi0), .Xi1(Xi1), .Xi2(Xi2), .Xi3(Xi3),
        .Xi4(Xi4), .Xi5(Xi5), .Xi6(Xi6), .Xi7(Xi7),
        .valid(valid)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_fft8_dif);

        rst = 1;
        {xr0,xr1,xr2,xr3,xr4,xr5,xr6,xr7} = 0;
        {xi0,xi1,xi2,xi3,xi4,xi5,xi6,xi7} = 0;
        repeat (3) @(posedge clk);
        rst = 0;

        // Complex tone at bin k=2: x[n] = 16384 * exp(+j*2*pi*2*n/8)
        @(negedge clk);
        xr0 =  16384; xi0 =      0;
        xr1 =      0; xi1 =  16384;
        xr2 = -16384; xi2 =      0;
        xr3 =      0; xi3 = -16384;
        xr4 =  16384; xi4 =      0;
        xr5 =      0; xi5 =  16384;
        xr6 = -16384; xi6 =      0;
        xr7 =      0; xi7 = -16384;

        repeat (4) @(posedge clk);
        #1;
        $display("=== 8-POINT FFT (DIF) OUTPUT (normalized by 1/8) ===");
        $display("X[0] = %6d + j(%6d)", Xr0, Xi0);
        $display("X[1] = %6d + j(%6d)", Xr1, Xi1);
        $display("X[2] = %6d + j(%6d)", Xr2, Xi2);
        $display("X[3] = %6d + j(%6d)", Xr3, Xi3);
        $display("X[4] = %6d + j(%6d)", Xr4, Xi4);
        $display("X[5] = %6d + j(%6d)", Xr5, Xi5);
        $display("X[6] = %6d + j(%6d)", Xr6, Xi6);
        $display("X[7] = %6d + j(%6d)", Xr7, Xi7);
        $display("=== FFT SIMULATION FINISHED ===");
        $finish;
    end
endmodule