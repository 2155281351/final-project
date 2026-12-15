`timescale 1ns/1ns
module fsm_tb;
    reg clk, rst_n, catch;
    reg [4:0] x;
    reg [3:0] y;
    wire [3:0] s, m;

    fsm dut (.clk(clk), .sys_rst_n(rst_n), .now_x(x), .now_y(y),
             .catch(catch), .map_state(m));
    assign s = dut.st_cur;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("fsm_tb.vcd");
        $dumpvars(0, clk, rst_n, x, y, catch, s, m);
        clk = 0;
        rst_n = 1;
        catch = 0;
        x = 0;
        y = 0;
        #2 rst_n = 0;
        #8 rst_n = 1;

        #10 x = 16;
        y = 11;
        
        #10 x = 17;
        #20 y = 1;
        #10 y = 0;
        #30 y = 1;
        #20 x = 16;
        y = 7;
        #10 x = 17;

        #20 x = 13;
        #20 x = 12;
        catch = 1;
        #10 x = 13;
        #20 $finish;
    end
endmodule
