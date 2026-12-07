////////////////////////////////////////////////////////////////////////////////
// Module Name : npu_memory_wrapper
// Description : 7개 Vivado BMG IP single-port SRAM bank 통합 및 DMA / GEMM / ARGMAX 접근 MUX
//
// - Banks     : Bank A(196W), Bank B(128W), Weight W0~W3(각 29,280W), Bias(163W)
// - Owner     : 1 = DMA, 2 = GEMM (A/B ping-pong + 4x Weight + Bias), 3 = ARGMAX
////////////////////////////////////////////////////////////////////////////////

module npu_memory_wrapper (
    input  logic                clk,
    input  logic                rst_n,

    // 접근 주체 선택 (1: DMA, 2: GEMM, 3: ARGMAX)
    input  logic        [1:0]   owner,

    // DMA 포트 (전체 7개 bank 접근)
    input  logic                dma_en,
    input  logic                dma_we,
    input  logic        [31:0]  dma_addr,
    input  logic        [31:0]  dma_wdata,
    output logic        [31:0]  dma_rdata,

    // GEMM Activation A/B ping-pong 포트
    input  logic                buf_sel,
    input  logic                in_en,
    input  logic                out_we,
    input  logic        [7:0]   in_addr,
    input  logic        [7:0]   out_addr,
    input  logic        [31:0]  out_data,
    output logic        [31:0]  in_data,

    // GEMM Weight 4-bank 공유 주소 포트
    input  logic                weight_en,
    input  logic        [14:0]  weight_addr,
    output logic        [31:0]  weight_data [0:3],

    // GEMM Bias bank 포트
    input  logic                bias_en,
    input  logic        [7:0]   bias_addr,
    output logic        [31:0]  bias_data,

    // ARGMAX 포트 (Activation A/B 읽기)
    input  logic                arg_bank,
    input  logic                arg_en,
    input  logic        [7:0]   arg_addr,
    output logic        [31:0]  arg_data
);

// 접근 주체 상수 정의
localparam logic [1:0] OWNER_DMA    = 2'd1;
localparam logic [1:0] OWNER_GEMM   = 2'd2;
localparam logic [1:0] OWNER_ARGMAX = 2'd3;

// Bank 인덱스: 0=Bank A, 1=Bank B, 2..5=Weight W0..W3, 6=Bias
logic [6:0]  en;
logic [6:0]  we;
logic [6:0]  bmem_en;
logic [6:0]  read_seen;
logic [14:0] addr       [0:6];
logic [31:0] wdata      [0:6];
logic [31:0] bmem_rdata [0:6];
logic [31:0] rdata      [0:6];
logic [2:0]  dma_bank;

// reset 해제 상태에서만 BMG IP 접근 허용
assign bmem_en = rst_n ? en : 7'd0;

// reset 직후 첫 유효 읽기 전까지 BMG stale 출력 마스킹용 flag
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        read_seen <= 7'd0;
    end else begin
        for (int j = 0; j < 7; j++) begin
            if (en[j] && !we[j])
                read_seen[j] <= 1'b1;
        end
    end
end

for (genvar j = 0; j < 7; j++) begin : g_rdata_mask
    assign rdata[j] = read_seen[j] ? bmem_rdata[j] : 32'd0;
end

// DMA 읽기 요청 시점의 bank 번호 latch (1-cycle 뒤 rdata MUX 선택용)
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        dma_bank <= 3'd0;
    else if (owner == OWNER_DMA && dma_en && !dma_we)
        dma_bank <= dma_addr[19:17];
end

// 각 엔진별 읽기 데이터 라우팅
assign dma_rdata = rdata[dma_bank];
assign in_data   = buf_sel  ? rdata[1] : rdata[0];
assign arg_data  = arg_bank ? rdata[1] : rdata[0];
assign bias_data = rdata[6];

for (genvar j = 0; j < 4; j = j + 1) begin : g_weight_out
    assign weight_data[j] = rdata[j + 2];
end

// Owner별 7개 SRAM bank 제어/주소/쓰기 데이터 MUX
always_comb begin
    en = 7'd0;
    we = 7'd0;
    for (integer j = 0; j < 7; j = j + 1) begin
        addr[j]  = 15'd0;
        wdata[j] = 32'd0;
    end

    case (owner)
        // DMA: dma_addr[19:17]로 대상 bank 선택
        OWNER_DMA: begin
            for (integer j = 0; j < 7; j = j + 1) begin
                if (dma_addr[19:17] == j[2:0]) begin
                    en[j]    = dma_en;
                    we[j]    = dma_we;
                    addr[j]  = dma_addr[16:2];
                    wdata[j] = dma_wdata;
                end
            end
        end

        // GEMM: buf_sel=0 -> A read / B write, buf_sel=1 -> B read / A write
        OWNER_GEMM: begin
            en[0]    = buf_sel ? out_we : in_en;
            we[0]    = buf_sel && out_we;
            en[1]    = buf_sel ? in_en : out_we;
            we[1]    = !buf_sel && out_we;
            addr[0]  = {7'b0, buf_sel ? out_addr : in_addr};
            addr[1]  = {7'b0, buf_sel ? in_addr  : out_addr};
            wdata[0] = out_data;
            wdata[1] = out_data;

            for (integer j = 2; j < 6; j = j + 1) begin
                en[j]   = weight_en;
                addr[j] = weight_addr;
            end

            en[6]   = bias_en;
            addr[6] = {7'b0, bias_addr};
        end

        // ARGMAX: arg_bank로 지정된 Activation buffer 읽기
        OWNER_ARGMAX: begin
            en[0]   = arg_en && !arg_bank;
            en[1]   = arg_en && arg_bank;
            addr[0] = {7'b0, arg_addr};
            addr[1] = {7'b0, arg_addr};
        end

        // IDLE (owner == 2'd0): 모든 bank 비활성 (상단 기본값 유지)
        default: begin end
    endcase
end

// Activation Buffer A (196 Words) / B (128 Words)
bmem_196 u_a (
    .clka(clk),
    .ena(bmem_en[0]),
    .wea(we[0]),
    .addra(addr[0][7:0]),
    .dina(wdata[0]),
    .douta(bmem_rdata[0])
);

bmem_128 u_b (
    .clka(clk),
    .ena(bmem_en[1]),
    .wea(we[1]),
    .addra(addr[1][6:0]),
    .dina(wdata[1]),
    .douta(bmem_rdata[1])
);

// Weight Bank W0~W3 (각 29,280 Words, 4-bank 병렬 읽기)
for (genvar j = 2; j < 6; j++) begin : g_w
    bmem_29280 u_w (
        .clka(clk),
        .ena(bmem_en[j]),
        .wea(we[j]),
        .addra(addr[j]),
        .dina(wdata[j]),
        .douta(bmem_rdata[j])
    );
end

// Bias Bank (163 Words)
bmem_163 u_bias (
    .clka(clk),
    .ena(bmem_en[6]),
    .wea(we[6]),
    .addra(addr[6][7:0]),
    .dina(wdata[6]),
    .douta(bmem_rdata[6])
);

endmodule
