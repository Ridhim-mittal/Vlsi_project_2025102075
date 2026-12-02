`timescale 1ns/1ps
// DSO test (output select), SIMD 8-bit adder only (no registers on the adder path)
//   Cin  = 100 MHz / 64 = 1.5625 MHz square wave made on the board
//   A = SW7..SW0, B = SW15..SW8, Mode = BTN2 (held = dual 4-bit)
//   BTN3 = pick which output goes to the bottom header:
//          0..7 = S0..S7, 8 = Cout_lo, 9 = Cout
//   Top header    (every signal pin) : Cin             -> DSO CH1
//   Bottom header (every signal pin) : selected output -> DSO CH2
//   LEDs: Sum = LD7..LD0, Cout_lo = LD8, Cout = LD9,
//         selected output number = LD13..LD10, Cin = LD14, Mode = LD15
module dso_simd8_sel (
    input  wire        clk,
    input  wire [15:0] sw,
    input  wire [3:0]  btn,
    output wire [15:0] pin_cin,
    output wire [15:0] pin_out,
    output wire [15:0] led
);
    reg [20:0] cnt = 21'd0;
    always @(posedge clk) cnt <= cnt + 1'b1;
    wire cin  = cnt[5];
    wire mode = btn[2];

    // BTN3 debounce (sampled about 95 times a second) and output select
    reg tick_d = 1'b0, b_s = 1'b0, b_d = 1'b0;
    reg [3:0] sel = 4'd9;
    always @(posedge clk) begin
        tick_d <= cnt[20];
        if (cnt[20] & ~tick_d) begin
            b_s <= btn[3]; b_d <= b_s;
            if (b_s & ~b_d) sel <= (sel == 4'd9) ? 4'd0 : sel + 1'b1;
        end
    end

    wire [7:0] sum;
    wire       cout_lo, cout;
    simd_adder8 u_add (.a(sw[7:0]), .b(sw[15:8]), .cin(cin), .simd_mode(mode),
                       .sum(sum), .cout_lo(cout_lo), .cout(cout));

    wire [9:0] outs = {cout, cout_lo, sum};
    wire       o    = outs[sel];

    assign pin_cin = {16{cin}};
    assign pin_out = {16{o}};
    assign led = {mode, cin, sel, cout, cout_lo, sum};
endmodule
