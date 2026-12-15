`timescale 1ns/1ns
module map_check_tb;
    reg [2:0] m;
    reg [8:0] n, r;
    wire [2:0] t, rt, d;
    wire [8:0] sp, tp, tr, ns, nt;
    wire a, e;
    integer i;

    map_check dut (
        .map_id(m), .n_x(n[8:4]), .n_y(n[3:0]),
        .r_x(r[8:4]), .r_y(r[3:0]),
        .map_type(t), .r_type(rt),
        .spawn_x(sp[8:4]), .spawn_y(sp[3:0]), .tp_x(tp[8:4]), .tp_y(tp[3:0]),
        .trig_x(tr[8:4]), .trig_y(tr[3:0]), .npc_sp_x(ns[8:4]), .npc_sp_y(ns[3:0]),
        .npc_dir(d), .npc_tgt_x(nt[8:4]), .npc_tgt_y(nt[3:0]), .npc_auto(a), .npc_esc(e)
    );

    initial begin
        $dumpfile("map_check_tb.vcd");
        $dumpvars(0, m, n, r, t, rt, sp, tp, tr, ns, nt, d, a, e);

        
        n = {5'd2, 4'd2};
        r = {5'd17, 4'd1};
        for (i = 0; i < 5; i = i + 1) begin
            m = i[2:0];
            #10;
        end

        
        #10 n = {5'd2, 4'd9};
        #10 r = {5'd13, 4'd7};
        #10;

    
        for (i = 0; i < 22; i = i + 1) begin
            case (i)
                0: {m, n} = {3'd0, 5'd8, 4'd7};
                1: {m, n} = {3'd0, 5'd10, 4'd7};
                2: {m, n} = {3'd0, 5'd2, 4'd2};

                3: {m, n} = {3'd1, 5'd12, 4'd7};
                4: {m, n} = {3'd1, 5'd2, 4'd13};
                5: {m, n} = {3'd1, 5'd2, 4'd2};

                6: {m, n} = {3'd2, 5'd11, 4'd3};
                7: {m, n} = {3'd2, 5'd17, 4'd3};
                8: {m, n} = {3'd2, 5'd8, 4'd9};
                9: {m, n} = {3'd2, 5'd11, 4'd5};
                10: {m, n} = {3'd2, 5'd10, 4'd11};
                11: {m, n} = {3'd2, 5'd17, 4'd10};
                12: {m, n} = {3'd2, 5'd2, 4'd2};

                13: {m, n} = {3'd3, 5'd2, 4'd1};
                14: {m, n} = {3'd3, 5'd17, 4'd1};
                15: {m, n} = {3'd3, 5'd2, 4'd13};
                16: {m, n} = {3'd3, 5'd4, 4'd13};
                17: {m, n} = {3'd3, 5'd16, 4'd9};
                18: {m, n} = {3'd3, 5'd11, 4'd7};
                19: {m, n} = {3'd3, 5'd2, 4'd2};

                20: {m, n} = {3'd4, 5'd13, 4'd7};
                21: {m, n} = {3'd4, 5'd2, 4'd2};
            endcase
            #10;
        end
        $finish;
    end
endmodule