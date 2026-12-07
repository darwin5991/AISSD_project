////////////////////////////////////////////////////////////////////////////////
// Module Name : dot_product4
// Description : 4-input dot_product 연산 모듈 (2-stage pipeline)
//
// - Datapath  : input[4], weight[4] -> [8x8 multiply / product reg] -> [adder tree / psum reg] -> partial_sum
// - Data type : input/weight = signed INT8, product/partial_sum = signed INT32
////////////////////////////////////////////////////////////////////////////////

module dot_product4 (
    input  logic                clk,
    input  logic                rst_n,

    input  logic signed [7:0]   input_data [0:3],
    input  logic signed [7:0]   weight_data [0:3],

    output logic signed [31:0]  partial_sum
);

logic signed [31:0] product_comb [0:3];
logic signed [31:0] product_reg [0:3];
logic signed [31:0] sum_comb;

// Stage 2: 4개 원소 병렬 곱셈 (INT8 x INT8 -> INT32) 및 product latch
for (genvar lane = 0; lane < 4; lane++) begin : g_multiply
    signed_multiplier8 u_multiply (
        .a(input_data[lane]),
        .b(weight_data[lane]),
        .product(product_comb[lane])
    );

    register_en #(.WIDTH(32)) u_product (
        .clk(clk),
        .rst_n(rst_n),
        .en(1'b1),
        .data_in(product_comb[lane]),
        .data_out(product_reg[lane])
    );
end

// Stage 3: 4개 product 합산 (adder tree)
adder_tree4 u_tree (
    .products(product_reg),
    .sum(sum_comb)
);

// Stage 3: 최종 partial_sum latch
register_en #(.WIDTH(32)) u_partial_sum (
    .clk(clk),
    .rst_n(rst_n),
    .en(1'b1),
    .data_in(sum_comb),
    .data_out(partial_sum)
);

endmodule
