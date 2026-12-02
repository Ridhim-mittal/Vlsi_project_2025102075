`timescale 1ns/1ps
// DSO test (output select), 4-bit CLA only (no registers on the adder path)
//   Cin  = 100 MHz / 64 = 1.5625 MHz square wave made on the board
//   A = SW3..SW0, B = SW7..SW4
//   BTN3 = pick which output goes to the bottom header: 0..3 = S0..S3, 4 = Cout
//   Top header    (every signal pin) : Cin             -> DSO CH1
//   Bottom header (every signal pin) : selected output -> DSO CH2
//   LEDs: Sum = LD3..LD0, Cout = LD4, selected output number = LD13..LD10, Cin = LD15
module dso_cla4_sel (
    input  wire        clk,
    input  wire [15:0] sw,
    input  wire [3:0]  btn,
    output wire [15:0] pin_cin,
    output wire [15:0] pin_out,
    output wire [15:0] led
);
    reg [20:0] cnt = 21'd0;
    always @(posedge clk) cnt <= cnt + 1'b1;
    wire cin = cnt[5];

    // BTN3 debounce (sampled about 95 times a second) and output select
    reg tick_d = 1'b0, b_s = 1'b0, b_d = 1'b0;
    reg [3:0] sel = 4'd4;
    always @(posedge clk) begin
        tick_d <= cnt[20];
        if (cnt[20] & ~tick_d) begin
            b_s <= btn[3]; b_d <= b_s;
            if (b_s & ~b_d) sel <= (sel == 4'd4) ? 4'd0 : sel + 1'b1;
        end
    end

    wire [3:0] sum;
    wire       cout;
    cla4 u_cla (.a(sw[3:0]), .b(sw[7:4]), .cin(cin), .sum(sum), .cout(cout));

    wire [4:0] outs = {cout, sum};
    wire       o    = outs[sel];

    assign pin_cin = {16{cin}};
    assign pin_out = {16{o}};
    assign led = {cin, 1'b0, sel, 5'b0, cout, sum};
endmodule
