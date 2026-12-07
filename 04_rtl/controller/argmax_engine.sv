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
logic       word_loaded;
logic [3:0] index;
logic [3:0] length;
logic [7:0] base;

wire compare = active && word_loaded;

// word 미적재 시 SRAM 1-word 읽기, 적재 후 4개 byte 순차 비교
assign read_en = active && !word_loaded;
assign addr    = base + {6'b0, index[3:2]};

// 선택된 byte와 현재 최댓값 비교 및 prediction 갱신
argmax_unit u_argmax (
    .clk(clk),
    .rst_n(rst_n),
    .word_data(rdata),
    .class_index(index),
    .initialize(compare && (index == 0)),
    .compare_en(compare && (index != 0)),
    .prediction(result)
);

// 1-word 읽기 -> 4-cycle 순차 비교 제어 루프
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        active      <= 0;
        word_loaded <= 0;
        index       <= 0;
        length      <= 0;
        done        <= 0;
        bank        <= 0;
        base        <= 0;
    end else begin
        done <= 0;
        if (!active) begin
            if (start) begin
                active      <= 1;
                word_loaded <= 0;
                index       <= 0;
                length      <= len;
                base        <= src[9:2];
                bank        <= src[17];
            end
        end else if (read_en) begin
            // 1-cycle 뒤 SRAM rdata 유효
            word_loaded <= 1;
        end else if (compare) begin
            if (index == length - 1'b1) begin
                active      <= 0;
                word_loaded <= 0;
                done        <= 1;
            end else begin
                index <= index + 1'b1;
                // 현재 word의 4번째 byte(lane 3) 비교 완료 시 다음 word 읽기 요청
                if (index[1:0] == 3)
                    word_loaded <= 0;
            end
        end
    end
end

endmodule
