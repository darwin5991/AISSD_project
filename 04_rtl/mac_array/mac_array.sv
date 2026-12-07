////////////////////////////////////////////////////////////////////////////////
// Module Name : mac_array
// Description : 4x4 PE MAC array (16 MACs/cycle, 3-stage pipeline)
//
// - Structure : 4 output lanes, lane당 4-input dot_product
// - Datapath  : input[4], weight[4][4] -> [operand reg] -> [product reg] -> [adder tree / psum reg] -> psum[4]
// - Data type : input/weight = signed INT8, product/psum = signed INT32
// - Control   : input_valid -> 3-cycle delay -> psum_valid
////////////////////////////////////////////////////////////////////////////////

module mac_array (
    input  logic                clk,
    input  logic                rst_n,

    input  logic                input_valid,
    input  logic signed [7:0]   input_data [0:3],
    input  logic signed [7:0]   weight_data [0:3] [0:3],

    output logic signed [31:0]  partial_sum [0:3],
    output logic                psum_valid
);

logic signed [7:0] input_reg  [0:3];
logic signed [7:0] weight_reg [0:3][0:3];
logic        [2:0] valid_pipe;

// Stage 1: 공통 input 4개 latch (4개 lane 공유)
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        for (int k = 0; k < 4; k++)
            input_reg[k] <= 8'sd0;
    end else begin
        for (int k = 0; k < 4; k++)
            input_reg[k] <= input_data[k];
    end
end

// Stage 1: lane별 weight 4개 latch (총 16개)
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        for (int lane = 0; lane < 4; lane++)
            for (int k = 0; k < 4; k++)
                weight_reg[lane][k] <= 8'sd0;
    end else begin
        for (int lane = 0; lane < 4; lane++)
            for (int k = 0; k < 4; k++)
                weight_reg[lane][k] <= weight_data[lane][k];
    end
end

// Stage 2~3: 4개 output lane 병렬 dot_product (multiply reg + adder tree + psum reg)
for (genvar lane = 0; lane < 4; lane++) begin : g_dot_product
    dot_product4 u_dot_product (
        .clk(clk),
        .rst_n(rst_n),
        .input_data(input_reg),
        .weight_data(weight_reg[lane]),
        .partial_sum(partial_sum[lane])
    );
end

// psum 출력 타이밍에 맞춰 3 cycle delay (input_valid -> psum_valid)
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        valid_pipe <= 3'b000;
    else
        valid_pipe <= {valid_pipe[1:0], input_valid};
end

assign psum_valid = valid_pipe[2];

endmodule
