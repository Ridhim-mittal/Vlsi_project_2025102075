`timescale 1ns/1ps
// Part I on the Boolean board: registered 4-bit CLA only
//   A = SW3..SW0, B = SW7..SW4, Cin = BTN1, reset = BTN0
//   Sum = LD3..LD0, Cout = LD4, LD15 = Cin being applied
//   BTN3 toggles AUTO mode (A=1111, B=0000, Cin = square wave) for the DSO
module fpga_cla4 #(
    parameter CIN_BIT = 16,
    parameter DEB_BIT = 19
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

    wire [3:0] a   = auto ? 4'hF : sw[3:0];
    wire [3:0] b   = auto ? 4'h0 : sw[7:4];
    wire       cin = auto ? cnt[CIN_BIT] : btn[1];
    wire [3:0] sum;
    wire       cout;

    cla4_top u_cla4 (.clk(clk), .rst(rst), .a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    assign led[3:0]   = sum;
    assign led[4]     = cout;
    assign led[13:5]  = 9'b0;
    assign led[14]    = auto;
    assign led[15]    = cin;
endmodule
