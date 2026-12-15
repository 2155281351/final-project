`timescale 1ns/1ns
module maze_top_tb;
    localparam L = 1, R = 2, U = 3, D = 4;
    localparam T = (1000 + 8) * 20;
    reg clk, rst_n;
    reg [3:0] k;
    reg [2:0] d;
    integer i, j;

    defparam dut.re0.C1 = 1000;
    defparam dut.re1.C1 = 1000;
    defparam dut.re2.C1 = 1000;
    defparam dut.re3.C1 = 1000;

    maze_top dut (.sys_clk(clk), .sys_rst_n(rst_n), .b0(k[0]),
                  .b1(k[1]), .b2(k[2]), .b3(k[3]),
                  .hsync(), .vsync(), .rgb());
    always #5 clk = ~clk;


    initial begin
        clk = 0;
        rst_n = 1;
        k = 15;
        i = 0;
        $dumpfile("maze_top_tb.vcd");
        $dumpvars(0, k, i, rst_n, dut.mrst_n, dut.state, dut.map_chg,
                  dut.now_x, dut.now_y, dut.npc_x, dut.npc_y, dut.npc_alive,
                  dut.chasing, dut.cornered, dut.mdist, dut.catch_press,
                  dut.catch, dut.any_press, dut.doorflag);

        #1 rst_n = 0;
        repeat (4) @(negedge clk);
        rst_n = 1;
        repeat (8) @(negedge dut.vga_clk);

        for (j = 1; j <= 177; j = j + 1) begin
            $display("step %0d / 177, sim time %0t", j, $time);

            case (j)
                // map 0
                1, 12: d = L;
                2, 17, 24: d = R;
                10, 15: d = U;
                20: d = D;

                // map 1
                29: d = D;
                44, 51: d = R;
                46, 54: d = U;

                // map 2
                59, 94: d = D;
                70, 87, 112: d = R;
                74, 83, 103, 110: d = U;
                81, 101, 108: d = L;

                // map 3
                116, 131: d = D;
                122, 144: d = U;
                127, 136, 148: d = R;

                // map 4
                154, 167, 170: d = R;
                165, 176: d = U;
                168: d = D;
                172: d = L;
                default: ;
            endcase

            @(negedge dut.vga_clk);
            i = j;
            k = 4'b1111 ^ (4'b1 << (d - 1));
            #T k = 4'b1111;
            #T;
        end
        $finish;
    end
endmodule
