`timescale 1ns/1ns

module vga_pic (
    input vga_clk,
    input sys_rst_n,
    input [9:0] pix_x,
    input [9:0] pix_y,
    input [4:0] now_x,
    input [3:0] now_y,
    input [4:0] npc_x,
    input [3:0] npc_y,
    input catch,
    input [2:0] map_id,
    input [2:0] r_type,
    output [4:0] r_x,
    output [3:0] r_y,
    output reg [15:0] pix_data
);

assign r_x = pix_x[9:5];
assign r_y = pix_y[8:5];

wire [15:0] wall_color;
map1_wall_rom wall_rom_inst (
    .row (pix_y[4:0]),
    .col (pix_x[4:0]),
    .color (wall_color)
);

wire [15:0] char_color;
char_rom char_rom_inst (
    .row (pix_y[4:0]),
    .col (pix_x[4:0]),
    .color (char_color)
);

wire [15:0] goal_color;
goal_rom goal_rom_inst (
    .row (pix_y[4:0]),
    .col (pix_x[4:0]),
    .color (goal_color)
);

wire [15:0] door_color;
door_rom door_rom_inst (
    .row (pix_y[4:0]),
    .col (pix_x[4:0]),
    .color (door_color)
);

wire [15:0] corpse_color;
corpse_rom corpse_rom_inst (
    .row (pix_y[4:0]),
    .col (pix_x[4:0]),
    .color (corpse_color)
);

wire [4:0] cell_x = pix_x[9:5];
wire [3:0] cell_y = pix_y[8:5];
reg        tvalid;
reg  [6:0] tcode;
always @(*) begin
    tvalid = 1'b0;
    tcode  = 7'd32;
    if (map_id == 3'd0) begin
        if (cell_y == 4'd1 && cell_x >= 5'd7 && cell_x <= 5'd11) begin
            tvalid = 1'b1;
            case (cell_x - 5'd7)
                0: tcode = 7'd83;
                1: tcode = 7'd84;
                2: tcode = 7'd65;
                3: tcode = 7'd82;
                4: tcode = 7'd84;
            endcase
        end
        else if (cell_y == 4'd2 && cell_x >= 5'd6 && cell_x <= 5'd13) begin
            tvalid = 1'b1;
            case (cell_x - 5'd6)
                0: tcode = 7'd67;
                1: tcode = 7'd65;
                2: tcode = 7'd84;
                3: tcode = 7'd67;
                4: tcode = 7'd72;
                5: tcode = 7'd32;
                6: tcode = 7'd73;
                7: tcode = 7'd84;
            endcase
        end
        else if (cell_y == 4'd12 && cell_x >= 5'd1 && cell_x <= 5'd4) begin
            tvalid = 1'b1;
            case (cell_x - 5'd1)
                0: tcode = 7'd60;
                1: tcode = 7'd62;
                2: tcode = 7'd61;
                3: tcode = 7'd63;
            endcase
        end
        else if (cell_y == 4'd13 && cell_x >= 5'd1 && cell_x <= 5'd4) begin
            tvalid = 1'b1;
            tcode = 7'd66;
        end
        else if (cell_y == 4'd14 && cell_x >= 5'd1 && cell_x <= 5'd4) begin
            tvalid = 1'b1;
            case (cell_x - 5'd1)
                0: tcode = 7'd50;
                1: tcode = 7'd51;
                2: tcode = 7'd52;
                3: tcode = 7'd53;
            endcase
        end
    end
    else if (map_id == 3'd4 && catch) begin
        if (cell_y == 4'd5 && cell_x >= 5'd3 && cell_x <= 5'd16) begin
            tvalid = 1'b1;
            case (cell_x - 5'd3)
                0:  tcode = 7'd70;
                1:  tcode = 7'd73;
                2:  tcode = 7'd78;
                3:  tcode = 7'd68;
                4:  tcode = 7'd32;
                5:  tcode = 7'd84;
                6:  tcode = 7'd72;
                7:  tcode = 7'd69;
                8:  tcode = 7'd32;
                9:  tcode = 7'd78;
                10: tcode = 7'd69;
                11: tcode = 7'd88;
                12: tcode = 7'd84;
                13: tcode = 7'd33;
            endcase
        end
        else if (cell_y == 4'd6 && cell_x == 5'd13) begin
            tvalid = 1'b1;
            tcode = 7'd63;
        end
    end
end

wire [2:0] frow = pix_y[4:2];
wire [2:0] fcol = pix_x[4:2];
wire [7:0] fbits;
font_rom font_rom_inst (
    .code (tcode),
    .row (frow),
    .bits (fbits)
);
wire text_px = tvalid & fbits[3'd7 - fcol];

always @(posedge vga_clk or negedge sys_rst_n) begin
    if (!sys_rst_n)
        pix_data <= 0;
    else if (pix_x == 10'h3ff || pix_y == 10'h3ff)
        pix_data <= 0;
    else if (pix_x[9:5] == now_x && pix_y[8:5] == now_y)
        pix_data <= char_color;
    else if (pix_x[9:5] == npc_x && pix_y[8:5] == npc_y)
        pix_data <= catch ? corpse_color : goal_color;
    else begin
        case (r_type)
            1: pix_data <= wall_color;
            4: pix_data <= 16'h83e8;
            5: pix_data <= corpse_color;
            6: pix_data <= door_color;
            7: pix_data <= door_color;
            default: pix_data <= 16'h83e8;
        endcase
        if (text_px)
            pix_data <= 16'hf800;
    end
end

endmodule
