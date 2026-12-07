////////////////////////////////////////////////////////////////////////////////
// Module Name : accelerator_top
// Description : MLP AI 가속기 최상위 합성 경계 모듈
//
// - Submodules : dma_controller, gemm_controller, argmax_engine, npu_memory_wrapper,
//                unpack_int8x4, mac_array, accumulator_postprocess
// - Control    : 외부 owner[1:0] 및 start 신호로 DMA / GEMM / ARGMAX 순차 실행
////////////////////////////////////////////////////////////////////////////////

module accelerator_top (
    input  logic                clk,
    input  logic                rst_n,

    // DMA 제어 포트
    input  logic                dma_start,
    input  logic                dma_store,
    input  logic        [31:0]  dma_src,
    input  logic        [31:0]  dma_dst,
    input  logic        [31:0]  dma_len,
    output logic                dma_active,
    output logic                dma_done,

    // GEMM 제어 및 설정 포트
    input  logic                gemm_start,
    input  logic        [31:0]  src0,
    input  logic        [31:0]  src1,
    input  logic        [31:0]  dst,
    input  logic        [31:0]  bias,
    input  logic        [20:0]  dim,
    input  logic        [11:0]  cfg,
    output logic                gemm_active,
    output logic                gemm_done,

    // ARGMAX 제어 및 결과 포트
    input  logic                arg_start,
    input  logic        [31:0]  arg_src,
    input  logic        [3:0]   arg_len,
    output logic                arg_done,
    output logic        [3:0]   arg_result,

    // 내부 SRAM 접근 owner 선택 (1: DMA, 2: GEMM, 3: ARGMAX)
    input  logic        [1:0]   owner,

    // 외부 DMEM 인터페이스
    output logic                dmem_en,
    output logic                dmem_we,
    output logic        [31:0]  dmem_addr,
    output logic        [31:0]  dmem_wdata,
    input  logic        [31:0]  dmem_rdata
);

// DMA <-> 내부 SRAM 연결 신호
logic        se;
logic        sw;
logic [31:0] sa;
logic [31:0] sd;
logic [31:0] sr;

// GEMM / ARGMAX 제어 및 주소 신호
logic        buf_sel;
logic        read_en;
logic        bias_en;
logic        mac_input_valid;
logic        bias_load;
logic        result_load;
logic        out_we;
logic        relu_en;
logic        ab;
logic        ae;
logic [7:0]  in_addr;
logic [7:0]  out_addr;
logic [7:0]  bias_addr;
logic [7:0]  aa;
logic [14:0] weight_addr;
logic signed [5:0] bias_shift;
logic [4:0]  output_shift;

// SRAM 32-bit packed word 및 unpack된 INT8 / INT32 데이터 경로
logic [31:0] in_word;
logic [31:0] out_word;
logic [31:0] bias_word;
logic [31:0] arg_word;
logic [31:0] weight_words [0:3];
logic signed [7:0]  input_bytes  [0:3];
logic signed [7:0]  weight_bytes [0:3][0:3];
logic signed [7:0]  bias_bytes   [0:3];
logic signed [31:0] partial_sum  [0:3];
logic               psum_valid;

// 외부 DMEM <-> 내부 SRAM DMA 전송 제어기
dma_controller u_dma (
    .clk(clk),
    .rst_n(rst_n),
    .start(dma_start),
    .store(dma_store),
    .src(dma_src),
    .dst(dma_dst),
    .len(dma_len),
    .active(dma_active),
    .done(dma_done),
    .dmem_en(dmem_en),
    .dmem_we(dmem_we),
    .dmem_addr(dmem_addr),
    .dmem_wdata(dmem_wdata),
    .dmem_rdata(dmem_rdata),
    .sram_en(se),
    .sram_we(sw),
    .sram_addr(sa),
    .sram_wdata(sd),
    .sram_rdata(sr)
);

// FC layer GEMV 주소 생성 및 파이프라인 제어기
gemm_controller u_gemm (
    .clk(clk),
    .rst_n(rst_n),
    .start(gemm_start),
    .src0(src0),
    .src1(src1),
    .dst(dst),
    .bias(bias),
    .dim(dim),
    .cfg(cfg),
    .active(gemm_active),
    .done(gemm_done),
    .buf_sel(buf_sel),
    .read_en(read_en),
    .bias_en(bias_en),
    .in_addr(in_addr),
    .out_addr(out_addr),
    .bias_addr(bias_addr),
    .weight_addr(weight_addr),
    .mac_input_valid(mac_input_valid),
    .bias_load(bias_load),
    .result_load(result_load),
    .out_we(out_we),
    .bias_shift(bias_shift),
    .output_shift(output_shift),
    .relu_en(relu_en)
);

// 최종 출력 클래스 예측 ARGMAX 엔진
argmax_engine u_arg (
    .clk(clk),
    .rst_n(rst_n),
    .start(arg_start),
    .src(arg_src),
    .len(arg_len),
    .done(arg_done),
    .result(arg_result),
    .bank(ab),
    .read_en(ae),
    .addr(aa),
    .rdata(arg_word)
);

// 7-bank 내부 SRAM 및 접근 MUX
npu_memory_wrapper u_memory (
    .clk(clk),
    .rst_n(rst_n),
    .owner(owner),
    .dma_en(se),
    .dma_we(sw),
    .dma_addr(sa),
    .dma_wdata(sd),
    .dma_rdata(sr),
    .buf_sel(buf_sel),
    .in_en(read_en),
    .out_we(out_we),
    .in_addr(in_addr),
    .out_addr(out_addr),
    .out_data(out_word),
    .in_data(in_word),
    .weight_en(read_en),
    .weight_addr(weight_addr),
    .weight_data(weight_words),
    .bias_en(bias_en),
    .bias_addr(bias_addr),
    .bias_data(bias_word),
    .arg_bank(ab),
    .arg_en(ae),
    .arg_addr(aa),
    .arg_data(arg_word)
);

// 32-bit packed word -> 4x INT8 unpack (Input, Bias, Weight 4개 bank)
unpack_int8x4 u_input (
    .word_in(in_word),
    .data_out(input_bytes)
);

unpack_int8x4 u_bias (
    .word_in(bias_word),
    .data_out(bias_bytes)
);

for (genvar j = 0; j < 4; j = j + 1) begin : g_weight
    unpack_int8x4 u_unpack (
        .word_in(weight_words[j]),
        .data_out(weight_bytes[j])
    );
end

// 4x4 PE MAC array (16 MACs/cycle)
mac_array u_mac (
    .clk(clk),
    .rst_n(rst_n),
    .input_valid(mac_input_valid),
    .input_data(input_bytes),
    .weight_data(weight_bytes),
    .partial_sum(partial_sum),
    .psum_valid(psum_valid)
);

// 4-lane INT32 accumulator, ReLU/shift/saturation 후처리 및 32-bit packing
accumulator_postprocess u_accumulator (
    .clk(clk),
    .rst_n(rst_n),
    .bias_load(bias_load),
    .bias_data(bias_bytes),
    .bias_shift(bias_shift),
    .partial_sum(partial_sum),
    .psum_valid(psum_valid),
    .result_load(result_load),
    .relu_en(relu_en),
    .output_shift(output_shift),
    .output_data(out_word)
);

endmodule
