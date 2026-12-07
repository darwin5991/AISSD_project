`timescale 1ns/1ps

module npu_tester (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        start,
    output logic        busy,
    output logic        done,

    output logic        dma_start,
    output logic        dma_store,
    output logic [31:0] dma_src,
    output logic [31:0] dma_dst,
    output logic [31:0] dma_len,
    input  logic        dma_active,
    input  logic        dma_done,

    output logic        gemm_start,
    output logic [31:0] src0,
    output logic [31:0] src1,
    output logic [31:0] dst,
    output logic [31:0] bias,
    output logic [20:0] dim,
    output logic [11:0] cfg,
    input  logic        gemm_active,
    input  logic        gemm_done,

    output logic        arg_start,
    output logic [31:0] arg_src,
    output logic [3:0]  arg_len,
    input  logic        arg_done,
    input  logic [3:0]  arg_result,

    output logic [1:0]  owner,

    input  logic        dma_dmem_en,
    input  logic        dma_dmem_we,
    input  logic [31:0] dma_dmem_addr,
    input  logic [31:0] dma_dmem_wdata,
    output logic [31:0] dmem_rdata
);

localparam logic [1:0]  OWNER_DMA        = 2'd1;
localparam logic [31:0] DMEM_BASE        = 32'h1000_0000;
localparam integer      NUM_SAMPLES      = 2;
localparam integer      IMEM_WORDS       = 102;
localparam integer      IMEM_DEPTH       = 256;
localparam integer      DMEM_INIT_WORDS  = 117675;
localparam integer      SAMPLE_WORDS     = 164;
localparam integer      GOLDEN_WORDS     = NUM_SAMPLES * SAMPLE_WORDS;
localparam integer      DMEM_TOTAL_WORDS = DMEM_INIT_WORDS + GOLDEN_WORDS;

logic        imem_en;
logic [31:0] imem_addr;
logic [31:0] imem_rdata;

logic        scalar_en;
logic        scalar_we;
logic [31:0] scalar_addr;
logic [31:0] scalar_wdata;

logic        dmem_en;
logic        dmem_we;
logic [31:0] dmem_addr;
logic [31:0] dmem_wdata;
logic [31:0] dmem_word_idx;

logic [31:0] imem   [0:IMEM_DEPTH-1];
logic [31:0] dmem   [0:DMEM_TOTAL_WORDS-1];
logic [31:0] golden [0:GOLDEN_WORDS-1];

assign dmem_en       = (owner == OWNER_DMA) ? dma_dmem_en    : scalar_en;
assign dmem_we       = (owner == OWNER_DMA) ? dma_dmem_we    : scalar_we;
assign dmem_addr     = (owner == OWNER_DMA) ? dma_dmem_addr  : scalar_addr;
assign dmem_wdata    = (owner == OWNER_DMA) ? dma_dmem_wdata : scalar_wdata;
assign dmem_word_idx = (dmem_addr - DMEM_BASE) >> 2;

initial begin
    integer i;
    for (i = 0; i < IMEM_DEPTH; i = i + 1)
        imem[i] = 32'd0;
    for (i = 0; i < DMEM_TOTAL_WORDS; i = i + 1)
        dmem[i] = 32'd0;
    for (i = 0; i < GOLDEN_WORDS; i = i + 1)
        golden[i] = 32'd0;

    $readmemh("imem.hex", imem, 0, IMEM_WORDS - 1);
    $readmemh("dmem.hex", dmem, 0, DMEM_INIT_WORDS - 1);
    $readmemh("golden.hex", golden, 0, GOLDEN_WORDS - 1);
end

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        imem_rdata <= 32'd0;
    end else if (imem_en) begin
        imem_rdata <= imem[imem_addr >> 2];
    end
end

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        dmem_rdata <= 32'd0;
    end else if (dmem_en) begin
        if (dmem_we)
            dmem[dmem_word_idx] <= dmem_wdata;
        else
            dmem_rdata <= dmem[dmem_word_idx];
    end
end

instruction_controller u_ic (
    .clk(clk),
    .rst_n(rst_n),
    .start(start),
    .busy(busy),
    .done(done),
    .imem_en(imem_en),
    .imem_addr(imem_addr),
    .imem_rdata(imem_rdata),
    .scalar_en(scalar_en),
    .scalar_we(scalar_we),
    .scalar_addr(scalar_addr),
    .scalar_wdata(scalar_wdata),
    .dmem_rdata(dmem_rdata),
    .dma_start(dma_start),
    .dma_store(dma_store),
    .gemm_start(gemm_start),
    .arg_start(arg_start),
    .owner(owner),
    .dma_src(dma_src),
    .dma_dst(dma_dst),
    .dma_len(dma_len),
    .dma_done(dma_done),
    .gemm_done(gemm_done),
    .arg_done(arg_done),
    .dma_active(dma_active),
    .gemm_active(gemm_active),
    .arg_result(arg_result),
    .src0(src0),
    .src1(src1),
    .dst(dst),
    .bias(bias),
    .arg_src(arg_src),
    .dim(dim),
    .cfg(cfg),
    .arg_len(arg_len)
);

task automatic check_layer(
    input  integer sample_idx,
    input  integer layer_id,
    input  integer dmem_word_base,
    input  integer golden_word_base,
    input  integer word_count,
    inout  logic   pass_flag
);
    integer mismatches;
    integer i;
    begin
        mismatches = 0;
        for (i = 0; i < word_count; i = i + 1) begin
            if (dmem[dmem_word_base + i] !== golden[golden_word_base + i])
                mismatches = mismatches + 1;
        end
        if (mismatches == 0) begin
            $display("Image %0d - FC%0d    : PASS", sample_idx, layer_id);
        end else begin
            $display("Image %0d - FC%0d    : FAIL (%0d word mismatches)", sample_idx, layer_id, mismatches);
            pass_flag = 1'b0;
        end
    end
endtask

task automatic check_results(output logic all_pass);
    integer sample;
    integer gold_base;
    integer res_base;
    begin
        all_pass = 1'b1;
        for (sample = 0; sample < NUM_SAMPLES; sample = sample + 1) begin
            gold_base = sample * SAMPLE_WORDS;
            res_base  = DMEM_INIT_WORDS + gold_base;

            check_layer(sample, 1, res_base,       gold_base,       128, all_pass);
            check_layer(sample, 2, res_base + 128, gold_base + 128,  32, all_pass);
            check_layer(sample, 3, res_base + 160, gold_base + 160,   3, all_pass);

            if (dmem[res_base + 163] === golden[gold_base + 163]) begin
                $display("Image %0d - ARGMAX : PASS (Output=%0d, Golden=%0d)", sample, dmem[res_base + 163], golden[gold_base + 163]);
            end else begin
                $display("Image %0d - ARGMAX : FAIL (Output=%0d, Golden=%0d)", sample, dmem[res_base + 163], golden[gold_base + 163]);
                all_pass = 1'b0;
            end
        end

        if (all_pass)
            $display("ALL PASS");
        else
            $display("FAIL");
    end
endtask

endmodule
