// Program execution lives in Tester, excluded from accelerator synthesis.
// ISA, CSR, GPR, timer and the scalar/DMA external-memory mux are unchanged.
module npu_tester(input logic clk,rst_n,start,output logic busy,done,
    output logic imem_en,output logic [31:0] imem_addr,input logic [31:0] imem_rdata,
    output logic dmem_en,dmem_we,output logic [31:0] dmem_addr,dmem_wdata,input logic [31:0] dmem_rdata,
    output logic dma_start,dma_store,output logic [31:0] dma_src,dma_dst,dma_len,
    input logic dma_active,dma_done,
    output logic gemm_start,output logic [31:0] src0,src1,dst,bias,
    output logic [20:0] dim,output logic [11:0] cfg,input logic gemm_active,gemm_done,
    output logic arg_start,output logic [31:0] arg_src,output logic [3:0] arg_len,
    input logic arg_done,input logic [3:0] arg_result,output logic [1:0] owner,
    input logic de,dw,input logic [31:0] da,dd);
logic scalar_en,scalar_we;logic [31:0] scalar_addr,scalar_wdata;
instruction_controller u_ic(.clk(clk),.rst_n(rst_n),.start(start),.busy(busy),.done(done),
    .imem_en(imem_en),.imem_addr(imem_addr),.imem_rdata(imem_rdata),
    .scalar_en(scalar_en),.scalar_we(scalar_we),.scalar_addr(scalar_addr),.scalar_wdata(scalar_wdata),.dmem_rdata(dmem_rdata),
    .dma_start(dma_start),.dma_store(dma_store),.dma_src(dma_src),.dma_dst(dma_dst),.dma_len(dma_len),.owner(owner),
    .dma_done(dma_done),.dma_active(dma_active),.gemm_start(gemm_start),.gemm_done(gemm_done),.gemm_active(gemm_active),
    .arg_start(arg_start),.arg_done(arg_done),.arg_result(arg_result),.src0(src0),.src1(src1),.dst(dst),.bias(bias),
    .arg_src(arg_src),.dim(dim),.cfg(cfg),.arg_len(arg_len));
dmem_port_mux u_dmem_mux(owner==1,scalar_en,scalar_we,scalar_addr,scalar_wdata,de,dw,da,dd,dmem_en,dmem_we,dmem_addr,dmem_wdata);
endmodule
