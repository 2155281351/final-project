`timescale 1ns/1ns
module character_tb;
    reg clk, rst_n, w;
    reg [2:0] d;
    reg [4:0] sx;
    reg [3:0] sy;
    wire [4:0] x, nx;
    wire [3:0] y, ny;

    character dut (.x(d), .rst_n(rst_n), .wall(w), .clk(clk),
                   .spawn_x(sx), .spawn_y(sy), .next_x(nx), .next_y(ny),
                   .now_x(x), .now_y(y));
    always #5 clk = ~clk;

    initial begin
        $dumpfile("character_tb.vcd");
        $dumpvars(0, clk, rst_n, w, d, sx, sy, x, y, nx, ny);
        clk = 0;
        rst_n = 1;
        w = 0;
        d = 0;
        sx = 3;
        sy = 2;
        #2 rst_n = 0;

        #8 rst_n = 1;
        d = 2;
        #10 d = 4;
        #10 d = 1;
        #10 d = 3;
        #10 d = 0;

        #10 w = 1;
        d = 2;
        #10 $finish;
    end
endmodule
