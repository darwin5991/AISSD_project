////////////////////////////////////////////////////////////////////////////////
// Module Name : dot_product4
// Description : 4-input dot_product 연산 모듈 (2-stage pipeline)
//
// - Datapath  : input[4], weight[4] -> [8x8 multiply / product reg] -> [adder_tree4 / psum reg] -> partial_sum
// - Data type : input/weight = signed INT8, product/partial_sum = signed INT32
////////////////////////////////////////////////////////////////////////////////

module dot_product4 (
    input  logic                clk,
    input  logic                rst_n,

    input  logic signed [7:0]   input_data  [0:3],
    input  logic signed [7:0]   weight_data [0:3],

    output logic signed [31:0]  partial_sum
);

logic signed [15:0] product16   [0:3];
logic signed [31:0] product_reg [0:3];
logic signed [31:0] sum_comb;

// Stage 2: 4개 원소 병렬 곱셈 (signed INT8 x INT8 -> INT16)
always_comb begin
    for (int k = 0; k < 4; k++) begin
        product16[k] = input_data[k] * weight_data[k];
    end
end

// Stage 2: 곱셈 결과 32-bit sign-extend 후 product reg에 latch
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        for (int k = 0; k < 4; k++)
            product_reg[k] <= 32'sd0;
    end else begin
        for (int k = 0; k < 4; k++)
            product_reg[k] <= $signed({{16{product16[k][15]}}, product16[k]});
    end
end

// Stage 3: 4개 product 합산 (adder tree)
adder_tree4 u_tree (
    .products(product_reg),
    .sum(sum_comb)
);

// Stage 3: 최종 partial_sum latch
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        partial_sum <= 32'sd0;
    else
        partial_sum <= sum_comb;
end

endmodule
