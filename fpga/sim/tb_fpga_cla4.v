`timescale 1ns/1ps
module tb_fpga_cla4;
    reg clk; reg [15:0] sw; reg [3:0] btn; wire [15:0] led;
    integer errors, checks, x, y, c;
    fpga_cla4 #(.CIN_BIT(4), .DEB_BIT(2)) dut (.clk(clk), .sw(sw), .btn(btn), .led(led));
    initial clk = 0; always #5 clk = ~clk;
    initial begin
        errors = 0; checks = 0; sw = 0; btn = 4'b0001;
        repeat (5) @(posedge clk); btn[0] = 0;
        for (x = 0; x < 16; x = x + 1) for (y = 0; y < 16; y = y + 1) for (c = 0; c < 2; c = c + 1) begin
            sw = {8'h00, y[3:0], x[3:0]}; btn[1] = c[0];
            repeat (3) @(posedge clk); #1;
            checks = checks + 1;
            if (led[4:0] !== x + y + c || led[13:5] !== 0) begin errors = errors + 1;
                $display("FAIL a=%h b=%h cin=%b led=%b", x[3:0], y[3:0], c[0], led); end
        end
        btn[3] = 1; repeat (40) @(posedge clk); btn[3] = 0; repeat (40) @(posedge clk);
        if (led[14] !== 1'b1) begin errors = errors + 1; $display("FAIL auto"); end
        repeat (100) begin @(posedge clk); #1; if (led[3:0] !== 4'h0 && led[3:0] !== 4'hF) errors = errors + 1; end
        $display("fpga_cla4: %0d vectors (all 512 A,B,Cin combos), %0d errors", checks, errors);
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("TESTS FAILED");
        $finish;
    end
endmodule
