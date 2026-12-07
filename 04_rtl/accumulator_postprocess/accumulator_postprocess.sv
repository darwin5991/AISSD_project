////////////////////////////////////////////////////////////////////////////////
// Module Name : accumulator_postprocess
// Description : 4-lane INT32 accumulator 및 INT8 postprocess + 32-bit packing
//
// - Structure : 4개 병렬 accumulator_lane + 32-bit word packing
// - Datapath  : bias[4], psum[4] -> [4x accumulator_lane] -> output_data[31:0]
// - Packing   : output_data = {lane3, lane2, lane1, lane0} (각 8-bit)
////////////////////////////////////////////////////////////////////////////////

module accumulator_postprocess (
    input  logic                clk,
    input  logic                rst_n,

    input  logic                bias_load,
    input  logic signed [7:0]   bias_data [0:3],
    input  logic signed [5:0]   bias_shift,

    input  logic signed [31:0]  partial_sum [0:3],
    input  logic                psum_valid,

    input  logic                result_load,
    input  logic                relu_en,
    input  logic        [4:0]   output_shift,
    output logic        [31:0]  output_data
);

logic signed [7:0] output_bytes [0:3];

// 4개 output lane 병렬 누산 및 후처리
for (genvar lane = 0; lane < 4; lane++) begin : g_accumulator
    accumulator_lane u_lane (
        .clk(clk),
        .rst_n(rst_n),
        .bias_load(bias_load),
        .bias_data(bias_data[lane]),
        .bias_shift(bias_shift),
        .partial_sum(partial_sum[lane]),
        .psum_valid(psum_valid),
        .result_load(result_load),
        .relu_en(relu_en),
        .output_shift(output_shift),
        .output8(output_bytes[lane])
    );
end

// 4개 INT8 결과를 1개 32-bit word로 packing
assign output_data = {output_bytes[3], output_bytes[2], output_bytes[1], output_bytes[0]};

endmodule
