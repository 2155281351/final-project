`timescale 1ns/1ns
module re_button (
    input clk,
    input rst_n,
    input key_in,
    output wire flag
);

parameter C1 = 20'd250_000;
localparam IDLE = 1'b1;

initial begin
    type0 = IDLE;
    type1 = IDLE;
    cnt_press = 0;
    cnt_release = 0;
    up_flag = 1;
    up_prev = 1;
end

reg type0, type1;
always @(posedge clk or negedge rst_n) begin
    if (rst_n==0) begin
        type0 <= IDLE;
        type1 <= IDLE;
    end
    else begin
        type0 <= key_in;
        type1 <= type0;
    end
end

reg [19:0] cnt_press;
reg [19:0] cnt_release;

always @(posedge clk or negedge rst_n) begin
    if (rst_n==0)
        cnt_press <= 0;
    else if (type1 == IDLE)
        cnt_press <= 0;
    else if (cnt_press == C1 - 1)
        cnt_press <= cnt_press;
    else
        cnt_press <= cnt_press + 1;
    end

always @(posedge clk or negedge rst_n) begin
    if (rst_n==0) cnt_release <= 0;
    else if (type1 != IDLE)
        cnt_release <= 0;
    else if (cnt_release == C1 - 1)
        cnt_release <= cnt_release;
    else
        cnt_release <= cnt_release + 1;
end

reg up_flag;
always @(posedge clk or negedge rst_n) begin
    if (rst_n==0)
        up_flag <= 1;
    else if (cnt_press >= C1 - 1)
        up_flag <= 0;
    else if (cnt_release >= C1 - 1)
        up_flag <= 1;
end

reg up_prev;
always @(posedge clk or negedge rst_n) begin
    if (rst_n==0)
        up_prev <= 1;
    else
        up_prev <= up_flag;
end
assign flag = (up_prev == 1) && (up_flag == 0);


endmodule
