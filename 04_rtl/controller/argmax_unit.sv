////////////////////////////////////////////////////////////////////////////////
// Module Name : argmax_unit
// Description : 32-bit packed word에서 signed INT8 추출, 비교 및 최댓값 index 추적
//
// - Datapath  : word_data[31:0] -> byte select -> signed compare -> max/index register
// - Control   : class 0에서 initialize, 이후 class 1~9 순차 compare_en (동점은 기존 index 유지)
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
logic              greater;
logic              update_en;

// class_index[1:0]에 해당하는 signed INT8 byte 선택
assign candidate = $signed(word_data[class_index[1:0] * 8 +: 8]);

// candidate > max_value 비교 (동점은 기존 index 유지)
assign greater   = ($signed(candidate) > $signed(max_value));
assign update_en = initialize || (compare_en && greater);

// 최댓값 및 prediction index 갱신·유지
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        max_value  <= 8'sd0;
        prediction <= 4'd0;
    end else if (update_en) begin
        max_value  <= candidate;
        prediction <= class_index;
    end
end

endmodule
