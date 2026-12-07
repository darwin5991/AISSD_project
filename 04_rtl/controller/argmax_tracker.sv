////////////////////////////////////////////////////////////////////////////////
// Module Name : argmax_tracker
// Description : 현재 최댓값(max_value)과 해당 class index(best_index) 저장
//
// - Record    : 12-bit = {best_index[3:0], max_value[7:0]}
////////////////////////////////////////////////////////////////////////////////

module argmax_tracker (
    input  logic                clk,
    input  logic                rst_n,

    input  logic                initialize,
    input  logic                compare_en,
    input  logic                greater,

    input  logic signed [7:0]   candidate,
    input  logic        [3:0]   candidate_index,

    output logic signed [7:0]   max_value,
    output logic        [3:0]   best_index
);

logic [11:0] candidate_record;
logic [11:0] current_record;
logic [11:0] next_record;
logic write_en;

assign candidate_record = {candidate_index, candidate};
assign max_value = current_record[7:0];
assign best_index = current_record[11:8];

// 초기화 또는 candidate > max_value 시 갱신 결정
argmax_update u_update (
    .initialize(initialize),
    .compare_en(compare_en),
    .greater(greater),
    .current_record(current_record),
    .candidate_record(candidate_record),
    .write_en(write_en),
    .next_record(next_record)
);

// {best_index, max_value} 12-bit register
register_en #(.WIDTH(12)) u_record (
    .clk(clk),
    .rst_n(rst_n),
    .en(write_en),
    .data_in(next_record),
    .data_out(current_record)
);

endmodule
