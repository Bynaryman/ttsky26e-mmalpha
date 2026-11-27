`default_nettype none
module tt_um_mmalpha(
    input wire [7:0] ui_in, output wire [7:0] uo_out,
    input wire [7:0] uio_in, output wire [7:0] uio_out,
    output wire [7:0] uio_oe, input wire ena, clk, rst_n
);
    localparam LOAD=2'd0, FIRST=2'd1, SECOND=2'd2, DRAIN=2'd3;
    reg [1:0] phase;
    reg [2:0] index;
    reg [7:0] frame[0:7];
    reg [7:0] result[0:3];
    reg ready_result;
    wire transfer = uio_in[0] && phase == LOAD && ena && rst_n;
    wire second_pair = phase == SECOND;
    wire [7:0] c11, c12, c21, c22;
    wire valid;
    alpha_design array_core(
        .clk(clk), .reset(!rst_n || !ena || phase == LOAD),
        .a_1(second_pair ? frame[4] : frame[0]),
        .a_2(second_pair ? frame[5] : frame[1]),
        .b_1(second_pair ? frame[6] : frame[2]),
        .b_2(second_pair ? frame[7] : frame[3]),
        .c_1_1(c11), .c_1_2(c12), .c_2_1(c21), .c_2_2(c22), .valid(valid)
    );
    always @(posedge clk) begin
        if (!rst_n || !ena) begin
            phase <= LOAD;
            index <= 0;
            ready_result <= 0;
        end else case (phase)
            LOAD: if (transfer) begin
                frame[index] <= ui_in;
                index <= index + 1'b1;
                ready_result <= 0;
                if (index == 7) phase <= FIRST;
            end
            FIRST: phase <= SECOND;
            SECOND: phase <= DRAIN;
            DRAIN: if (valid) begin
                result[0] <= c11;
                result[1] <= c12;
                result[2] <= c21;
                result[3] <= c22;
                ready_result <= 1;
                phase <= LOAD;
            end
        endcase
    end
    assign uo_out = ena && rst_n && ready_result ? result[uio_in[2:1]] : 8'b0;
    assign uio_out = {ready_result, phase == LOAD, 6'b0};
    assign uio_oe = ena && rst_n ? 8'hc0 : 8'h00;
    wire _unused = &{1'b0, uio_in[7:3]};
endmodule
`default_nettype wire
