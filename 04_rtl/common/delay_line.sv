////////////////////////////////////////////////////////////////////////////////
// Module Name : delay_line
// Description : 제어 신호·인덱스 타이밍 정렬용 DEPTH-cycle shift register
//
// - Parameter : WIDTH (데이터 폭), DEPTH (지연 cycle 수, >= 1)
// - Reset     : active-low async reset (전체 stage 0 초기화)
////////////////////////////////////////////////////////////////////////////////

module delay_line #(
    parameter integer WIDTH = 1,
    parameter integer DEPTH = 1
) (
    input  logic                clk,
    input  logic                rst_n,

    input  logic        [WIDTH-1:0] data_in,
    output logic        [WIDTH-1:0] data_out
);

logic [WIDTH-1:0] stages [0:DEPTH-1];

// 매 cycle 1 stage씩 shift
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        for (integer i = 0; i < DEPTH; i = i + 1)
            stages[i] <= '0;
    end else begin
        stages[0] <= data_in;
        for (integer i = 1; i < DEPTH; i = i + 1)
            stages[i] <= stages[i-1];
    end
end

assign data_out = stages[DEPTH-1];

endmodule
