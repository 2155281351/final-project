`timescale 1ns/1ns

module pll_tb;
    reg clk, rst_n;
    wire vga;

    pll dut (clk, rst_n, vga);
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst_n = 1;
        $dumpfile("pll_tb.vcd");
        $dumpvars(0, clk, rst_n, vga);

        #2 rst_n = 0;
        #8 rst_n = 1;
        
        #47 rst_n = 0;
        #23 rst_n = 1;
        #40 $finish;
    end
endmodule
