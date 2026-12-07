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

logic        direction;
logic        read_valid;
logic        write_valid;
logic [31:0] src_cursor;
logic [31:0] dst_cursor;
logic [31:0] remaining;
logic [31:0] response_addr;
logic [31:0] write_addr;
logic [31:0] write_data;

wire issue = (state == RUN);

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

// 3-stage 파이프라인 전송 (R: issue -> R+1: read_valid 캡처 -> R+2: write_valid 쓰기)
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        state       <= IDLE;
        direction   <= 0;
        read_valid  <= 0;
        write_valid <= 0;
        done        <= 0;
        remaining   <= 0;
    end else begin
        done        <= 0;
        read_valid  <= issue;
        write_valid <= read_valid;

        // R: source 읽기 요청 및 주소 +4 Byte 증가
        if (issue) begin
            response_addr <= dst_cursor;
            src_cursor    <= src_cursor + 4;
            dst_cursor    <= dst_cursor + 4;
            remaining     <= remaining - 1'b1;
        end

        // R+1: 읽기 응답 데이터와 목적지 주소 latch
        if (read_valid) begin
            write_data <= direction ? sram_rdata : dmem_rdata;
            write_addr <= response_addr;
        end

        case (state)
            IDLE: begin
                if (start) begin
                    state      <= RUN;
                    direction  <= store;
                    src_cursor <= src;
                    dst_cursor <= dst;
                    remaining  <= len >> 2;  // 32-bit word 개수
                end
            end

            // 마지막 word 읽기 요청 발행 시 DRAIN 전환
            RUN: begin
                if (remaining == 1)
                    state <= DRAIN;
            end

            // 마지막 word 쓰기 완료 시 종료
            DRAIN: begin
                if (write_valid && !read_valid) begin
                    state <= IDLE;
                    done  <= 1;
                end
            end

            default: begin end
        endcase
    end
end

endmodule
