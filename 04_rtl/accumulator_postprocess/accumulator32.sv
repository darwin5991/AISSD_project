////////////////////////////////////////////////////////////////////////////////
// Module Name : accumulator32
// Description : 단일 32-bit signed accumulator (bias 초기화 및 psum 누산)
//
// - Control   : bias_load=1 -> bias32, psum_valid=1 -> acc32 + partial_sum (둘 중 하나만 active)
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
logic               write_en;

assign sum32    = acc32 + partial_sum;
assign write_en = bias_load | psum_valid;

// bias 초기값 load 또는 partial_sum 누산 결과 선택
always_comb begin
    case ({bias_load, psum_valid})
        2'b00:   next_value = 32'sd0;   // write_en=0 (기존 값 유지)
        2'b10:   next_value = bias32;   // bias 초기화
        2'b01:   next_value = sum32;    // partial_sum 누산
        default: next_value = 32'sd0;   // 둘다 active 되지 않음
    endcase
end

// 32-bit accumulator register
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        acc32 <= 32'sd0;
    else if (write_en)
        acc32 <= next_value;
end

endmodule
