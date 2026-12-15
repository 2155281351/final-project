`timescale 1ns/1ns
module fsm (
    input wire clk,
    input wire sys_rst_n,
    input wire [4:0] now_x,
    input wire [3:0] now_y,
    input wire catch,
    output wire [3:0] map_state
);
    localparam START0 = 4'd0;
    localparam MAP1 = 4'd1;
    localparam MAP2 = 4'd2;
    localparam MAP3 = 4'd3;
    localparam END0 = 4'd4;

    reg [3:0] st_next;
    reg [3:0] st_cur;

    always @(posedge clk or negedge sys_rst_n) begin
        if (!sys_rst_n) begin
            st_cur <= START0;
        end
        else begin
            st_cur <=st_next;
        end
    end

    always @(*) begin
        st_next = st_cur;
        case (st_cur)
            START0: begin
                if (now_x == 17 && now_y == 11)
                    st_next = MAP1;
                else
                    st_next = START0;
            end
            MAP1: begin
                if (now_x == 5'd17 && now_y == 4'd0)
                    st_next = MAP2;
                else
                    st_next = MAP1;
            end
            MAP2: begin
                if (now_x == 5'd17 && now_y == 4'd1)
                    st_next = MAP3;
                else
                    st_next = MAP2;
            end
            MAP3: begin
                if (now_x == 5'd17 && now_y == 4'd7)
                    st_next = END0;
                else
                    st_next = MAP3;
            end
            END0: begin
                if (now_x == 5'd13 && now_y == 4'd7 && catch)
                    st_next = START0;
                else
                    st_next = END0;
            end
        endcase
    end

    reg [3:0] state_r;

    always @(posedge clk or negedge sys_rst_n) begin
        if (!sys_rst_n) begin
            state_r <= 4'd0;
        end else begin
            case (st_cur)
            START0: begin
                state_r <= START0;
            end
            MAP1: begin
                state_r <= MAP1;
            end
            MAP2: begin
                state_r <= MAP2;
            end
            MAP3: begin
                state_r <= MAP3;
            end
            END0: begin
                state_r <= END0;
            end
            endcase
        end
    end
    assign map_state = state_r;

endmodule
