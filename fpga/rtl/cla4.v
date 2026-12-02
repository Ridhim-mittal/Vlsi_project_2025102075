`timescale 1ns/1ps

module cla4 (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);
    wire [3:0] p;
    wire [3:0] g;
    wire [4:0] c;

    assign g = a & b;
    assign p = a ^ b;

    assign c[0] = cin;
    assign c[1] = g[0] | (p[0] & c[0]);
    assign c[2] = g[1] | (p[1] & (g[0] | (p[0] & c[0])));
    assign c[3] = g[2] | (p[2] & (g[1] | (p[1] & (g[0] | (p[0] & c[0])))));
    assign c[4] = g[3] | (p[3] & (g[2] | (p[2] & (g[1] | (p[1] & (g[0] | (p[0] & c[0])))))));

    assign sum  = p ^ c[3:0];
    assign cout = c[4];
endmodule

module dff #(
    parameter W = 1
) (
    input  wire         clk,
    input  wire         rst,
    input  wire [W-1:0] d,
    output reg  [W-1:0] q
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            q <= {W{1'b0}};
        else
            q <= d;
    end
endmodule

module cla4_top (
    input  wire       clk,
    input  wire       rst,
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);
    wire [3:0] a_q;
    wire [3:0] b_q;
    wire       cin_q;
    wire [3:0] sum_d;
    wire       cout_d;

    dff #(.W(4)) u_reg_a   (.clk(clk), .rst(rst), .d(a),      .q(a_q));
    dff #(.W(4)) u_reg_b   (.clk(clk), .rst(rst), .d(b),      .q(b_q));
    dff #(.W(1)) u_reg_cin (.clk(clk), .rst(rst), .d(cin),    .q(cin_q));

    cla4 u_cla (
        .a   (a_q),
        .b   (b_q),
        .cin (cin_q),
        .sum (sum_d),
        .cout(cout_d)
    );

    dff #(.W(4)) u_reg_sum  (.clk(clk), .rst(rst), .d(sum_d),  .q(sum));
    dff #(.W(1)) u_reg_cout (.clk(clk), .rst(rst), .d(cout_d), .q(cout));
endmodule
