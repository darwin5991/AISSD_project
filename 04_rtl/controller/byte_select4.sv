////////////////////////////////////////////////////////////////////////////////
// Module Name : byte_select4
// Description : 32-bit packed word에서 lane(0~3)에 해당하는 signed INT8 1개 선택
////////////////////////////////////////////////////////////////////////////////

module byte_select4 (
    input  logic        [31:0]  word_in,
    input  logic        [1:0]   lane,

    output logic signed [7:0]   data_out
);

assign data_out = word_in[lane * 8 +: 8];

endmodule
