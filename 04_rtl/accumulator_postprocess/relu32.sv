////////////////////////////////////////////////////////////////////////////////
// Module Name : relu32
// Description : 조건부 ReLU (relu_en=1일 때 적용)
////////////////////////////////////////////////////////////////////////////////

module relu32 (
    input  logic signed [31:0]  data_in,
    input  logic                relu_en,

    output logic signed [31:0]  data_out
);

assign data_out = (relu_en && (data_in < 32'sd0)) ? 32'sd0 : data_in;

endmodule
