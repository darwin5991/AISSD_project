////////////////////////////////////////////////////////////////////////////////
// Module Name : signed_multiplier8
// Description : Signed INT8 x INT8 곱셈 후 INT32 sign-extend
////////////////////////////////////////////////////////////////////////////////

module signed_multiplier8 (
    input  logic signed [7:0]   a,
    input  logic signed [7:0]   b,

    output logic signed [31:0]  product
);

logic signed [15:0] product16;

assign product16 = a * b;
// 16-bit 곱셈 결과를 32-bit로 sign-extend
assign product = {{16{product16[15]}}, product16};

endmodule
