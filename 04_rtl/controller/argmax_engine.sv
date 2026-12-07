////////////////////////////////////////////////////////////////////////////////
// Module Name : argmax_engine
// Description : Activation SRAM 순차 읽기 및 argmax_unit 제어 엔진
//
// - Schedule  : 32-bit word 1회 읽기 -> 4개 INT8 class 순차 비교 (10 classes = 13 cycles)
////////////////////////////////////////////////////////////////////////////////

module argmax_engine (
    input  logic                clk,
    input  logic                rst_n,

    // ARGMAX 제어 및 결과 포트
    input  logic                start,
    input  logic        [31:0]  src,
    input  logic        [3:0]   len,        // 비교할 유효 class 수 (FC3 = 10)
    output logic                done,
    output logic        [3:0]   result,

    // Activation SRAM 읽기 포트
    output logic                bank,
    output logic                read_en,
    output logic        [7:0]   addr,
    input  logic        [31:0]  rdata
);

logic       active;
logic       word_loaded;    // 0: SRAM 1-word 읽기 단계, 1: 4-byte 순차 비교 단계
logic [3:0] index;          // 현재 비교 중인 class 번호
logic [3:0] length;         // 유효 class 수
logic [7:0] base;

// 제어 이벤트
logic accept_start;
logic compare;
logic last_compare;
logic word_done;

assign accept_start = !active && start;
assign compare      = active  && word_loaded;
assign last_compare = compare && (index == length - 4'd1);
assign word_done    = compare && !last_compare && (index[1:0] == 2'd3); // 현재 word 4-byte 비교 완료

// word 미적재 시 SRAM 1-word 읽기 요청
assign read_en = active && !word_loaded;
assign addr    = base + {6'b0, index[3:2]};

// 선택된 byte와 현재 최댓값 비교 및 prediction 갱신
argmax_unit u_argmax (
    .clk(clk),
    .rst_n(rst_n),
    .word_data(rdata),
    .class_index(index),
    .initialize(compare && (index == 4'd0)),
    .compare_en(compare && (index != 4'd0)),
    .prediction(result)
);

// 실행 상태, word 적재 상태 및 done 레지스터
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        active      <= 1'b0;
        word_loaded <= 1'b0;
        done        <= 1'b0;
    end else begin
        done <= last_compare;
        if (accept_start) begin
            active      <= 1'b1;
            word_loaded <= 1'b0;
        end else if (last_compare) begin
            active      <= 1'b0;
            word_loaded <= 1'b0;
        end else if (read_en) begin
            word_loaded <= 1'b1;    // 1-cycle 뒤 rdata 유효
        end else if (word_done) begin
            word_loaded <= 1'b0;    // 다음 word 읽기 요청
        end
    end
end

// 시작 시 비교 길이 및 Activation SRAM 위치 설정 latch
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        length <= 4'd0;
        base   <= 8'd0;
        bank   <= 1'b0;
    end else if (accept_start) begin
        length <= len;
        base   <= src[9:2];
        bank   <= src[17];
    end
end

// Class 인덱스 카운터
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        index <= 4'd0;
    end else if (accept_start) begin
        index <= 4'd0;
    end else if (compare && !last_compare) begin
        index <= index + 1'b1;
    end
end

endmodule
