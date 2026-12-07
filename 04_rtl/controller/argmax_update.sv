////////////////////////////////////////////////////////////////////////////////
// Module Name : argmax_update
// Description : {index, value} record 갱신 조건 판별 (동점은 기존 값 유지)
////////////////////////////////////////////////////////////////////////////////

module argmax_update (
    input  logic                initialize,
    input  logic                compare_en,
    input  logic                greater,

    input  logic        [11:0]  current_record,
    input  logic        [11:0]  candidate_record,

    output logic                write_en,
    output logic        [11:0]  next_record
);

always_comb begin
    write_en = 1'b0;
    next_record = current_record;
    // 첫 원소 초기화 또는 현재 최댓값 초과 시 갱신
    if (initialize || (compare_en && greater)) begin
        write_en = 1'b1;
        next_record = candidate_record;
    end
end

endmodule
