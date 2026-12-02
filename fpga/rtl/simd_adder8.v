`timescale 1ns/1ps

module carry_gate (
    input  wire cout_lo,
    input  wire simd_mode,
    output wire cin_hi
);
    assign cin_hi = ~((~cout_lo) | simd_mode);
endmodule

module simd_adder8 (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       cin,
    input  wire       simd_mode,
    output wire [7:0] sum,
    output wire       cout_lo,
    output wire       cout
);
    wire cin_hi;

    cla4 u_cla0 (
        .a   (a[3:0]),
        .b   (b[3:0]),
        .cin (cin),
        .sum (sum[3:0]),
        .cout(cout_lo)
    );

    carry_gate u_gate (
        .cout_lo  (cout_lo),
        .simd_mode(simd_mode),
        .cin_hi   (cin_hi)
    );

    cla4 u_cla1 (
        .a   (a[7:4]),
        .b   (b[7:4]),
        .cin (cin_hi),
        .sum (sum[7:4]),
        .cout(cout)
    );
endmodule

module simd_adder8_top (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       cin,
    input  wire       simd_mode,
    output wire [7:0] sum,
    output wire       cout_lo,
    output wire       cout
);
    wire [7:0] a_q;
    wire [7:0] b_q;
    wire       cin_q;
    wire       mode_q;
    wire [7:0] sum_d;
    wire       cout_lo_d;
    wire       cout_d;

    dff #(.W(8)) u_reg_a    (.clk(clk), .rst(rst), .d(a),         .q(a_q));
    dff #(.W(8)) u_reg_b    (.clk(clk), .rst(rst), .d(b),         .q(b_q));
    dff #(.W(1)) u_reg_cin  (.clk(clk), .rst(rst), .d(cin),       .q(cin_q));
    dff #(.W(1)) u_reg_mode (.clk(clk), .rst(rst), .d(simd_mode), .q(mode_q));

    simd_adder8 u_add (
        .a        (a_q),
        .b        (b_q),
        .cin      (cin_q),
        .simd_mode(mode_q),
        .sum      (sum_d),
        .cout_lo  (cout_lo_d),
        .cout     (cout_d)
    );

    dff #(.W(8)) u_reg_sum     (.clk(clk), .rst(rst), .d(sum_d),     .q(sum));
    dff #(.W(1)) u_reg_cout_lo (.clk(clk), .rst(rst), .d(cout_lo_d), .q(cout_lo));
    dff #(.W(1)) u_reg_cout    (.clk(clk), .rst(rst), .d(cout_d),    .q(cout));
endmodule
