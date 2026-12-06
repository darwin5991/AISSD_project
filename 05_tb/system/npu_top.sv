// Simulation compatibility adapter. Synthesize accelerator_top, never this file.
module npu_top(input logic clk,rst_n,start,output logic busy,done,
    output logic imem_en,output logic [31:0] imem_addr,input logic [31:0] imem_rdata,
    output logic dmem_en,dmem_we,output logic [31:0] dmem_addr,dmem_wdata,input logic [31:0] dmem_rdata);
logic dma_start,dma_store,dma_done,dma_active,gemm_start,gemm_done,gemm_active,arg_start,arg_done;
logic [31:0] dma_src,dma_dst,dma_len,src0,src1,dst,bias,arg_src;
logic [20:0] dim;logic [11:0] cfg;logic [3:0] arg_len,arg_result;logic [1:0] owner;
logic de,dw;logic [31:0] da,dd;
npu_tester u_tester(.clk(clk),.rst_n(rst_n),.start(start),.busy(busy),.done(done),
    .imem_en(imem_en),.imem_addr(imem_addr),.imem_rdata(imem_rdata),
    .dmem_en(dmem_en),.dmem_we(dmem_we),.dmem_addr(dmem_addr),.dmem_wdata(dmem_wdata),.dmem_rdata(dmem_rdata),
    .dma_start(dma_start),.dma_store(dma_store),.dma_src(dma_src),.dma_dst(dma_dst),.dma_len(dma_len),.owner(owner),
    .dma_done(dma_done),.dma_active(dma_active),.gemm_start(gemm_start),.gemm_done(gemm_done),.gemm_active(gemm_active),
    .arg_start(arg_start),.arg_done(arg_done),.arg_result(arg_result),.src0(src0),.src1(src1),.dst(dst),.bias(bias),
    .arg_src(arg_src),.dim(dim),.cfg(cfg),.arg_len(arg_len),.de(de),.dw(dw),.da(da),.dd(dd));
accelerator_top u_core(.clk(clk),.rst_n(rst_n),.dma_start(dma_start),.dma_store(dma_store),.dma_src(dma_src),.dma_dst(dma_dst),.dma_len(dma_len),
    .dma_active(dma_active),.dma_done(dma_done),.gemm_start(gemm_start),.src0(src0),.src1(src1),.dst(dst),.bias(bias),.dim(dim),.cfg(cfg),
    .gemm_active(gemm_active),.gemm_done(gemm_done),.arg_start(arg_start),.arg_src(arg_src),.arg_len(arg_len),.arg_done(arg_done),.arg_result(arg_result),
    .owner(owner),.dmem_en(de),.dmem_we(dw),.dmem_addr(da),.dmem_wdata(dd),.dmem_rdata(dmem_rdata));
endmodule
