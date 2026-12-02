`timescale 1ns/1ps
// Part II on the Boolean board: registered SIMD-reconfigurable 8-bit adder only
//   A = SW7..SW0, B = SW15..SW8, Cin = BTN1, Mode = BTN2 (held = SIMD), reset = BTN0
//   Sum = LD7..LD0, cout_lo = LD8, Cout = LD9, LD14 = Cin, LD15 = Mode
//   BTN3 toggles AUTO mode (A=FF, B=00, Cin and Mode = square waves) for the DSO
module fpga_simd8 #(
    parameter CIN_BIT  = 16,
    parameter MODE_BIT = 18,
    parameter DEB_BIT  = 19
) (
    input  wire        clk,
    input  wire [15:0] sw,
    input  wire [3:0]  btn,
    output wire [15:0] led
);
    wire rst = btn[0];
    reg [26:0] cnt;
    reg deb_d, b3_s, b3_d, auto;
    initial begin cnt = 0; deb_d = 0; b3_s = 0; b3_d = 0; auto = 0; end
    always @(posedge clk) cnt <= cnt + 1'b1;
    always @(posedge clk) begin
        deb_d <= cnt[DEB_BIT];
        if (cnt[DEB_BIT] & ~deb_d) begin
            b3_s <= btn[3]; b3_d <= b3_s;
            if (b3_s & ~b3_d) auto <= ~auto;
        end
    end

    wire [7:0] a    = auto ? 8'hFF : sw[7:0];
    wire [7:0] b    = auto ? 8'h00 : sw[15:8];
    wire       cin  = auto ? cnt[CIN_BIT]  : btn[1];
    wire       mode = auto ? cnt[MODE_BIT] : btn[2];
    wire [7:0] sum;
    wire       cout_lo, cout;

    simd_adder8_top u_simd (.clk(clk), .rst(rst), .a(a), .b(b), .cin(cin), .simd_mode(mode),
                            .sum(sum), .cout_lo(cout_lo), .cout(cout));

    assign led[7:0]   = sum;
    assign led[8]     = cout_lo;
    assign led[9]     = cout;
    assign led[13:10] = 4'b0;
    assign led[14]    = cin;
    assign led[15]    = mode;
endmodule
