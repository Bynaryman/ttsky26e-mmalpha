`timescale 1ns/1ps
module multiplier_tb;
    reg clk = 0, reset = 1;
    reg [7:0] a = 0, b = 0;
    wire [7:0] product, sum;
    reg [15:0] expected [0:65535];
    integer sample, pair;
    string expected_file;
    integer_mul_w8_l5 mul(.clk(clk), .reset(reset), .a(a), .b(b), .y(product));
    integer_add_w8_l0 add(.clk(clk), .reset(reset), .a(a), .b(b), .y(sum));
    always #5 clk = ~clk;
    initial begin
        if (!$value$plusargs("expected=%s", expected_file))
            $fatal(1, "Expected +expected=PATH");
        $readmemh(expected_file, expected);
        @(negedge clk);
        reset = 0;
        for (sample = 0; sample < 65536 + 4; sample = sample + 1) begin
            // An odd multiplier permutes all pairs and changes both inputs.
            {a, b} = (sample * 40503) & 16'hffff;
            @(negedge clk);
            if (sample < 65536) begin
                pair = (sample * 40503) & 16'hffff;
                if (sum !== expected[pair][7:0])
                    $fatal(1, "add(%04h): got %h, expected %h", pair, sum, expected[pair][7:0]);
            end
            if (sample >= 4) begin
                pair = ((sample - 4) * 40503) & 16'hffff;
                if (product !== expected[pair][15:8])
                    $fatal(1, "mul(%04h): got %h, expected %h", pair, product, expected[pair][15:8]);
            end
        end
        $display("PASS all 65536 operand pairs for each 8-bit modular operator");
        $finish;
    end
endmodule
