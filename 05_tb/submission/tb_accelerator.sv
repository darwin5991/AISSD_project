`timescale 1ns/1ps

module tb_accelerator;

localparam integer MAX_CYCLES = 400000;

logic        clk;
logic        rst_n;
logic        start;
logic        busy;
logic        done;

logic        dma_start;
logic        dma_store;
logic [31:0] dma_src;
logic [31:0] dma_dst;
logic [31:0] dma_len;
logic        dma_active;
logic        dma_done;

logic        gemm_start;
logic [31:0] src0;
logic [31:0] src1;
logic [31:0] dst;
logic [31:0] bias;
logic [20:0] dim;
logic [11:0] cfg;
logic        gemm_active;
logic        gemm_done;

logic        arg_start;
logic [31:0] arg_src;
logic [3:0]  arg_len;
logic        arg_done;
logic [3:0]  arg_result;

logic [1:0]  owner;

logic        dmem_en;
logic        dmem_we;
logic [31:0] dmem_addr;
logic [31:0] dmem_wdata;
logic [31:0] dmem_rdata;

logic        all_pass;
integer      cycles;

initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
end

initial begin
    rst_n = 1'b0;
    start = 1'b0;
    repeat (4) @(negedge clk);
    rst_n = 1'b1;
    @(negedge clk);
    start = 1'b1;
    @(negedge clk);
    start = 1'b0;

    wait (done);
    @(negedge clk);
    u_tester.check_results(all_pass);
    if (!all_pass)
        $fatal(1, "TEST FAILED");
    $finish;
end

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        cycles <= 0;
    end else begin
        cycles <= cycles + 1;
        if (cycles > MAX_CYCLES)
            $fatal(1, "WATCHDOG TIMEOUT");
    end
end

npu_tester u_tester (
    .clk(clk),
    .rst_n(rst_n),
    .start(start),
    .busy(busy),
    .done(done),
    .dma_start(dma_start),
    .dma_store(dma_store),
    .dma_src(dma_src),
    .dma_dst(dma_dst),
    .dma_len(dma_len),
    .dma_active(dma_active),
    .dma_done(dma_done),
    .gemm_start(gemm_start),
    .src0(src0),
    .src1(src1),
    .dst(dst),
    .bias(bias),
    .dim(dim),
    .cfg(cfg),
    .gemm_active(gemm_active),
    .gemm_done(gemm_done),
    .arg_start(arg_start),
    .arg_src(arg_src),
    .arg_len(arg_len),
    .arg_done(arg_done),
    .arg_result(arg_result),
    .owner(owner),
    .dma_dmem_en(dmem_en),
    .dma_dmem_we(dmem_we),
    .dma_dmem_addr(dmem_addr),
    .dma_dmem_wdata(dmem_wdata),
    .dmem_rdata(dmem_rdata)
);

accelerator_top u_dut (
    .clk(clk),
    .rst_n(rst_n),
    .dma_start(dma_start),
    .dma_store(dma_store),
    .dma_src(dma_src),
    .dma_dst(dma_dst),
    .dma_len(dma_len),
    .dma_active(dma_active),
    .dma_done(dma_done),
    .gemm_start(gemm_start),
    .src0(src0),
    .src1(src1),
    .dst(dst),
    .bias(bias),
    .dim(dim),
    .cfg(cfg),
    .gemm_active(gemm_active),
    .gemm_done(gemm_done),
    .arg_start(arg_start),
    .arg_src(arg_src),
    .arg_len(arg_len),
    .arg_done(arg_done),
    .arg_result(arg_result),
    .owner(owner),
    .dmem_en(dmem_en),
    .dmem_we(dmem_we),
    .dmem_addr(dmem_addr),
    .dmem_wdata(dmem_wdata),
    .dmem_rdata(dmem_rdata)
);

endmodule
