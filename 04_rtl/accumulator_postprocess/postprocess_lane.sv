////////////////////////////////////////////////////////////////////////////////
// Module Name : postprocess_lane
// Description : 단일 lane 후처리 (ReLU -> arithmetic right shift -> INT8 saturation)
//
// - Datapath  : result32 -> [ReLU] -> [>>> output_shift] -> [INT8 saturation] -> output8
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
assign activated = (relu_en && (result32 < 32'sd0)) ? 32'sd0 : result32;

// output fractional bit에 맞춰 arithmetic right shift
assign shifted = activated >>> output_shift;

// signed INT8 범위 [-128, 127] saturation
assign output8 = (shifted > 32'sd127)  ? 8'sd127
               : (shifted < -32'sd128) ? 8'sh80
               : $signed(shifted[7:0]);

endmodule
