`timescale 1ns/1ps
// Logic analyzer / 4-channel scope test, SIMD 8-bit adder (no registers on the adder path)
//   Cin  = 100 MHz / 64 = 1.5625 MHz square wave made on the board
//   A = SW7..SW0, B = SW15..SW8, Mode = BTN2 (held = dual 4-bit)
//   Top header    (every signal pin) : Cin
//   Bottom header : pin_out[0..7] = S0..S7, pin_out[8] = Cout_lo, pin_out[9] = Cout, other pins = 0
//   LEDs: Sum = LD7..LD0, Cout_lo = LD8, Cout = LD9, Cin = LD14, Mode = LD15
module dso_simd8_multi (
    input  wire        clk,
    input  wire [15:0] sw,
    input  wire [3:0]  btn,
    output wire [15:0] pin_cin,
    output wire [15:0] pin_out,
    output wire [15:0] led
);
    reg [5:0] cnt = 6'd0;
    always @(posedge clk) cnt <= cnt + 1'b1;
    wire cin  = cnt[5];
    wire mode = btn[2];

    wire [7:0] sum;
    wire       cout_lo, cout;
    simd_adder8 u_add (.a(sw[7:0]), .b(sw[15:8]), .cin(cin), .simd_mode(mode),
                       .sum(sum), .cout_lo(cout_lo), .cout(cout));

    assign pin_cin = {16{cin}};
    assign pin_out = {6'b000000, cout, cout_lo, sum};
    assign led = {mode, cin, 4'b0000, cout, cout_lo, sum};
endmodule
