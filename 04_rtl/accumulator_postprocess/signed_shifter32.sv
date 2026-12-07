////////////////////////////////////////////////////////////////////////////////
// Module Name : signed_shifter32
// Description : Bias 정렬용 양방향 shifter (shift >= 0: left, shift < 0: arithmetic right)
////////////////////////////////////////////////////////////////////////////////

module signed_shifter32 (
    input  logic signed [31:0]  data_in,
    input  logic signed [5:0]   shift,

    output logic signed [31:0]  data_out
);

logic signed [6:0] extended_shift;
logic        [6:0] right_amount;

// -32 부호 반전 시 overflow 방지를 위해 7-bit 확장 후 절대값 계산
assign extended_shift = {shift[5], shift};
assign right_amount = -extended_shift;
assign data_out = (shift >= 6'sd0)
                ? (data_in <<< shift)
                : (data_in >>> right_amount);

endmodule
