`timescale 1ns/1ns
module encode(
    input f0,
    input f1,
    input f2,
    input f3,
    output reg [2:0] cout
);

always @(*) begin
    if (f2)
        cout = 3;
    else if (f3)
        cout = 4;
    else if (f0)
        cout = 1;
    else if (f1)
        cout = 2;
    else
        cout = 0;
end

endmodule
