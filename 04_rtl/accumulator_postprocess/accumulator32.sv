////////////////////////////////////////////////////////////////////////////////
// Module Name : accumulator32
// Description : 단일 32-bit signed accumulator (bias 초기화 및 psum 누산)
//
// - Datapath  : (acc32 + partial_sum) or bias32 -> [register_en] -> acc32
////////////////////////////////////////////////////////////////////////////////

module accumulator32 (
    input  logic                clk,
    input  logic                rst_n,

    input  logic                bias_load,
    input  logic signed [31:0]  bias32,

    input  logic                psum_valid,
    input  logic signed [31:0]  partial_sum,

    output logic signed [31:0]  acc32
);

logic signed [31:0] sum32;
logic signed [31:0] next_value;
logic write_en;

// 현재 누산값 + 신규 partial_sum
signed_adder32 u_add (
    .a(acc32),
    .b(partial_sum),
    .sum(sum32)
);

// bias_load / psum_valid에 따른 갱신 값 및 write_en 선택
accumulator_update u_update (
    .bias_load(bias_load),
    .psum_valid(psum_valid),
    .bias32(bias32),
    .sum32(sum32),
    .write_en(write_en),
    .next_value(next_value)
);

// 32-bit accumulator register
register_en #(.WIDTH(32)) u_accumulator (
    .clk(clk),
    .rst_n(rst_n),
    .en(write_en),
    .data_in(next_value),
    .data_out(acc32)
);

endmodule
