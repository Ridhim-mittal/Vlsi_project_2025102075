`timescale 1ns/1ps

module tb_cla4;
    reg  [3:0] a;
    reg  [3:0] b;
    reg        cin;
    wire [3:0] sum;
    wire       cout;

    reg        clk;
    reg        rst;
    reg  [3:0] ra;
    reg  [3:0] rb;
    reg        rcin;
    wire [3:0] rsum;
    wire       rcout;

    reg  [4:0] expected;
    reg  [4:0] exp_pipe [0:1];
    integer    i;
    integer    k;
    integer    errors;
    integer    checks;
    integer    rerrors;
    integer    rchecks;

    cla4 dut (
        .a   (a),
        .b   (b),
        .cin (cin),
        .sum (sum),
        .cout(cout)
    );

    cla4_top dut_top (
        .clk (clk),
        .rst (rst),
        .a   (ra),
        .b   (rb),
        .cin (rcin),
        .sum (rsum),
        .cout(rcout)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_comb;
        begin
            #1;
            expected = a + b + cin;
            checks = checks + 1;
            if ({cout, sum} !== expected) begin
                errors = errors + 1;
                $display("FAIL comb: a=%b b=%b cin=%b -> cout=%b sum=%b expected %b", a, b, cin, cout, sum, expected);
            end
        end
    endtask

    initial begin
        $dumpfile("tb_cla4.vcd");
        $dumpvars(0, tb_cla4);

        errors  = 0;
        checks  = 0;
        rerrors = 0;
        rchecks = 0;

        a = 4'b0000; b = 4'b0000; cin = 1'b0; #10;

        a = 4'b1111; b = 4'b0000; cin = 1'b0; check_comb; #9;
        cin = 1'b1; check_comb; #9;
        cin = 1'b0; check_comb; #9;
        a = 4'b0101; b = 4'b1010; cin = 1'b1; check_comb; #9;
        a = 4'b1111; b = 4'b1111; cin = 1'b1; check_comb; #9;
        a = 4'b1000; b = 4'b1000; cin = 1'b0; check_comb; #9;
        a = 4'b0111; b = 4'b0001; cin = 1'b0; check_comb; #9;
        a = 4'b0011; b = 4'b0101; cin = 1'b0; check_comb; #9;

        for (i = 0; i < 512; i = i + 1) begin
            {cin, a, b} = i;
            check_comb;
            #1;
        end

        $display("Combinational cla4: %0d vectors checked, %0d errors", checks, errors);
    end

    initial begin
        rst = 1'b1;
        ra = 4'b0000; rb = 4'b0000; rcin = 1'b0;
        exp_pipe[0] = 5'b0;
        exp_pipe[1] = 5'b0;
        @(negedge clk);
        @(negedge clk);
        rst = 1'b0;

        for (k = 0; k < 514; k = k + 1) begin
            @(negedge clk);
            if (k >= 2) begin
                rchecks = rchecks + 1;
                if ({rcout, rsum} !== exp_pipe[1]) begin
                    rerrors = rerrors + 1;
                    $display("FAIL reg: cout=%b sum=%b expected %b at t=%0t", rcout, rsum, exp_pipe[1], $time);
                end
            end
            exp_pipe[1] = exp_pipe[0];
            if (k < 512) begin
                {rcin, ra, rb} = k;
                exp_pipe[0] = ra + rb + rcin;
            end
        end

        $display("Registered cla4_top: %0d vectors checked, %0d errors", rchecks, rerrors);
        if (errors == 0 && rerrors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED");
        $finish;
    end
endmodule
