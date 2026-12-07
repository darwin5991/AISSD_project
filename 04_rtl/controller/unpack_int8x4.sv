////////////////////////////////////////////////////////////////////////////////
// Module Name : unpack_int8x4
// Description : 32-bit word를 4개 signed INT8로 unpack ({lane3, lane2, lane1, lane0})
////////////////////////////////////////////////////////////////////////////////

module unpack_int8x4 (
    input  logic        [31:0]  word_in,

    output logic signed [7:0]   data_out [0:3]
);

for (genvar lane = 0; lane < 4; lane++) begin : g_unpack
    assign data_out[lane] = word_in[lane*8 +: 8];
end

endmodule
