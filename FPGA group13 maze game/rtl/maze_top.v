`timescale 1ns/1ns
module maze_top (
    input sys_clk,
    input sys_rst_n,
    input b0,
    input b1,
    input b2,
    input b3,
    output hsync,
    output vsync,
    output [15:0] rgb
);

wire vga_clk;
pll pll_inst (
    .sys_clk (sys_clk),
    .sys_rst_n (sys_rst_n),
    .vga_clk (vga_clk)
);

reg [1:0] rstcnt;
initial rstcnt = 0;
always @(posedge vga_clk or negedge sys_rst_n) begin
    if (!sys_rst_n)
        rstcnt <= 0;
    else if (rstcnt != 2'b11)
        rstcnt <= rstcnt + 1;
end
wire mrst_n = sys_rst_n & (rstcnt == 2'b11);

wire f0, f1, f2, f3;
re_button re0 (.clk(vga_clk), .rst_n(sys_rst_n), .key_in(b0), .flag(f0));
re_button re1 (.clk(vga_clk), .rst_n(sys_rst_n), .key_in(b1), .flag(f1));
re_button re2 (.clk(vga_clk), .rst_n(sys_rst_n), .key_in(b2), .flag(f2));
re_button re3 (.clk(vga_clk), .rst_n(sys_rst_n), .key_in(b3), .flag(f3));

wire [2:0] cout;
encode encode_inst (
    .f0 (f0),
    .f1 (f1),
    .f2 (f2),
    .f3 (f3),
    .cout (cout)
);

wire [3:0] state;
reg catch;
wire [4:0] now_x;
wire [3:0] now_y;
wire [2:0] map_type;
fsm fsm_inst (
    .clk (vga_clk),
    .sys_rst_n (mrst_n),
    .now_x (now_x),
    .now_y (now_y),
    .catch (catch),
    .map_state (state)
);

wire [2:0] map_id;
assign map_id = state[2:0];

reg [2:0] last_map;
always @(posedge vga_clk or negedge mrst_n) begin
    if (!mrst_n)
        last_map <= 0;
    else
        last_map <= map_id;
end
wire map_chg = (map_id != last_map);

wire wall;
wire [4:0] next_x;
wire [3:0] next_y;
wire [4:0] spawn_x;
wire [3:0] spawn_y;
wire [4:0] tp_x;
wire [3:0] tp_y;

wire door_w = (cout != 0) && (wall == 0) && (map_type == 6);
reg doorflag;
reg [4:0] tpx;
reg [3:0] tpy;
always @(posedge vga_clk or negedge mrst_n) begin
    if (!mrst_n) begin
        doorflag <= 0;
        tpx <= 0;
        tpy <= 0;
    end else begin
        doorflag <= door_w;
        if (door_w) begin
            tpx <= tp_x;
            tpy <= tp_y;
        end
    end
end
wire [4:0] load_x = doorflag ? tpx : spawn_x;
wire [3:0] load_y = doorflag ? tpy : spawn_y;

wire any_press = f0 | f1 | f2 | f3;
wire [4:0] trig_x;
wire [3:0] trig_y;
wire [4:0] npc_sp_x;
wire [3:0] npc_sp_y;
wire [2:0] npc_dir;
wire [4:0] npc_tgt_x;
wire [3:0] npc_tgt_y;
wire npc_auto;
wire npc_esc;
wire has_npc = (npc_dir != 0);

wire npc_trig = has_npc & (npc_auto | ((now_x == trig_x) && (now_y == trig_y)));
reg chasing;
always @(posedge vga_clk or negedge mrst_n) begin
    if (!mrst_n)
        chasing <= 0;
    else if (map_chg)
        chasing <= 0;
    else if (npc_trig)
        chasing <= 1;
end

wire [4:0] npc_x;
wire [3:0] npc_y;
wire at_tgt = (npc_x == npc_tgt_x) && (npc_y == npc_tgt_y);

reg npc_alive;
reg cornered;
always @(posedge vga_clk or negedge mrst_n) begin
    if (!mrst_n) begin
        npc_alive <= 1;
        cornered <= 0;
    end
    else if (map_chg) begin
        npc_alive <= 1;
        cornered <= 0;
    end
    else if (has_npc && at_tgt) begin
        if (npc_esc)
            npc_alive <= 0;
        else
            cornered <= 1;
    end
end

wire [5:0] mdist = (now_x > npc_x ? now_x - npc_x : npc_x - now_x)
            + {2'b00, (now_y > npc_y ? now_y - npc_y : npc_y - now_y)};
wire catch_cond = chasing & npc_alive & ~catch & (mdist == 1);
wire catch_press = catch_cond & any_press;
always @(posedge vga_clk or negedge mrst_n) begin
    if (!mrst_n)
        catch <= 0;
    else if (map_chg)
        catch <= 0;
    else if (catch_press)
        catch <= 1;
end

wire npc_go = chasing & any_press & npc_alive & has_npc
            & ~at_tgt & ~cornered & ~catch & ~catch_cond;

character npc_inst (
    .x (npc_go ? npc_dir : 3'd0),
    .rst_n (mrst_n & ~map_chg),
    .wall (1'b0),
    .clk (vga_clk),
    .spawn_x (npc_sp_x),
    .spawn_y (npc_sp_y),
    .next_x (),
    .next_y (),
    .now_x (npc_x),
    .now_y (npc_y)
);

character character_inst (
    .x (catch_press ? 3'd0 : cout),
    .rst_n (mrst_n & ~map_chg & ~doorflag),
    .wall (wall),
    .clk (vga_clk),
    .spawn_x (load_x),
    .spawn_y (load_y),
    .next_x (next_x),
    .next_y (next_y),
    .now_x (now_x),
    .now_y (now_y)
);

wire [2:0] r_type;
wire [4:0] r_x;
wire [3:0] r_y;
map_check map_check_inst (
    .map_id (map_id),
    .n_x (next_x),
    .n_y (next_y),
    .r_x (r_x),
    .r_y (r_y),
    .map_type (map_type),
    .r_type (r_type),
    .spawn_x (spawn_x),
    .spawn_y (spawn_y),
    .tp_x (tp_x),
    .tp_y (tp_y),
    .trig_x (trig_x),
    .trig_y (trig_y),
    .npc_sp_x (npc_sp_x),
    .npc_sp_y (npc_sp_y),
    .npc_dir (npc_dir),
    .npc_tgt_x (npc_tgt_x),
    .npc_tgt_y (npc_tgt_y),
    .npc_auto (npc_auto),
    .npc_esc (npc_esc)
);

assign wall = (map_type == 1);

wire [9:0] pix_x;
wire [9:0] pix_y;
wire [15:0] pix_data;
vga_pic vga_pic_inst (
    .vga_clk (vga_clk),
    .sys_rst_n (sys_rst_n),
    .pix_x (pix_x),
    .pix_y (pix_y),
    .now_x (now_x),
    .now_y (now_y),
    .npc_x ((has_npc && npc_alive) ? npc_x : 5'd31),
    .npc_y (npc_y),
    .catch (catch),
    .map_id (map_id),
    .r_type (r_type),
    .r_x (r_x),
    .r_y (r_y),
    .pix_data (pix_data)
);

vga_ctrl vga_ctrl_inst (
    .vga_clk (vga_clk),
    .sys_rst_n (sys_rst_n),
    .pix_data (pix_data),
    .pix_x (pix_x),
    .pix_y (pix_y),
    .hsync (hsync),
    .vsync (vsync),
    .rgb (rgb)
);

endmodule
