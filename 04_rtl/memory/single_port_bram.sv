////////////////////////////////////////////////////////////////////////////////
// Module Name : single_port_bram
// Description : Single-port synchronous SRAM (1-cycle read latency)
//
// - Build     : USE_BMEM 정의 시 BMG IP(bmem_single_port) 사용, 미정의 시 inferred BRAM 사용
// - Reset     : rdata 출력 레지스터만 0 초기화 (메모리 저장 데이터는 유지)
////////////////////////////////////////////////////////////////////////////////

module single_port_bram #(
    parameter integer WIDTH = 32,
    parameter integer DEPTH = 196,
    parameter integer ADDR_WIDTH = 8,
    parameter RAM_DECOMP = "auto"
) (
    input  logic                clk,
    input  logic                rst_n,

    input  logic                en,
    input  logic                we,
    input  logic        [ADDR_WIDTH-1:0] addr,
    input  logic        [WIDTH-1:0] wdata,

    output logic        [WIDTH-1:0] rdata
);

`ifdef USE_BMEM
// BMG IP 기반 single-port SRAM 인스턴스
bmem_single_port #(
    .DEPTH(DEPTH),
    .ADDR_WIDTH(ADDR_WIDTH)
) u_bmem (
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .we(we),
    .addr(addr),
    .wdata(wdata),
    .rdata(rdata)
);
`else
// Inferred BRAM 배열
(* ram_style = "block", ram_decomp = RAM_DECOMP *)
logic [WIDTH-1:0] memory [0:DEPTH-1];

// 동기 쓰기 (reset 중 접근 차단, 저장 데이터는 유지)
always_ff @(posedge clk) begin
    if (rst_n && en && we)
        memory[addr] <= wdata;
end

// 동기 읽기 (1-cycle latency, 쓰기/비활성 시 기존 rdata 유지)
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        rdata <= '0;
    else if (en && !we)
        rdata <= memory[addr];
end

`endif
endmodule
