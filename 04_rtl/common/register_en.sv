////////////////////////////////////////////////////////////////////////////////
// Module Name : register_en
// Description : Enable 제어 가능한 WIDTH-bit D-FF (active-low async reset)
////////////////////////////////////////////////////////////////////////////////

module register_en #(
    parameter integer WIDTH = 32
) (
    input  logic                clk,
    input  logic                rst_n,

    input  logic                en,

    input  logic        [WIDTH-1:0] data_in,
    output logic        [WIDTH-1:0] data_out
);

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        data_out <= '0;
    else if (en)
        data_out <= data_in;
end

endmodule
