////////////////////////////////////////////////////////////////////////////////
// Module Name : dma_controller
// Description : 외부 DMEM <-> 내부 SRAM 32-bit word 단위 DMA 전송 제어기
//
// - Direction : store=0 (LOAD: DMEM -> SRAM), store=1 (STORE: SRAM -> DMEM)
// - Pipeline  : R(source read) -> R+1(data/addr capture) -> R+2(dest write), N words = N+2 cycles
////////////////////////////////////////////////////////////////////////////////

module dma_controller (
    input  logic                clk,
    input  logic                rst_n,

    // DMA 제어 및 설정 포트
    input  logic                start,
    input  logic                store,      // 0: LOAD (DMEM -> SRAM), 1: STORE (SRAM -> DMEM)
    input  logic        [31:0]  src,
    input  logic        [31:0]  dst,
    input  logic        [31:0]  len,        // 전송 길이 (Byte 단위, 4-Byte 정렬)
    output logic                active,
    output logic                done,

    // 외부 DMEM 인터페이스
    output logic                dmem_en,
    output logic                dmem_we,
    output logic        [31:0]  dmem_addr,
    output logic        [31:0]  dmem_wdata,
    input  logic        [31:0]  dmem_rdata,

    // 내부 SRAM 인터페이스
    output logic                sram_en,
    output logic                sram_we,
    output logic        [31:0]  sram_addr,
    output logic        [31:0]  sram_wdata,
    input  logic        [31:0]  sram_rdata
);

typedef enum logic [1:0] {IDLE, RUN, DRAIN} state_t;
state_t state;
state_t next_state;

logic        direction;
logic        read_valid;    // R+1: 읽기 응답 유효
logic        write_valid;   // R+2: 목적지 쓰기 유효
logic [31:0] src_cursor;
logic [31:0] dst_cursor;
logic [31:0] remaining;     // 남은 전송 word 수
logic [31:0] response_addr; // R+1 단계 목적지 주소
logic [31:0] write_addr;    // R+2 단계 목적지 주소
logic [31:0] write_data;    // R+2 단계 쓰기 데이터

// 상태별 제어 이벤트
logic accept_start;
logic issue;
logic last_issue;
logic drain_done;

assign accept_start = (state == IDLE)  && start;
assign issue        = (state == RUN);
assign last_issue   = (state == RUN)   && (remaining == 32'd1);
assign drain_done   = (state == DRAIN) && write_valid && !read_valid;

// FSM 다음 상태 조합 로직
always_comb begin
    next_state = state;
    case (state)
        IDLE:  if (start)      next_state = RUN;
        RUN:   if (last_issue) next_state = DRAIN;
        DRAIN: if (drain_done) next_state = IDLE;
        default:               next_state = IDLE;
    endcase
end

// FSM 상태 및 done 레지스터
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        state <= IDLE;
        done  <= 1'b0;
    end else begin
        state <= next_state;
        done  <= drain_done;
    end
end

// 전송 방향 및 잔여 word 카운터
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        direction <= 1'b0;
        remaining <= 32'd0;
    end else if (accept_start) begin
        direction <= store;
        remaining <= len >> 2;      // 32-bit word 개수
    end else if (issue) begin
        remaining <= remaining - 1'b1;
    end
end

// source / destination 주소 커서 (word당 +4 Byte 증가)
always_ff @(posedge clk) begin
    if (accept_start) begin
        src_cursor <= src;
        dst_cursor <= dst;
    end else if (issue) begin
        src_cursor <= src_cursor + 32'd4;
        dst_cursor <= dst_cursor + 32'd4;
    end
end

// 3-stage 파이프라인 valid 체인 (R: issue -> R+1: read_valid -> R+2: write_valid)
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        read_valid  <= 1'b0;
        write_valid <= 1'b0;
    end else begin
        read_valid  <= issue;
        write_valid <= read_valid;
    end
end

// 파이프라인 목적지 주소 및 읽기 응답 데이터 latch
always_ff @(posedge clk) begin
    // R: 이번 읽기에 대응하는 목적지 주소 보관
    if (issue)
        response_addr <= dst_cursor;

    // R+1: 도착한 읽기 데이터와 목적지 주소를 R+2 쓰기 단계로 전달
    if (read_valid) begin
        write_data <= direction ? sram_rdata : dmem_rdata;
        write_addr <= response_addr;
    end
end

assign active = (state != IDLE);

// direction=0 (LOAD): DMEM read / SRAM write, direction=1 (STORE): SRAM read / DMEM write
assign dmem_en    = direction ? write_valid : issue;
assign dmem_we    = direction;
assign dmem_addr  = direction ? write_addr : src_cursor;
assign dmem_wdata = write_data;

assign sram_en    = direction ? issue : write_valid;
assign sram_we    = !direction;
assign sram_addr  = direction ? src_cursor : write_addr;
assign sram_wdata = write_data;

endmodule
