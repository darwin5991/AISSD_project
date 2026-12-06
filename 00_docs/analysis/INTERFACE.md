# Accelerator / Tester 인터페이스

- 합성: `04_rtl/accelerator_top.sv`; direct children DMA, GEMM, ARGMAX, Memory Wrapper, unpack ×6, MAC, Accumulator/Postprocess
- Tester: `05_tb/npu/npu_tester.sv`; 기존 IC (ISA/CSR/GPR/timer), scalar/DMA DMEM mux
- `04_rtl/npu_top.sv`: 기존 시뮬레이션 포트 호환 adapter, **합성 제외**
- 기존 owner 선택 유지; 새 중재기/FSM 없음. 명령 한 개만 실행.
- 기존 ISA/CSR 모듈 파일은 원래 위치 보존; 최종 synthesis source list에서는 전부 제외.

| 방향 (core 기준) | 신호 | bit | 의미 |
|---|---|---:|---|
| IN | clk, rst_n | 1 each | 100 MHz, active-low async reset |
| IN | owner | 2 | 0 idle, 1 DMA, 2 GEMM, 3 ARGMAX |
| IN | dma_start, dma_store | 1 each | single pulse, direction |
| IN | dma_src, dma_dst, dma_len | 32 each | byte address / byte length |
| OUT | dma_active, dma_done | 1 each | timer activity / completion |
| IN | gemm_start | 1 | single pulse |
| IN | src0, src1, dst, bias | 32 each | A/B, W0, opposite A/B, Bias bases |
| IN | dim / cfg | 21 / 12 | packed dimension / quantization |
| OUT | gemm_active, gemm_done | 1 each | timer activity / completion |
| IN | arg_start / arg_src / arg_len | 1 / 32 / 4 | ARGMAX command |
| OUT | arg_done / arg_result | 1 / 4 | completion / first signed maximum index |
| OUT | dmem_en, dmem_we | 1 each | DMA-only external request |
| OUT | dmem_addr, dmem_wdata | 32 each | DMA byte address / write data |
| IN | dmem_rdata | 32 | fixed one-clock synchronous response |

- No ready/valid, variable latency, hardware bounds checking, prefetch or extra stage.
- start accepted S; DMA final write E=S+N+2; GEMM final write Rlast+6; Tester observes done following edge.
- Input SRAM one read per edge, output opposite A/B; signed little-endian packing unchanged.
