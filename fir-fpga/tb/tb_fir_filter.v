`timescale 1ns / 1ps

module tb_fir_filter;

    reg clk;
    reg rst;
    reg signed [15:0] x_in;
    wire signed [15:0] y_out;
    wire valid;

    // اتصال فیلتر FIR
    fir_filter #(
        .DATA_WIDTH(16),
        .COEFF_WIDTH(16),
        .TAPS(8)
    ) dut (
        .clk(clk),
        .rst(rst),
        .x_in(x_in),
        .y_out(y_out),
        .valid(valid)
    );

    integer i;
    reg signed [15:0] sine_lut [0:19];

    // کلاک 100 مگاهرتز (دوره 10ns)
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        // مقداردهی جدول سینوسی (20 نمونه در هر پریود)
        sine_lut[0]  =  0;     sine_lut[1]  =  5063;
        sine_lut[2]  =  9630;  sine_lut[3]  =  13254;
        sine_lut[4]  =  15581; sine_lut[5]  =  16383;
        sine_lut[6]  =  15581; sine_lut[7]  =  13254;
        sine_lut[8]  =  9630;  sine_lut[9]  =  5063;
        sine_lut[10] =  0;     sine_lut[11] = -5063;
        sine_lut[12] = -9630;  sine_lut[13] = -13254;
        sine_lut[14] = -15581; sine_lut[15] = -16383;
        sine_lut[16] = -15581; sine_lut[17] = -13254;
        sine_lut[18] = -9630;  sine_lut[19] = -5063;

        // ساخت فایل موج برای EPWave
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_fir_filter);

        $display("=== FIR FILTER SIMULATION START ===");

        rst  = 1;
        x_in = 0;
        repeat (5) @(posedge clk);
        rst = 0;

        // --- تست 1: پاسخ ضربه (Impulse Response) ---
        $display("--- IMPULSE RESPONSE (x_in = 32767 for 1 sample) ---");
        @(negedge clk); x_in = 16'sd32767;
        @(negedge clk); x_in = 0;

        for (i = 0; i < 20; i = i + 1) begin
            @(posedge clk);
            #1;
            $display("cycle %2d: y_out = %6d | valid = %b", i, y_out, valid);
        end

        // --- تست 2: پاسخ موج سینوسی ---
        $display("--- SINE WAVE RESPONSE (200 samples) ---");
        for (i = 0; i < 200; i = i + 1) begin
            @(negedge clk);
            x_in = sine_lut[i % 20];
            @(posedge clk);
            #1;
            if (i < 15 || (i % 20 == 0))
                $display("sine %3d: x_in = %6d | y_out = %6d", i, x_in, y_out);
        end

        $display("=== SIMULATION FINISHED SUCCESSFULLY ===");
        $finish;
    end

endmodule