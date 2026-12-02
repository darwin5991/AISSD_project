// BMG native single-port replacement; no extra read-data pipeline stage.
// BMG NO_CHANGE holds raw output during writes/disable. read_seen masks stale
// output after asynchronous reset until the first enabled read, matching the
// original output-register reset without clearing stored memory.
module bmem_single_port #(
    parameter integer DEPTH=196,
    parameter integer ADDR_WIDTH=8
)(input logic clk,rst_n,en,we,input logic [ADDR_WIDTH-1:0] addr,
  input logic [31:0] wdata,output logic [31:0] rdata);
logic [31:0] raw;
logic read_seen;
wire access_en=rst_n && en;
always_ff @(posedge clk or negedge rst_n)
    if(!rst_n) read_seen<=0;
    else if(en && !we) read_seen<=1;
assign rdata=read_seen?raw:32'b0;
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
