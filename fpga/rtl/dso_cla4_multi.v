`timescale 1ns/1ps
// Logic analyzer / 4-channel scope test, 4-bit CLA (no registers on the adder path)
//   Cin  = 100 MHz / 64 = 1.5625 MHz square wave made on the board
//   A = SW3..SW0, B = SW7..SW4
//   Top header    (every signal pin) : Cin
//   Bottom header : pin_out[0..4] = S0, S1, S2, S3, Cout
//                   pin_out[8..12] = S0, S1, S2, S3, Cout (same again), other pins = 0
//   LEDs: Sum = LD3..LD0, Cout = LD4, Cin = LD15
module dso_cla4_multi (
    input  wire        clk,
    input  wire [15:0] sw,
    input  wire [3:0]  btn,
    output wire [15:0] pin_cin,
    output wire [15:0] pin_out,
    output wire [15:0] led
);
    reg [5:0] cnt = 6'd0;
    always @(posedge clk) cnt <= cnt + 1'b1;
    wire cin = cnt[5];

    wire [3:0] sum;
    wire       cout;
    cla4 u_cla (.a(sw[3:0]), .b(sw[7:4]), .cin(cin), .sum(sum), .cout(cout));

    assign pin_cin = {16{cin}};
    assign pin_out = {3'b000, cout, sum, 3'b000, cout, sum};
    assign led = {cin, 10'b0, cout, sum};
endmodule
