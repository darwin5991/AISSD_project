////////////////////////////////////////////////////////////////////////////////
// Module Name : bias_align
// Description : INT8 bias의 INT32 sign-extend 및 fractional bit 정렬
//
// - Datapath  : bias_data[7:0] -> [sign_extend8_to32] -> [signed_shifter32] -> bias32
////////////////////////////////////////////////////////////////////////////////

module bias_align (
    input  logic signed [7:0]   bias_data,
    input  logic signed [5:0]   bias_shift,

    output logic signed [31:0]  bias32
);

logic signed [31:0] extended_bias;

// INT8 -> INT32 sign-extend
sign_extend8_to32 u_extend (
    .data_in(bias_data),
    .data_out(extended_bias)
);

// accumulator fractional bit에 맞춰 좌/우 shift
signed_shifter32 u_shift (
    .data_in(extended_bias),
    .shift(bias_shift),
    .data_out(bias32)
);

endmodule
