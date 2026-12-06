// Diagnostic control trace only. Correctness reads external DMEM after ISA STORE.
// No internal SRAM/GPR/CSR extraction or internal arithmetic result comparison.
integer trace_fd=0;
string trace_file,golden_file;
logic [31:0] golden[0:163];
initial begin
    if($value$plusargs("TRACE=%s",trace_file)) begin
        trace_fd=$fopen(trace_file,"w");if(!trace_fd)$fatal(1,"trace open");
        $fdisplay(trace_fd,"cycle,time_ns,rst_n,start,done,owner,dma_start,dma_active,dma_done,dma_store,dma_src,dma_dst,dma_len,dmem_en,dmem_we,dmem_addr,dmem_wdata,gemm_start,gemm_active,gemm_done,dim,src0,src1,dst,bias,read_en,bias_en,mac_valid,psum_valid,bias_load,result_load,out_we,in_addr,out_addr,weight_addr,bias_addr,arg_start,arg_done,arg_read,arg_compare");
    end
end
always @(posedge clk) if(trace_fd) begin
    $fdisplay(trace_fd,"%0d,%0t,%0b,%0b,%0b,%0d,%0b,%0b,%0b,%0b,%0d,%0d,%0d,%0b,%0b,%0d,%0d,%0b,%0b,%0b,%0d,%0d,%0d,%0d,%0d,%0b,%0b,%0b,%0b,%0b,%0b,%0b,%0d,%0d,%0d,%0d,%0b,%0b,%0b,%0b",
        cycles,$time,rst_n,start,done,dut.owner,dut.dma_start,dut.dma_active,dut.dma_done,dut.dma_store,dut.dma_src,dut.dma_dst,dut.dma_len,
        dmem_en,dmem_we,dmem_addr,dmem_wdata,dut.gemm_start,dut.gemm_active,dut.gemm_done,dut.dim,dut.src0,dut.src1,dut.dst,dut.bias,
        dut.u_core.read_en,dut.u_core.bias_en,dut.u_core.mac_input_valid,dut.u_core.psum_valid,dut.u_core.bias_load,dut.u_core.result_load,dut.u_core.out_we,
        dut.u_core.in_addr,dut.u_core.out_addr,dut.u_core.weight_addr,dut.u_core.bias_addr,dut.arg_start,dut.arg_done,dut.u_core.ae,dut.u_core.u_arg.compare);
end
task compare_golden;
    integer base,logical,total,match_count,mismatches,padmatches,offset,index,show_start;
    bit report_capture;
    logic [7:0] expected,actual;
    begin
        if($value$plusargs("GOLDEN=%s",golden_file)) begin
            $readmemh(golden_file,golden,0,163);
            base=(dmem.dump_base-32'h10000000)/4;offset=0;
            report_capture=$test$plusargs("REPORT_CAPTURE");
            for(integer layer=1;layer<=3;layer=layer+1) begin
                logical=(layer==1)?512:((layer==2)?128:10);
                total=(layer==3)?12:logical;match_count=0;mismatches=0;padmatches=0;
                // Display selection uses Golden only. The full comparison below is unchanged.
                show_start=0;
                if(layer<3) begin
                    for(integer j=0;j<logical;j=j+1)
                        if(golden[offset+j/4][8*(j%4)+:8]!=0) begin
                            show_start=(j/4)*4;
                            break;
                        end
                    if(show_start>logical-8)show_start=logical-8;
                end
                if(report_capture)begin
                    $display("\nFC%0d\n",layer);
                    $display("Index    Output    Golden");
                end
                for(integer i=0;i<total;i=i+1) begin
                    index=offset+i/4;expected=golden[index][8*(i%4)+:8];actual=dmem.words[base+index][8*(i%4)+:8];
                    if(actual!==expected) begin
                        mismatches=mismatches+1;
                        $display("GOLDEN_MISMATCH sample=0 layer=fc%0d index=%0d expected=%0d actual=%0d unknown=%0b",layer,i,$signed(expected),$signed(actual),$isunknown(actual));
                    end else if(i<logical)match_count=match_count+1;else padmatches=padmatches+1;
                    if(report_capture)begin
                        if((layer==3 && i<logical)||(layer<3 && i>=show_start && i<show_start+8))
                            $display("%5d      %02X        %02X",i,actual,expected);
                    end else if(i<8)$display("GOLDEN_VALUE sample=0 layer=fc%0d index=%0d expected=%0d actual=%0d",layer,i,$signed(expected),$signed(actual));
                end
                if(report_capture)begin
                    $display("\n%0d / %0d Match",match_count,logical);
                    if(layer==3)$display("Padding: %0d / 2 Match",padmatches);
                    else if(!mismatches)$display("PASS");
                end else $display("GOLDEN_COMPARE sample=0 layer=fc%0d logical=%0d matches=%0d padding_matches=%0d mismatch=%0d",layer,logical,match_count,padmatches,mismatches);
                if(mismatches)$fatal(1,"layer Golden mismatch");
                offset=offset+total/4;
            end
            if(dmem.words[base+163]!==golden[163])begin
                $display("GOLDEN_MISMATCH sample=0 layer=argmax expected=%0d actual=%0d unknown=%0b",golden[163],dmem.words[base+163],$isunknown(dmem.words[base+163]));
                $fatal(1,"ARGMAX Golden mismatch");
            end
            if(report_capture)begin
                $display("ARGMAX: Output %0d  Golden %0d",dmem.words[base+163],golden[163]);
                $display("PASS");
            end else $display("GOLDEN_COMPARE sample=0 layer=argmax matches=1 mismatch=0 expected=%0d actual=%0d",golden[163],dmem.words[base+163]);
        end
        if(trace_fd)$fflush(trace_fd);
    end
endtask
