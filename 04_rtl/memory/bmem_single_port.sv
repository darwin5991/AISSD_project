////////////////////////////////////////////////////////////////////////////////
// Module Name : bmem_single_port
// Description : Vivado Block Memory Generator (BMG) IP single-port SRAM wrapper
//
// - IP 선택   : DEPTH 파라미터(196 / 128 / 29280 / 163)에 따라 BMG IP 매핑
// - Reset     : read_seen으로 reset 후 첫 읽기 전까지 rdata를 0으로 masking (메모리 내용 유지)
////////////////////////////////////////////////////////////////////////////////

module bmem_single_port #(
    parameter integer DEPTH=196,
    parameter integer ADDR_WIDTH=8
)(input logic clk,rst_n,en,we,input logic [ADDR_WIDTH-1:0] addr,
  input logic [31:0] wdata,output logic [31:0] rdata);
logic [31:0] raw;
logic read_seen;
// reset 해제 상태에서만 BMG IP 접근 허용
wire access_en=rst_n && en;
// reset 직후 첫 유효 읽기 전까지 stale 출력 마스킹용 flag
always_ff @(posedge clk or negedge rst_n)
    if(!rst_n) read_seen<=0;
    else if(en && !we) read_seen<=1;
assign rdata=read_seen?raw:32'b0;
// DEPTH별 Vivado BMG IP 선택
generate
    if(DEPTH==196) begin:g_a
        bmem_196 u_ip(.clka(clk),.ena(access_en),.wea(we),.addra(addr),.dina(wdata),.douta(raw));
    end else if(DEPTH==128) begin:g_b
        bmem_128 u_ip(.clka(clk),.ena(access_en),.wea(we),.addra(addr),.dina(wdata),.douta(raw));
    end else if(DEPTH==29280) begin:g_w
        bmem_29280 u_ip(.clka(clk),.ena(access_en),.wea(we),.addra(addr),.dina(wdata),.douta(raw));
    end else if(DEPTH==163) begin:g_bias
        bmem_163 u_ip(.clka(clk),.ena(access_en),.wea(we),.addra(addr),.dina(wdata),.douta(raw));
    end
endgenerate
endmodule
