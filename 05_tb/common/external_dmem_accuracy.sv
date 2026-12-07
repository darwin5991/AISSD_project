// Minimal external DMEM for the MNIST accuracy scenario. It loads only the
// supplied initial words and tracks write counts only for ARGMAX results.
// Address checks remain at the external interface; DUT hierarchy is untouched.
module external_dmem_accuracy(input logic clk,en,we,input logic [31:0] addr,wdata,
                              output logic [31:0] rdata);
localparam integer MEM_WORDS=2100000;
logic [31:0] words[0:MEM_WORDS-1];
logic [31:0] results[0:9999];
integer writes[0:9999];
string file_name; integer count,dump_base,dump_words,result_index,idx,fd,bytes_loaded;
initial begin
    rdata=0;
    if(!$value$plusargs("DMEM=%s",file_name) || !$value$plusargs("DMEM_WORDS=%d",count) ||
       !$value$plusargs("DUMP_BASE=%d",dump_base) || !$value$plusargs("DUMP_WORDS=%d",dump_words))
        $fatal(1,"DMEM args");
    if(count<1 || count>MEM_WORDS || dump_words<1 || dump_words>10000 ||
       dump_base<32'h10000000 || ((dump_base-32'h10000000)%4)!=0)
        $fatal(1,"DMEM range args");
    result_index=(dump_base-32'h10000000)/4;
    if(result_index+dump_words>MEM_WORDS) $fatal(1,"result range");
    fd=$fopen(file_name,"rb"); if(!fd) $fatal(1,"DMEM binary open");
    bytes_loaded=$fread(words,fd); $fclose(fd);
    if(bytes_loaded!=count*4) $fatal(1,"DMEM binary byte count %0d expected %0d",bytes_loaded,count*4);
    for(integer i=0;i<dump_words;i=i+1) writes[i]=0;
end
always @(posedge clk) if(en) begin
    if(addr<32'h10000000 || ((addr-32'h10000000)%4)!=0) $fatal(1,"DMEM address alignment/range");
    idx=(addr-32'h10000000)>>2;
    if(idx<0 || idx>=MEM_WORDS) $fatal(1,"DMEM address out of range");
    if(we) begin
        if(idx<result_index || idx>=result_index+dump_words)
            $fatal(1,"unexpected external DMEM write at %08x",addr);
        results[idx-result_index]<=wdata;
        writes[idx-result_index]=writes[idx-result_index]+1;
    end else begin
        if(idx>=count) $fatal(1,"read from uninitialized external DMEM at %08x",addr);
        rdata<=words[idx];
    end
end
task dump_results;
    begin
        if(!$value$plusargs("OUTPUT=%s",file_name)) $fatal(1,"OUTPUT arg");
        fd=$fopen(file_name,"w"); if(!fd) $fatal(1,"output open");
        for(integer i=0;i<dump_words;i=i+1) begin
            if(writes[i]!=1) $fatal(1,"result word %0d write count %0d",i,writes[i]);
            $fdisplay(fd,"%08x",results[i]);
        end
        $fclose(fd);
    end
endtask
endmodule
