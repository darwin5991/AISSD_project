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

logic signed [7:0] input_reg [0:3];
logic signed [7:0] weight_reg [0:3] [0:3];

// Stage 1: 공통 input 4개 latch (4개 lane 공유)
for (genvar k = 0; k < 4; k++) begin : g_input
    register_en #(.WIDTH(8)) u_input (
        .clk(clk),
        .rst_n(rst_n),
        .en(1'b1),
        .data_in(input_data[k]),
        .data_out(input_reg[k])
    );
end

// 4개 output lane 병렬 연산
for (genvar lane = 0; lane < 4; lane++) begin : g_dot_product
    // Stage 1: lane별 weight 4개 latch (총 16개)
    for (genvar k = 0; k < 4; k++) begin : g_weight
        register_en #(.WIDTH(8)) u_weight (
            .clk(clk),
            .rst_n(rst_n),
            .en(1'b1),
            .data_in(weight_data[lane][k]),
            .data_out(weight_reg[lane][k])
        );
    end

    // Stage 2~3: lane별 dot_product (multiply reg + adder tree + psum reg)
    dot_product4 u_dot_product (
        .clk(clk),
        .rst_n(rst_n),
        .input_data(input_reg),
        .weight_data(weight_reg[lane]),
        .partial_sum(partial_sum[lane])
    );
end

// psum 출력 타이밍에 맞춰 3 cycle delay (input_valid -> psum_valid)
delay_line #(.WIDTH(1), .DEPTH(3)) u_valid (
    .clk(clk),
    .rst_n(rst_n),
    .data_in(input_valid),
    .data_out(psum_valid)
);

endmodule
