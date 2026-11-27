`default_nettype none
module tt_um_mmalpha(
    input wire [7:0] ui_in, output wire [7:0] uo_out,
    input wire [7:0] uio_in, output wire [7:0] uio_out,
    output wire [7:0] uio_oe, input wire ena, clk, rst_n
);
    reg busy, valid;
    reg [4:0] step;
    reg [7:0] frame [0:7];
    reg [7:0] result [0:3];

    // Issue the two terms of C11, then C12, C21 and C22.
    // The frame groups the A column and B row for k=0, then k=1.
    wire [7:0] a = frame[{step[0], 1'b0, step[2]}];
    wire [7:0] b = frame[{step[0], 1'b1, step[1]}];
    wire [7:0] product, sum;
    reg [7:0] previous_product;

    // The first term is added to +0 in the paper's recurrence. This
    // preserves the rounded product except that -0 becomes +0.
    always @(posedge clk)
        previous_product <= product == 8'h80 ? 8'h00 : product;

    // Every result is captured after a full pipeline refill. Resetting
    // the controller therefore suffices even when a frame is interrupted.
    e4m3_mul_w8_l5 mul(.clk(clk), .reset(1'b0), .a(a), .b(b), .y(product));
    e4m3_add_w8_l4 add(.clk(clk), .reset(1'b0), .a(previous_product), .b(product), .y(sum));

    always @(posedge clk) begin
        if (!rst_n || !ena) begin
            step <= 0;
            busy <= 0;
            valid <= 0;
        end else if (!busy) begin
            if (uio_in[0]) begin
                frame[step[2:0]] <= ui_in;
                valid <= 0;
                if (step == 7) begin
                    step <= 0;
                    busy <= 1;
                end else
                    step <= step + 1'b1;
            end
        end else begin
            step <= step + 1'b1;
            // Steps are counted from zero. The fifth issue edge produces
            // the first product; four adder stages follow the second.
            case (step)
                10: result[0] <= sum;
                12: result[1] <= sum;
                14: result[2] <= sum;
                16: begin
                    result[3] <= sum;
                    step <= 0;
                    busy <= 0;
                    valid <= 1;
                end
                default: ;
            endcase
        end
    end

    assign uo_out = ena && rst_n && valid ? result[uio_in[2:1]] : 8'h00;
    assign uio_out = {valid, !busy, 6'b0};
    assign uio_oe = ena && rst_n ? 8'hc0 : 8'h00;
    wire _unused = &{1'b0, uio_in[7:3]};
endmodule
`default_nettype wire
