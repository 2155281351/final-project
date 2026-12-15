`timescale 1ns/1ns

module re_button_tb;
    localparam T = 40, N = 250000;
    reg clk, rst_n, key;
    wire flag;

    re_button dut (clk, rst_n, key, flag);
    always #(T/2) clk = ~clk;

    initial begin
        clk = 0;
        rst_n = 1;
        key = 1;
        $dumpfile("re_button_tb.vcd");
        $dumpvars(0, rst_n, key, flag);

        #10 rst_n = 0;
        #110 rst_n = 1;

        
        #(2*T) key = 0;
        #(3*T) key = 1;
        #(3*T) key = 0;
        #(2*T) key = 1;
        #(4*T) key = 0;

        #((N-2)*T) key = 1;
        #(4*T) key = 0;

        
        #((N+10000)*T) key = 1;

        #(3*T) key = 0;
        #(10*T) key = 1;
        
        #((N+10000)*T) key = 0;
        #((N+10000)*T) $finish;
    end
endmodule
