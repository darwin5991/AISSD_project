////////////////////////////////////////////////////////////////////////////////
// Module Name : accelerator_top
// Description : MLP AI 가속기 최상위 합성 경계 모듈
//
// - Submodules : dma_controller, gemm_controller, argmax_engine, npu_memory_wrapper,
//                unpack_int8x4, mac_array, accumulator_postprocess
// - Control    : 외부 owner[1:0] 및 start 신호로 DMA / GEMM / ARGMAX 순차 실행
////////////////////////////////////////////////////////////////////////////////

module accelerator_top(input logic clk,rst_n,
    input logic dma_start,dma_store,input logic [31:0] dma_src,dma_dst,dma_len,
    output logic dma_active,dma_done,
    input logic gemm_start,input logic [31:0] src0,src1,dst,bias,
    input logic [20:0] dim,input logic [11:0] cfg,output logic gemm_active,gemm_done,
    input logic arg_start,input logic [31:0] arg_src,input logic [3:0] arg_len,
    output logic arg_done,output logic [3:0] arg_result,input logic [1:0] owner,
    output logic dmem_en,dmem_we,output logic [31:0] dmem_addr,dmem_wdata,input logic [31:0] dmem_rdata);
logic se,sw;logic [31:0] sa,sd,sr;
logic buf_sel,read_en,bias_en,mac_input_valid,bias_load,result_load,out_we,relu_en,ab,ae;
logic [7:0] in_addr,out_addr,bias_addr,aa;logic [14:0] weight_addr;
logic signed [5:0] bias_shift;logic [4:0] output_shift;
logic [31:0] in_word,out_word,bias_word,arg_word,weight_words[0:3];
logic signed [7:0] input_bytes[0:3],weight_bytes[0:3][0:3],bias_bytes[0:3];
logic signed [31:0] partial_sum[0:3];logic psum_valid;
dma_controller u_dma(clk,rst_n,dma_start,dma_store,dma_src,dma_dst,dma_len,dma_active,dma_done,
    dmem_en,dmem_we,dmem_addr,dmem_wdata,dmem_rdata,se,sw,sa,sd,sr);
gemm_controller u_gemm(clk,rst_n,gemm_start,src0,src1,dst,bias,dim,cfg,gemm_active,gemm_done,buf_sel,read_en,bias_en,
    in_addr,out_addr,bias_addr,weight_addr,mac_input_valid,bias_load,result_load,out_we,bias_shift,output_shift,relu_en);
argmax_engine u_arg(clk,rst_n,arg_start,arg_src,arg_len,arg_done,arg_result,ab,ae,aa,arg_word);
npu_memory_wrapper u_memory(.clk(clk),.rst_n(rst_n),.owner(owner),.dma_en(se),.dma_we(sw),.dma_addr(sa),.dma_wdata(sd),.dma_rdata(sr),
    .buf_sel(buf_sel),.in_en(read_en),.out_we(out_we),.in_addr(in_addr),.out_addr(out_addr),.out_data(out_word),.in_data(in_word),
    .weight_en(read_en),.weight_addr(weight_addr),.weight_data(weight_words),.bias_en(bias_en),.bias_addr(bias_addr),.bias_data(bias_word),
    .arg_bank(ab),.arg_en(ae),.arg_addr(aa),.arg_data(arg_word));
unpack_int8x4 u_input(in_word,input_bytes);
unpack_int8x4 u_bias(bias_word,bias_bytes);
for(genvar j=0;j<4;j=j+1) begin:g_weight
    unpack_int8x4 u_unpack(weight_words[j],weight_bytes[j]);
end
mac_array u_mac(clk,rst_n,mac_input_valid,input_bytes,weight_bytes,partial_sum,psum_valid);
accumulator_postprocess u_accumulator(clk,rst_n,bias_load,bias_bytes,bias_shift,partial_sum,psum_valid,result_load,relu_en,output_shift,out_word);
endmodule
