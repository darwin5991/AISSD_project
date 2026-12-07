////////////////////////////////////////////////////////////////////////////////
// Module Name : arithmetic_rshift32
// Description : Signed INT32 arithmetic right shift (requantization scale 조정)
////////////////////////////////////////////////////////////////////////////////

module arithmetic_rshift32 (
    input  logic signed [31:0]  data_in,
    input  logic        [4:0]   shift,

    output logic signed [31:0]  data_out
);

assign data_out = data_in >>> shift;

endmodule
