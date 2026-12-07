////////////////////////////////////////////////////////////////////////////////
// Module Name : accumulator_update
// Description : Accumulator write_en 생성 및 bias / 누산값 선택
//
// - Control   : bias_load=1 -> bias32, psum_valid=1 -> sum32 (둘 중 하나만 active)
////////////////////////////////////////////////////////////////////////////////

module accumulator_update (
    input  logic                bias_load,
    input  logic                psum_valid,

    input  logic signed [31:0]  bias32,
    input  logic signed [31:0]  sum32,

    output logic                write_en,
    output logic signed [31:0]  next_value
);

assign write_en = bias_load | psum_valid;

// bias 초기값 load 또는 partial_sum 누산 결과 선택
always_comb begin
    case ({bias_load, psum_valid})
        2'b00: next_value = 32'sd0;   // write_en=0 (기존 값 유지)
        2'b10: next_value = bias32;   // bias 초기화
        2'b01: next_value = sum32;    // partial_sum 누산
        default: next_value = 32'sd0; // 둘다 active 되지 않음
    endcase
end

endmodule
