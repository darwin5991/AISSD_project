////////////////////////////////////////////////////////////////////////////////
// Module Name : signed_compare8
// Description : Signed INT8 대소 비교 (a > b일 때만 1, 동점은 0)
////////////////////////////////////////////////////////////////////////////////

module signed_compare8 (
    input  logic signed [7:0]   a,
    input  logic signed [7:0]   b,

    output logic                greater
);

assign greater = ($signed(a) > $signed(b));

endmodule
