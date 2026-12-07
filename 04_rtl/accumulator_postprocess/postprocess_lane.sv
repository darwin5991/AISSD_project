////////////////////////////////////////////////////////////////////////////////
// Module Name : postprocess_lane
// Description : 단일 lane 후처리 (ReLU -> arithmetic right shift -> INT8 saturation)
//
// - Datapath  : result32 -> [relu32] -> [arithmetic_rshift32] -> [saturate32_to8] -> output8
////////////////////////////////////////////////////////////////////////////////

module postprocess_lane (
    input  logic signed [31:0]  result32,

    input  logic                relu_en,
    input  logic        [4:0]   output_shift,

    output logic signed [7:0]   output8
);

logic signed [31:0] activated;
logic signed [31:0] shifted;

// 조건부 ReLU (relu_en=1일 때 적용)
relu32 u_relu (
    .data_in(result32),
    .relu_en(relu_en),
    .data_out(activated)
);

// output fractional bit에 맞춰 arithmetic right shift
arithmetic_rshift32 u_shift (
    .data_in(activated),
    .shift(output_shift),
    .data_out(shifted)
);

// signed INT8 범위 [-128, 127] saturation
saturate32_to8 u_saturate (
    .data_in(shifted),
    .data_out(output8)
);

endmodule
