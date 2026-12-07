// Full MNIST accuracy testbench. Labels live in a separate TB-only memory;
// predictions are compared when the DUT writes ARGMAX results to external DMEM.
`timescale 1ns/1ps
module tb_mnist_accuracy;
logic clk=0,rst_n=0,start=0,busy,done,imem_en,dmem_en,dmem_we;
logic [31:0] imem_addr,imem_rdata,dmem_addr,dmem_wdata,dmem_rdata;
integer limit=0,cycles=0,result_base=0,result_words=0,completed=0;
integer correct=0,progress_interval=1;
logic [31:0] labels[0:9999];
string labels_file;
always #5 clk=~clk;
npu_top dut(.*);
external_imem imem(.clk(clk),.en(imem_en),.addr(imem_addr),.rdata(imem_rdata));
external_dmem_accuracy dmem(.clk(clk),.en(dmem_en),.we(dmem_we),.addr(dmem_addr),.wdata(dmem_wdata),.rdata(dmem_rdata));
initial begin
    if(!$value$plusargs("LIMIT=%d",limit) ||
       !$value$plusargs("DUMP_BASE=%d",result_base) ||
       !$value$plusargs("DUMP_WORDS=%d",result_words) ||
       !$value$plusargs("LABELS=%s",labels_file)) $fatal(1,"accuracy TB args");
    if(result_words<1 || result_words>10000) $fatal(1,"result count out of range");
    progress_interval=(result_words+9)/10;
    $readmemh(labels_file,labels,0,result_words-1);
    $display("MNIST Test Accuracy (RTL)");
    $display("");
    repeat(4) @(negedge clk); rst_n=1;
    @(negedge clk); start=1; @(negedge clk); start=0;
    wait(done); @(negedge clk);
    if(busy || completed!=result_words) $fatal(1,"incomplete inference: %0d/%0d",completed,result_words);
    dmem.dump_results();
    @(negedge clk); if(done || busy || imem_en || dmem_en) $fatal(1,"halt controls");
    $display("");
    $display("Total Images : %0d",result_words);
    $display("Correct      : %0d",correct);
    $display("Accuracy     : %0.2f%%",100.0*correct/result_words);
    $display("NPU_ACCURACY_PASS");
    $finish;
end
always @(posedge clk) begin
    cycles<=cycles+1;
    if(cycles>limit) $fatal(1,"watchdog");
    if(dmem_en && dmem_we) begin
        if(completed>=result_words || dmem_addr!==result_base+completed*4)
            $fatal(1,"unexpected result address/order at result %0d",completed);
        if(labels[completed]>9 || dmem_wdata>9) $fatal(1,"invalid class index at %0d",completed);
        if(dmem_wdata===labels[completed]) correct=correct+1;
        completed=completed+1;
        if((completed%progress_interval)==0 || completed==result_words)
            $display("[%3d%%] %5d / %0d",(100*completed)/result_words,completed,result_words);
    end
end
endmodule
