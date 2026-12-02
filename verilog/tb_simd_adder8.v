`timescale 1ns/1ps

module tb_simd_adder8;
    reg  [7:0] a;
    reg  [7:0] b;
    reg        cin;
    reg        simd_mode;
    wire [7:0] sum;
    wire       cout_lo;
    wire       cout;

    reg        clk;
    reg        rst;
    reg  [7:0] ra;
    reg  [7:0] rb;
    reg        rcin;
    reg        rmode;
    wire [7:0] rsum;
    wire       rcout_lo;
    wire       rcout;

    reg  [8:0] exp8;
    reg  [4:0] exp_lo;
    reg  [4:0] exp_hi;
    reg  [9:0] exp_vec;
    reg  [9:0] exp_pipe [0:1];
    integer    i;
    integer    k;
    integer    errors0;
    integer    errors1;
    integer    checks0;
    integer    checks1;
    integer    rerrors;
    integer    rchecks;

    simd_adder8 dut (
        .a        (a),
        .b        (b),
        .cin      (cin),
        .simd_mode(simd_mode),
        .sum      (sum),
        .cout_lo  (cout_lo),
        .cout     (cout)
    );

    simd_adder8_top dut_top (
        .clk      (clk),
        .rst      (rst),
        .a        (ra),
        .b        (rb),
        .cin      (rcin),
        .simd_mode(rmode),
        .sum      (rsum),
        .cout_lo  (rcout_lo),
        .cout     (rcout)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    function [9:0] golden;
        input [7:0] ga;
        input [7:0] gb;
        input       gcin;
        input       gmode;
        reg   [8:0] full;
        reg   [4:0] lo;
        reg   [4:0] hi;
        begin
            lo = ga[3:0] + gb[3:0] + gcin;
            if (gmode == 1'b0) begin
                full = ga + gb + gcin;
                golden = {lo[4], full[8], full[7:0]};
            end else begin
                hi = ga[7:4] + gb[7:4];
                golden = {lo[4], hi[4], hi[3:0], lo[3:0]};
            end
        end
    endfunction

    task check_comb;
        begin
            #1;
            exp_vec = golden(a, b, cin, simd_mode);
            if (simd_mode == 1'b0) begin
                checks0 = checks0 + 1;
                if ({cout_lo, cout, sum} !== exp_vec) begin
                    errors0 = errors0 + 1;
                    if (errors0 < 10)
                        $display("FAIL mode0: a=%h b=%h cin=%b -> cout=%b sum=%h expected cout=%b sum=%h", a, b, cin, cout, sum, exp_vec[8], exp_vec[7:0]);
                end
            end else begin
                checks1 = checks1 + 1;
                if ({cout_lo, cout, sum} !== exp_vec) begin
                    errors1 = errors1 + 1;
                    if (errors1 < 10)
                        $display("FAIL mode1: a=%h b=%h cin=%b -> cout_hi=%b cout_lo=%b sum=%h expected cout_hi=%b cout_lo=%b sum=%h", a, b, cin, cout, cout_lo, sum, exp_vec[8], exp_vec[9], exp_vec[7:0]);
                end
            end
        end
    endtask

    initial begin
        $dumpfile("tb_simd_adder8.vcd");
        $dumpvars(0, tb_simd_adder8);

        errors0 = 0; errors1 = 0; checks0 = 0; checks1 = 0;

        a = 8'h00; b = 8'h00; cin = 1'b0; simd_mode = 1'b0; #10;

        simd_mode = 1'b0;
        a = 8'hFF; b = 8'h00; cin = 1'b0; check_comb; #9;
        cin = 1'b1; check_comb; #9;
        cin = 1'b0; check_comb; #9;
        a = 8'h0F; b = 8'h01; cin = 1'b0; check_comb; #9;
        a = 8'h37; b = 8'h29; cin = 1'b0; check_comb; #9;
        a = 8'hFF; b = 8'hFF; cin = 1'b1; check_comb; #9;
        a = 8'h80; b = 8'h80; cin = 1'b0; check_comb; #9;

        simd_mode = 1'b1;
        a = 8'hFF; b = 8'h00; cin = 1'b0; check_comb; #9;
        cin = 1'b1; check_comb; #9;
        cin = 1'b0; check_comb; #9;
        a = 8'h0F; b = 8'h01; cin = 1'b0; check_comb; #9;
        a = 8'h37; b = 8'h29; cin = 1'b0; check_comb; #9;
        a = 8'hFF; b = 8'hFF; cin = 1'b1; check_comb; #9;
        a = 8'h88; b = 8'h88; cin = 1'b0; check_comb; #9;

        a = 8'h0F; b = 8'h01; cin = 1'b0;
        simd_mode = 1'b0; check_comb; #9;
        simd_mode = 1'b1; check_comb; #9;
        simd_mode = 1'b0; check_comb; #9;

        $dumpoff;

        for (i = 0; i < 262144; i = i + 1) begin
            {simd_mode, cin, a, b} = i;
            check_comb;
        end

        $dumpon;
        a = 8'h00; b = 8'h00; cin = 1'b0; simd_mode = 1'b0; #10;

        $display("Combinational simd_adder8 mode0 (8-bit): %0d vectors checked, %0d errors", checks0, errors0);
        $display("Combinational simd_adder8 mode1 (dual 4-bit): %0d vectors checked, %0d errors", checks1, errors1);
    end

    initial begin
        rerrors = 0;
        rchecks = 0;
        rst = 1'b1;
        ra = 8'h00; rb = 8'h00; rcin = 1'b0; rmode = 1'b0;
        exp_pipe[0] = 10'b0;
        exp_pipe[1] = 10'b0;
        @(negedge clk);
        @(negedge clk);
        rst = 1'b0;

        for (k = 0; k < 2050; k = k + 1) begin
            @(negedge clk);
            if (k >= 2) begin
                rchecks = rchecks + 1;
                if ({rcout_lo, rcout, rsum} !== exp_pipe[1]) begin
                    rerrors = rerrors + 1;
                    if (rerrors < 10)
                        $display("FAIL reg: cout_lo=%b cout=%b sum=%h expected %b at t=%0t", rcout_lo, rcout, rsum, exp_pipe[1], $time);
                end
            end
            exp_pipe[1] = exp_pipe[0];
            if (k < 2048) begin
                ra    = (k * 37 + 11) % 256;
                rb    = (k * 91 + 5) % 256;
                rcin  = k[0];
                rmode = k[1];
                exp_pipe[0] = golden(ra, rb, rcin, rmode);
            end
        end

        wait (checks0 + checks1 >= 262161);
        #20;
        $display("Registered simd_adder8_top: %0d vectors checked, %0d errors", rchecks, rerrors);
        if (errors0 == 0 && errors1 == 0 && rerrors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED");
        $finish;
    end
endmodule
