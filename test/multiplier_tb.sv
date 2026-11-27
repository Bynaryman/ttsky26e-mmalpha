`timescale 1ns/1ps
module multiplier_tb;
    reg clk = 0, reset = 1;
    reg [7:0] a = 0, b = 0;
    wire [7:0] y;
    integer sample, retired;
    reg [7:0] expected;
    integer_mul_w8_l5 dut(.clk(clk), .reset(reset), .a(a), .b(b), .y(y));
    always #5 clk = ~clk;
    initial begin
        @(negedge clk);
        reset = 0;
        for (sample = 0; sample < 65536 + 4; sample = sample + 1) begin
            // An odd multiplier permutes all 16-bit pairs and mixes consecutive inputs.
            {a, b} = (sample * 40503) & 16'hffff;
            @(negedge clk);
            if (sample >= 4) begin
                retired = ((sample - 4) * 40503) & 16'hffff;
                expected = retired[15:8] * retired[7:0];
                if (y !== expected)
                    $fatal(1, "%0d * %0d: got %0d expected %0d",
                           retired[15:8], retired[7:0], y, expected);
            end
        end
        $display("PASS all 65536 byte products, five rising edges, one pair per clock");
        $finish;
    end
endmodule
