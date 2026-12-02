`timescale 1ns/1ps
module tb_fpga_simd8;
    reg clk; reg [15:0] sw; reg [3:0] btn; wire [15:0] led;
    integer errors, checks, i;
    reg [7:0] ta, tb; reg tc, tm; reg [8:0] full; reg [4:0] lo, hi; reg [9:0] e;
    fpga_simd8 #(.CIN_BIT(4), .MODE_BIT(6), .DEB_BIT(2)) dut (.clk(clk), .sw(sw), .btn(btn), .led(led));
    initial clk = 0; always #5 clk = ~clk;
    initial begin
        errors = 0; checks = 0; sw = 0; btn = 4'b0001;
        repeat (5) @(posedge clk); btn[0] = 0;
        for (i = 0; i < 4096; i = i + 1) begin
            ta = (i * 37 + 11) % 256; tb = (i * 91 + 5) % 256; tc = i[0]; tm = i[1];
            if (i < 4) begin ta = 8'hFF; tb = 8'h00; end
            sw = {tb, ta}; btn[1] = tc; btn[2] = tm;
            repeat (3) @(posedge clk); #1;
            lo = ta[3:0] + tb[3:0] + tc;
            if (!tm) begin full = ta + tb + tc; e = {full[8], lo[4], full[7:0]}; end
            else begin hi = ta[7:4] + tb[7:4]; e = {hi[4], lo[4], hi[3:0], lo[3:0]}; end
            checks = checks + 1;
            if (led[9:0] !== e || led[13:10] !== 0 || led[14] !== tc || led[15] !== tm) begin errors = errors + 1;
                if (errors < 6) $display("FAIL a=%h b=%h cin=%b mode=%b led=%b exp=%b", ta, tb, tc, tm, led, e); end
        end
        btn[3] = 1; repeat (40) @(posedge clk); btn[3] = 0; repeat (40) @(posedge clk);
        if (dut.auto !== 1'b1) begin errors = errors + 1; $display("FAIL auto"); end
        $display("fpga_simd8: %0d vectors checked, %0d errors", checks, errors);
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("TESTS FAILED");
        $finish;
    end
endmodule
