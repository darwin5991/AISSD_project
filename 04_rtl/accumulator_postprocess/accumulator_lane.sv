////////////////////////////////////////////////////////////////////////////////
// Module Name : accumulator_lane
// Description : 단일 output lane용 bias 정렬, 누산, result latch 및 postprocess
//
// - Datapath  : bias -> [bias align] -> [accumulator32] -> [result reg] -> [postprocess_lane] -> output8
// - Data type : bias/output8 = signed INT8, 내부 누산/result = signed INT32
// - Feature   : result reg 분리로 이전 결과 postprocess와 다음 group의 bias_load/누산 중첩 가능
////////////////////////////////////////////////////////////////////////////////

module accumulator_lane (
    input  logic                clk,
    input  logic                rst_n,

    input  logic                bias_load,
    input  logic signed [7:0]   bias_data,
    input  logic signed [5:0]   bias_shift,

    input  logic signed [31:0]  partial_sum,
    input  logic                psum_valid,

    input  logic                result_load,
    input  logic                relu_en,
    input  logic        [4:0]   output_shift,

    output logic signed [7:0]   output8
);

logic signed [31:0] bias_ext;
logic signed [6:0]  shift_ext;
logic        [6:0]  right_amount;
logic signed [31:0] bias32;
logic signed [31:0] acc32;
logic signed [31:0] result32;

// INT8 bias를 INT32로 sign-extend 후 bias_shift만큼 정렬 (양수: left, 음수: arithmetic right)
assign bias_ext     = $signed({{24{bias_data[7]}}, bias_data});
assign shift_ext    = $signed({bias_shift[5], bias_shift}); // -32 부호 반전 overflow 방지용 7-bit 확장
assign right_amount = -shift_ext;
assign bias32       = (bias_shift >= 6'sd0)
                    ? (bias_ext <<< bias_shift)
                    : (bias_ext >>> right_amount);

// bias 초기값 load 및 유효한 partial_sum 누산
accumulator32 u_accumulator (
    .clk(clk),
    .rst_n(rst_n),
    .bias_load(bias_load),
    .bias32(bias32),
    .partial_sum(partial_sum),
    .psum_valid(psum_valid),
    .acc32(acc32)
);

// 최종 누산값 latch (다음 group bias_load와 겹치지 않도록 별도 reg 분리)
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        result32 <= 32'sd0;
    else if (result_load)
        result32 <= acc32;
end

// ReLU -> arithmetic right shift -> INT8 saturation
postprocess_lane u_postprocess (
    .result32(result32),
    .relu_en(relu_en),
    .output_shift(output_shift),
    .output8(output8)
);

endmodule
