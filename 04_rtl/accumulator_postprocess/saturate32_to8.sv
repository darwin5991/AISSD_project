////////////////////////////////////////////////////////////////////////////////
// Module Name : saturate32_to8
// Description : Signed INT32를 signed INT8 범위 [-128, 127]로 saturation
////////////////////////////////////////////////////////////////////////////////

module saturate32_to8 (
    input  logic signed [31:0]  data_in,

    output logic signed [7:0]   data_out
);

assign data_out = (data_in > 32'sd127)  ? 8'sd127
                : (data_in < -32'sd128) ? 8'sh80
                : $signed(data_in[7:0]);

endmodule
