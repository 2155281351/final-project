`timescale 1ns/1ns
module vga_pic_tb;
    reg clk, rst, catch;
    reg [9:0] x, y;
    reg [8:0] p, n;
    reg [2:0] m, t;
    wire [4:0] rx;
    wire [3:0] ry;
    wire [15:0] rgb;

    vga_pic dut (
        .vga_clk(clk), .sys_rst_n(rst), .pix_x(x), .pix_y(y),
        .now_x(p[8:4]), .now_y(p[3:0]), .npc_x(n[8:4]), .npc_y(n[3:0]),
        .catch(catch), .map_id(m), .r_type(t), .r_x(rx), .r_y(ry), .pix_data(rgb)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("vga_pic_tb.vcd");
        $dumpvars(0, clk, rst, x, y, p, n, m, t, catch, rx, ry, rgb);
        clk = 0; rst = 0;
        x = 79; y = 109;
        p = 0; n = 0; m = 1; t = 0; catch = 0;
        #8 rst = 1;
        #2;

        
        t = 0; #10;
        t = 1; #10;
        t = 3; #10;
        t = 4; #10;
        t = 5; #10;
        t = 6; #10;
        t = 7; #10;

        
        t = 6; p = {5'd2, 4'd3}; #10;
        n = p; p = 0; #10;

        catch = 1; #10;
        p = n; #10;
        p = 0; n = 0; #10;

        m = 0; t = 1; catch = 0;
        x = 224; y = 45; #10;
        x = 239; #10;
        p = {5'd7, 4'd1}; #10;
        n = p; p = 0; #10;
        m = 1; n = 0; #10;
        m = 4; x = 111; y = 173; #10;
        catch = 1; #10;

    
        m = 1; catch = 0;
        x = 79; y = 109; #10;
        x = 1023; #10;
        x = 79; y = 1023; #10;
        
        y = 109; #12 rst = 0;
        #6 rst = 1;
        #12 $finish;
    end
endmodule
