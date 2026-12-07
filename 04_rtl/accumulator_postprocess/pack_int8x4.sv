////////////////////////////////////////////////////////////////////////////////
// Module Name : pack_int8x4
// Description : 4개 INT8 데이터를 32-bit word로 packing ({lane3, lane2, lane1, lane0})
////////////////////////////////////////////////////////////////////////////////

module pack_int8x4 (
    input  logic signed [7:0]   data_in [0:3],

    output logic        [31:0]  word_out
);

for (genvar lane = 0; lane < 4; lane++) begin : g_pack
    assign word_out[lane*8 +: 8] = data_in[lane];
end

endmodule
