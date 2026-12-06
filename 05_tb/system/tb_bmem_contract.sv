`timescale 1ns/1ps
// Port-only directed memory regression, no hierarchical memory access.
module bmem_contract_case #(parameter D=196,A=8)(output logic done=0);
logic clk=0,rst_n=0,en=0,we=0;logic[A-1:0]addr=0;logic[31:0]wdata=0,old_q,new_q;
always #5 clk=~clk;
single_port_bram #(.DEPTH(D),.ADDR_WIDTH(A)) inferred(clk,rst_n,en,we,addr,wdata,old_q);
bmem_single_port #(.DEPTH(D),.ADDR_WIDTH(A)) bmem(clk,rst_n,en,we,addr,wdata,new_q);
task check(input logic[31:0] expected);
    if(old_q!==expected || new_q!==expected)$fatal(1,"memory contract depth=%0d expected=%h inferred=%h bmem=%h",D,expected,old_q,new_q);
endtask
task access(input bit enable,write,input integer address,input logic[31:0] data,expected);
    @(negedge clk);en=enable;we=write;addr=address;wdata=data;
    @(posedge clk);#1;check(expected);
endtask
initial begin
    #1;check(0);#1;rst_n=1;
    access(1,1,0,32'h807f00ff,0);
    access(1,1,D-1,32'h12345678,0);
    access(1,0,0,0,32'h807f00ff);
    access(0,0,D-1,0,32'h807f00ff);
    access(1,1,D-1,32'hfedcba98,32'h807f00ff);
    access(1,0,D-1,0,32'hfedcba98);
    #1;rst_n=0;#1;check(0);
    access(1,1,D-1,32'hdeadbeef,0); // reset must suppress write
    @(negedge clk);rst_n=1;en=0;we=0;#1;check(0);
    access(0,0,0,0,0);
    access(1,1,1,32'hffffffff,0); // write after reset must retain zero read output
    access(1,0,D-1,0,32'hfedcba98);
    access(1,0,0,0,32'h807f00ff);
    access(1,0,1,0,32'hffffffff);
    $display("BMEM_CONTRACT_PASS depth=%0d checkpoints=15",D);done=1;
end
endmodule
module tb_bmem_contract;
wire[3:0]done;
bmem_contract_case #(196,8) a(done[0]);
bmem_contract_case #(128,7) b(done[1]);
bmem_contract_case #(29280,15) w(done[2]);
bmem_contract_case #(163,8) bias(done[3]);
initial begin wait(&done);$display("BMEM_ALL_CONTRACT_PASS cases=4 checkpoints=60");$finish;end
initial begin #10000;$fatal(1,"memory watchdog");end
endmodule
