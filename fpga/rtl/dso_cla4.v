`timescale 1ns/1ps
// DSO test, 4-bit CLA only (no registers on the adder path)
//   Cin  = 100 MHz / 64 = 1.5625 MHz square wave made on the board
//   A = SW3..SW0, B = SW7..SW4
//   Top header    (every signal pin) : Cin   -> DSO CH1
//   Bottom header (every signal pin) : Cout  -> DSO CH2
//   LEDs: Sum = LD3..LD0, Cout = LD4, Cin = LD15
module dso_cla4 (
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
    assign pin_out = {16{cout}};
    assign led = {cin, 10'b0, cout, sum};
endmodule
