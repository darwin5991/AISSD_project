////////////////////////////////////////////////////////////////////////////////
// Module Name : argmax_unit
// Description : 32-bit packed word에서 signed INT8 추출, 비교 및 최댓값 index 추적
//
// - Datapath  : word_data[31:0] -> [byte_select4] -> [signed_compare8] -> [argmax_tracker] -> prediction
// - Control   : class 0에서 initialize, 이후 class 1~9 순차 compare_en
////////////////////////////////////////////////////////////////////////////////

module argmax_unit (
    input  logic                clk,
    input  logic                rst_n,

    input  logic        [31:0]  word_data,
    input  logic        [3:0]   class_index,

    input  logic                initialize,
    input  logic                compare_en,

    output logic        [3:0]   prediction
);

logic signed [7:0] candidate;
logic signed [7:0] max_value;
logic greater;

// class_index[1:0]에 해당하는 byte 선택
byte_select4 u_select (
    .word_in(word_data),
    .lane(class_index[1:0]),
    .data_out(candidate)
);

// candidate > max_value 비교 (동점은 기존 index 유지)
signed_compare8 u_compare (
    .a(candidate),
    .b(max_value),
    .greater(greater)
);

// 최댓값 및 prediction index 갱신·유지
argmax_tracker u_tracker (
    .clk(clk),
    .rst_n(rst_n),
    .initialize(initialize),
    .compare_en(compare_en),
    .greater(greater),
    .candidate(candidate),
    .candidate_index(class_index),
    .max_value(max_value),
    .best_index(prediction)
);

endmodule
