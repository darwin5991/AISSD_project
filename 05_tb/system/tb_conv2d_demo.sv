`timescale 1ns/1ps
////////////////////////////////////////////////////////////////////////////////
// Testbench : tb_conv2d_demo
// Purpose   : Vivado GUI에서 바로 실행 가능한 Conv2D 검증 테스트벤치 (plusarg 불필요)
//             - USE_IM2COL = 0 : 방식 A (Toeplitz, 100% On-Chip, 1 EXEC GEMM)
//             - USE_IM2COL = 1 : 방식 B (im2col + 6 Tiles, 144 EXEC GEMM)
//             - 매 LOAD / STORE / EXEC GEMM / TSTOP 마다 Vivado 콘솔에 실측 사이클 출력
//             - 완료 후 실제 DMEM 출력 영역을 output_dmem.hex 로 자동 저장
////////////////////////////////////////////////////////////////////////////////

module tb_conv2d_demo #(
    parameter bit    USE_IM2COL   = 1'b0, // 0: Toeplitz (방식 A), 1: im2col (방식 B)
    parameter bit    VERBOSE_EXEC = 1'b0, // 0: im2col 타일당 1줄 묶음 출력(추천), 1: 144회 개별 출력
    parameter string REPO_ROOT    = "D:/Data/Local/Desktop/programing/AISSD/project"
);

localparam string SCENARIO   = USE_IM2COL ? "conv2d_im2col" : "conv2d_toeplitz";
localparam int    IMEM_WORDS = USE_IM2COL ? 281 : 107;
localparam int    DMEM_WORDS = USE_IM2COL ? 2920 : 86391;
localparam [31:0] RES_BASE   = USE_IM2COL ? 32'h1000_2B40 : 32'h1005_440C;
localparam int    CONV_WORDS = USE_IM2COL ? 144 : 108; // Conv1 출력 word 수 (im2col: 144, Toeplitz: 108)
localparam int    OUT_WORDS  = CONV_WORDS + 4;         // Conv1 + FC1(3w) + ARGMAX(1w) = 총 148w / 112w
localparam int    RES_IDX    = (RES_BASE - 32'h1000_0000) >> 2;

logic        clk = 1'b0;
logic        rst_n = 1'b0;
logic        start = 1'b0;
logic        busy, done;
logic        imem_en, dmem_en, dmem_we;
logic [31:0] imem_addr, imem_rdata;
logic [31:0] dmem_addr, dmem_wdata, dmem_rdata;

always #5 clk = ~clk; // 100 MHz

// Unmodified NPU Top (npu_tester + accelerator_top)
npu_top dut (
    .clk        (clk),
    .rst_n      (rst_n),
    .start      (start),
    .busy       (busy),
    .done       (done),
    .imem_en    (imem_en),
    .imem_addr  (imem_addr),
    .imem_rdata (imem_rdata),
    .dmem_en    (dmem_en),
    .dmem_we    (dmem_we),
    .dmem_addr  (dmem_addr),
    .dmem_wdata (dmem_wdata),
    .dmem_rdata (dmem_rdata)
);

// -----------------------------------------------------------------------------
// External IMEM / DMEM (1-cycle sync read, Vivado GUI 즉시 실행용 내장 모델)
// -----------------------------------------------------------------------------
logic [31:0] imem_mem [0:16383];
logic [31:0] dmem_mem [0:131071];

always @(posedge clk) begin
    if (imem_en)
        imem_rdata <= imem_mem[imem_addr[15:2]];
end

always @(posedge clk) begin
    if (dmem_en) begin
        if (dmem_we)
            dmem_mem[(dmem_addr - 32'h1000_0000) >> 2] <= dmem_wdata;
        else
            dmem_rdata <= dmem_mem[(dmem_addr - 32'h1000_0000) >> 2];
    end
end

// -----------------------------------------------------------------------------
// Human-readable Address Decoder for Vivado Console
// -----------------------------------------------------------------------------
function automatic string addr_name(input logic [31:0] addr);
    logic [16:0] off;
    off = addr[16:0];
    if (addr[31:28] == 4'h8) begin
        case (addr[19:17])
            3'd0: return (off == 0) ? "Buffer A (Input)"  : $sformatf("Buffer A[+%0d]", off);
            3'd1: return (off == 0) ? "Buffer B (Output)" : $sformatf("Buffer B[+%0d]", off);
            3'd2: return "Weight Bank 0";
            3'd3: return "Weight Bank 1";
            3'd4: return "Weight Bank 2";
            3'd5: return "Weight Bank 3";
            3'd6: return "Bias Bank";
            default: return $sformatf("SRAM(0x%08h)", addr);
        endcase
    end else if (addr[31:28] == 4'h1) begin
        if (addr >= RES_BASE)
            return "DMEM (Output)";
        else
            return "DMEM";
    end else begin
        return $sformatf("0x%08h", addr);
    end
endfunction

// -----------------------------------------------------------------------------
// Real-time Operation & PERF_COUNT Console Monitor
// -----------------------------------------------------------------------------
integer total_cycles  = 0;
integer dma_op_cnt    = 0;
integer exec_op_cnt   = 0;
integer tile_cnt      = 0;
integer tile_exec_cnt = 0;
integer tile_exec_cyc = 0;
logic [16:0] tile_last_src0_off = 17'd0;
logic [16:0] tile_last_dst_off  = 17'd0;

bit        in_dma = 1'b0;
bit        latched_dma_store;
logic [31:0] latched_dma_src, latched_dma_dst, latched_dma_len;
integer    dma_cyc = 0;

bit        in_gemm = 1'b0;
logic [31:0] latched_src0, latched_dst;
logic [9:0]  latched_k, latched_n;
integer    gemm_cyc = 0;

bit        in_arg = 1'b0;
logic [31:0] latched_arg_src;
logic [3:0]  latched_arg_len;
integer    arg_cyc = 0;

always @(posedge clk) begin
    if (!rst_n) begin
        total_cycles  <= 0;
        in_dma        <= 1'b0;
        in_gemm       <= 1'b0;
        in_arg        <= 1'b0;
        dma_cyc       <= 0;
        gemm_cyc      <= 0;
        arg_cyc       <= 0;
        tile_cnt      <= 0;
        tile_exec_cnt <= 0;
        tile_exec_cyc <= 0;
    end else begin
        total_cycles <= total_cycles + 1;
        if (total_cycles > 2_000_000)
            $fatal(1, "[ERROR] Watchdog timeout at cycle %0d", total_cycles);

        // 1. DMA LOAD / STORE Monitor (counts exact dma_active cycles == PERF_COUNT)
        if (dut.dma_start) begin
            // im2col: 타일 Input LOAD vs FC1 재적재 구분선 출력
            if (USE_IM2COL && !dut.dma_store && (dut.dma_dst == 32'h8000_0000)) begin
                if (dut.dma_src < RES_BASE) begin
                    tile_cnt <= tile_cnt + 1;
                    $display("  --- Tile %0d (%0d px) ---", tile_cnt + 1, dut.dma_len / 28);
                end else begin
                    $display("  --- FC1 + ARGMAX ---");
                end
            end
            // im2col: 타일 STORE 시작 직전에 해당 타일의 EXEC 묶음 1줄 출력
            if (USE_IM2COL && dut.dma_store && !VERBOSE_EXEC && (tile_exec_cnt > 0)) begin
                $display("  [EXEC GEMM x%2d]  Buffer A (Input)  -> Buffer B (Output) (K=%2d, N=%1d) | %6d clk",
                         tile_exec_cnt, latched_k, latched_n, tile_exec_cyc);
                tile_exec_cnt <= 0;
                tile_exec_cyc <= 0;
            end
            in_dma            <= 1'b1;
            latched_dma_store <= dut.dma_store;
            latched_dma_src   <= dut.dma_src;
            latched_dma_dst   <= dut.dma_dst;
            latched_dma_len   <= dut.dma_len;
            dma_cyc           <= 0;
        end else if (in_dma) begin
            if (dut.dma_done) begin
                dma_op_cnt <= dma_op_cnt + 1;
                $display("  [DMA %-5s #%02d] %-17s -> %-17s (%6d B) | %6d clk",
                         latched_dma_store ? "STORE" : "LOAD",
                         dma_op_cnt + 1,
                         addr_name(latched_dma_src), addr_name(latched_dma_dst), latched_dma_len,
                         dma_cyc);
                in_dma  <= 1'b0;
                dma_cyc <= 0;
            end else if (dut.dma_active) begin
                dma_cyc <= dma_cyc + 1;
            end
        end

        // 2. EXEC GEMM Monitor (counts exact gemm_active cycles == PERF_COUNT)
        if (dut.gemm_start) begin
            in_gemm      <= 1'b1;
            latched_src0 <= dut.src0;
            latched_dst  <= dut.dst;
            latched_k    <= dut.dim[9:0];
            latched_n    <= dut.dim[19:10];
            gemm_cyc     <= 0;
        end else if (in_gemm) begin
            if (dut.gemm_done) begin
                exec_op_cnt <= exec_op_cnt + 1;
                if (!USE_IM2COL || VERBOSE_EXEC || (latched_n == 10'd10)) begin
                    $display("  [EXEC GEMM #%03d] %-17s -> %-17s | K=%3d, N=%3d | %6d clk",
                             exec_op_cnt + 1,
                             addr_name(latched_src0), addr_name(latched_dst), latched_k, latched_n,
                             gemm_cyc);
                end else begin
                    tile_exec_cnt      <= tile_exec_cnt + 1;
                    tile_exec_cyc      <= tile_exec_cyc + gemm_cyc;
                    tile_last_src0_off <= latched_src0[16:0];
                    tile_last_dst_off  <= latched_dst[16:0];
                end
                in_gemm  <= 1'b0;
                gemm_cyc <= 0;
            end else if (dut.gemm_active) begin
                gemm_cyc <= gemm_cyc + 1;
            end
        end

        // 3. EXEC ARGMAX Monitor
        if (dut.arg_start) begin
            in_arg          <= 1'b1;
            latched_arg_src <= dut.arg_src;
            latched_arg_len <= dut.arg_len;
            arg_cyc         <= 0;
        end else if (in_arg) begin
            if (dut.arg_done) begin
                $display("  [EXEC ARGMAX   ] %-17s (len=%2d) -> Pred Class = %0d | %6d clk",
                         addr_name(latched_arg_src), latched_arg_len, dut.arg_result, arg_cyc);
                in_arg  <= 1'b0;
                arg_cyc <= 0;
            end else begin
                arg_cyc <= arg_cyc + 1;
            end
        end
    end
end

// -----------------------------------------------------------------------------
// Main Stimulus & Output Hex Dump
// -----------------------------------------------------------------------------
string imem_path, dmem_path, out_path;
integer fd, i;
logic [31:0] c_wload, c_inload, c_exec, c_store;

initial begin
    imem_path = {REPO_ROOT, "/02_data/scenarios/", SCENARIO, "/imem.hex"};
    dmem_path = {REPO_ROOT, "/02_data/scenarios/", SCENARIO, "/dmem.hex"};
    out_path  = {REPO_ROOT, "/02_data/scenarios/", SCENARIO, "/output_dmem.hex"};

    for (i = 0; i < 16384; i = i + 1)  imem_mem[i] = 32'd0;
    for (i = 0; i < 131072; i = i + 1) dmem_mem[i] = 32'd0;
    imem_rdata = 32'd0;
    dmem_rdata = 32'd0;

    $display("========================================================================");

    $display("   IMEM : %s (%0d words)", imem_path, IMEM_WORDS);
    $display("   DMEM : %s (%0d words)", dmem_path, DMEM_WORDS);
    $display("========================================================================");

    $readmemh(imem_path, imem_mem, 0, IMEM_WORDS - 1);
    $readmemh(dmem_path, dmem_mem, 0, DMEM_WORDS - 1);

    $display(" Conv2D Unmodified-RTL Verification : %s", SCENARIO);
    repeat (4) @(negedge clk);
    rst_n = 1'b1;
    @(negedge clk);
    start = 1'b1;
    @(negedge clk);
    start = 1'b0;

    wait (done);
    @(negedge clk);

    // Read 4 hardware-measured PERF_COUNT values stored in DMEM
    c_wload  = dmem_mem[RES_IDX + 0];
    c_inload = dmem_mem[RES_IDX + 1];
    c_exec   = dmem_mem[RES_IDX + 2];
    c_store  = dmem_mem[RES_IDX + 3];

    // Dump Conv1 + FC1(3 words) + ARGMAX(1 word) from DMEM to hex file
    fd = $fopen(out_path, "w");
    if (fd == 0) $fatal(1, "[ERROR] Cannot open output file: %s", out_path);
    for (i = 0; i < OUT_WORDS; i = i + 1) begin
        $fdisplay(fd, "%08x", dmem_mem[RES_IDX + 4 + i]);
    end
    $fclose(fd);

    $display("========================================================================");
    $display(" [SUMMARY] Weight+Bias LOAD (once) : %7d clk", c_wload);
    $display("           Per-Image               : %7d clk  (Input %0d + EXEC %0d + STORE %0d + ARGMAX 13)",
             c_inload + c_exec + c_store + 13, c_inload, c_exec, c_store);
    $display("           Total (with Weights)    : %7d clk", c_wload + c_inload + c_exec + c_store + 13);
    $display("           Final ARGMAX Prediction : Class %0d", dmem_mem[RES_IDX + 4 + CONV_WORDS + 3]);
    $display("           Output Hex Dumped       : %0d words (Conv1 %0d + FC1 3 + ARGMAX 1)", OUT_WORDS, CONV_WORDS);
    $display("========================================================================");
    $finish;
end

endmodule
