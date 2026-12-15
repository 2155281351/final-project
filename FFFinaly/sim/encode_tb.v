`timescale 1ns/1ns
module encode_tb;
    reg [3:0] f;
    wire [2:0] c;
    integer i;

    encode dut (.f0(f[0]), .f1(f[1]), .f2(f[2]), .f3(f[3]), .cout(c));

    initial begin
        $dumpfile("encode_tb.vcd");
        $dumpvars(0, f, c);
        for (i = 0; i < 16; i = i + 1) begin
            f = i[3:0];
            #10;
        end
        $finish;
    end
endmodule
