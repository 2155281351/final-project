`timescale 1ns/1ns
module character(
    input [2:0] x,
    input rst_n,
    input wall,
    input clk,
    input [4:0] spawn_x,
    input [3:0] spawn_y,
    output [4:0] next_x,
    output [3:0] next_y,
    output reg [4:0] now_x,
    output reg [3:0] now_y
);

initial begin
    now_x = 5'd2;
    now_y = 4'd1;
end

assign next_x = (x==1) ? (now_x-1) : (x==2) ? (now_x+1) : now_x;

assign next_y = (x==3) ? (now_y-1) : (x==4) ? (now_y+1) : now_y;

always @(posedge clk or negedge rst_n) begin
    if(rst_n == 0) begin
        now_x<=spawn_x;
        now_y<=spawn_y;
    end
    else begin
        if (x != 0 && wall == 0) begin
            now_x<=next_x;
            now_y<=next_y;
        end
    end
end

endmodule
