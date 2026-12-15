`timescale 1ns/1ns

module vga_ctrl_tb;
    reg clk, rst_n;
    wire [15:0] d = 16'h5aa5;
    wire [15:0] rgb;
    wire [9:0] x, y;
    wire hs, vs;

    vga_ctrl dut (clk, rst_n, d, x, y, hs, vs, rgb);
    always #20 clk = ~clk;

    initial begin
        clk = 0;
        rst_n = 1;
        $dumpfile("vga_ctrl_tb.vcd");
        $dumpvars(0, rst_n, d, hs, vs, x, y, rgb);

        #10 rst_n = 0;
        #70 rst_n = 1;

        repeat (800*(525+3)+1) @(negedge clk);
        $finish;
    end
endmodule
