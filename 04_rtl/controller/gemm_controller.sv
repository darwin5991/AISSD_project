////////////////////////////////////////////////////////////////////////////////
// Module Name : gemm_controller
// Description : 단일 FC layer GEMV 연산 주소 생성 및 파이프라인 제어기
//
// - Loop      : Output 4-channel group 단위 반복 (group 전환 시 1-cycle bubble)
// - Pipeline  : R(SRAM read) -> R+1(MAC valid / bias0) -> R+5(result_load / next bias) -> R+6(out_we)
////////////////////////////////////////////////////////////////////////////////

module gemm_controller (
    input  logic                clk,
    input  logic                rst_n,
    input  logic                start,

    // Layer 주소 / 차원 / 양자화 설정 입력
    input  logic        [31:0]  src0,
    input  logic        [31:0]  src1,
    input  logic        [31:0]  dst,
    input  logic        [31:0]  bias,
    input  logic        [20:0]  dim,
    input  logic        [11:0]  cfg,

    // 실행 상태 출력
    output logic                active,
    output logic                done,

    // Memory Wrapper 제어 및 주소 출력
    output logic                buf_sel,
    output logic                read_en,
    output logic                bias_en,
    output logic        [7:0]   in_addr,
    output logic        [7:0]   out_addr,
    output logic        [7:0]   bias_addr,
    output logic        [14:0]  weight_addr,

    // MAC / Accumulator 파이프라인 제어 및 후처리 설정 출력
    output logic                mac_input_valid,
    output logic                bias_load,
    output logic                result_load,
    output logic                out_we,
    output logic signed [5:0]   bias_shift,
    output logic        [4:0]   output_shift,
    output logic                relu_en
);

typedef enum logic [1:0] {IDLE, PREP, RUN, DRAIN} state_t;
state_t state;
state_t next_state;

// Layer 파라미터 및 loop counter
logic [7:0]  q;             // K / 4 (group당 input word 수)
logic [7:0]  groups;        // ceil(N / 4) (전체 output group 수)
logic [7:0]  input_word;    // 현재 group 내 input word 인덱스
logic [7:0]  input_base;
logic [7:0]  output_base;
logic [7:0]  bias_base;
logic [6:0]  group_index;   // 현재 읽기 중인 output group 번호 (R)
logic [6:0]  stored_group;  // 쓰기 시점 output group 번호 (R+6)
logic [14:0] weight_cursor;

// 읽기 시점(R) 이벤트 및 파이프라인 지연 태그
logic last_input;
logic last_read;
logic next_bias;
logic first_read;
logic first_d1;             // R+1: group 0 bias_load
logic next_d5;              // R+5: 다음 group bias_load
logic last_d6;              // R+6: 마지막 group 쓰기 완료

logic accept_start;
logic drain_done;

assign accept_start = (state == IDLE)  && start;
assign drain_done   = (state == DRAIN) && last_d6;

// 조합 제어 신호 (읽기 시점 R 기준)
assign active     = (state != IDLE);
assign read_en    = (state == RUN && input_word < q);                     // input_word == q일 때 1-cycle group bubble
assign bias_en    = read_en && (input_word == 8'd0);                      // 각 group 첫 읽기 시 bias SRAM 읽기
assign first_read = bias_en && (group_index == 7'd0);                     // group 0 첫 읽기
assign last_input = read_en && (input_word == q - 8'd1);                  // 현재 group 마지막 input word 읽기
assign last_read  = last_input && ({1'b0, group_index} == groups - 8'd1); // 전체 layer 마지막 읽기
assign next_bias  = last_input && !last_read;                             // 다음 group 존재 시 bias load 예약

// SRAM 주소 생성
assign in_addr     = input_base + input_word;
assign weight_addr = weight_cursor;
assign bias_addr   = bias_base + {1'b0, group_index};
assign out_addr    = output_base + {1'b0, stored_group};

// group 0은 R+1, 이후 group은 이전 group 마지막 읽기 기준 R+5에 bias_load
assign bias_load = first_d1 || next_d5;

// R+1: SRAM 1-cycle 읽기 지연에 맞춰 MAC valid 및 group 0 bias_load 정렬
delay_line #(.WIDTH(1), .DEPTH(1)) u_valid (
    .clk(clk),
    .rst_n(rst_n),
    .data_in(read_en),
    .data_out(mac_input_valid)
);

delay_line #(.WIDTH(1), .DEPTH(1)) u_first (
    .clk(clk),
    .rst_n(rst_n),
    .data_in(first_read),
    .data_out(first_d1)
);

// R+5: 마지막 MAC 누산 완료 시점에 맞춰 result_load 및 다음 group bias_load 정렬
delay_line #(.WIDTH(1), .DEPTH(5)) u_result (
    .clk(clk),
    .rst_n(rst_n),
    .data_in(last_input),
    .data_out(result_load)
);

delay_line #(.WIDTH(1), .DEPTH(5)) u_bias (
    .clk(clk),
    .rst_n(rst_n),
    .data_in(next_bias),
    .data_out(next_d5)
);

// R+6: 후처리 완료된 packed output의 SRAM 쓰기(out_we), 주소(stored_group), 완료(last_d6) 정렬
delay_line #(.WIDTH(1), .DEPTH(6)) u_write (
    .clk(clk),
    .rst_n(rst_n),
    .data_in(last_input),
    .data_out(out_we)
);

delay_line #(.WIDTH(7), .DEPTH(6)) u_group (
    .clk(clk),
    .rst_n(rst_n),
    .data_in(group_index),
    .data_out(stored_group)
);

delay_line #(.WIDTH(1), .DEPTH(6)) u_last (
    .clk(clk),
    .rst_n(rst_n),
    .data_in(last_read),
    .data_out(last_d6)
);

// FSM 다음 상태 조합 로직
always_comb begin
    next_state = state;
    case (state)
        IDLE:  if (start)     next_state = PREP;
        PREP:                 next_state = RUN;
        RUN:   if (last_read) next_state = DRAIN;
        DRAIN: if (last_d6)   next_state = IDLE;
        default:              next_state = IDLE;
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

// 후처리 및 Activation buffer 선택 설정 latch
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        buf_sel      <= 1'b0;
        bias_shift   <= 6'sd0;
        output_shift <= 5'd0;
        relu_en      <= 1'b0;
    end else if (accept_start) begin
        buf_sel      <= src0[17];   // 0: Bank A->B, 1: Bank B->A
        bias_shift   <= $signed(cfg[5:0]);
        output_shift <= cfg[10:6];
        relu_en      <= cfg[11];
    end
end

// Layer 차원 및 base 주소 latch
always_ff @(posedge clk) begin
    if (accept_start) begin
        q           <= dim[9:2];
        groups      <= ({1'b0, dim[19:10]} + 11'd3) >> 2;
        input_base  <= src0[9:2];
        output_base <= dst[9:2];
        bias_base   <= bias[9:2];
    end
end

// Input / Output group 카운터 및 Weight 주소 커서
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        input_word    <= 8'd0;
        group_index   <= 7'd0;
        weight_cursor <= 15'd0;
    end else if (accept_start) begin
        input_word    <= 8'd0;
        group_index   <= 7'd0;
        weight_cursor <= src1[16:2];
    end else if (state == RUN) begin
        if (read_en) begin
            input_word    <= input_word + 1'b1;
            weight_cursor <= weight_cursor + 1'b1;
        end else begin
            // 1-cycle group bubble에서 input_word 초기화 및 다음 group 전환
            input_word  <= 8'd0;
            group_index <= group_index + 1'b1;
        end
    end
end

endmodule
