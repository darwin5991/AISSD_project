# Architecture 분석

- 최종 합성 경계/실제 bit width: [INTERFACE](<INTERFACE.md>).
- Direct core: DMA + GEMM Controller + ARGMAX + Memory Wrapper + unpack ×6 + MAC Array + Accumulator/Postprocess.
- 외부 Tester: IMEM/DMEM test models, 24 ISA, 8×32 GPR, 10 CSR, nine-state IC, timer; 합성 source list에서 제외.
- 명령 1개 in flight, owner 0/1/2/3, blocking 순차 실행; arbitration FSM 추가 없음.
- 4×4 GEMV: input 4개 broadcast, 각 lane가 output 하나 담당, output stationary 4×INT32.
- 한 group 내 Q=K/4 contiguous issue, group 간 read 공백 1회. MAC/accumulator pipeline 및 signed packing 유지.
- 7 SRAM: A/B ping-pong, W bank ×4, Bias. Logical capacity / traffic은 [MEMORY](<MEMORY_ANALYSIS.md>).

| 강점 (검증 근거) | 제약 (근거) |
|---|---|
| FC1 99.4687%, FC2 99.0808% useful MAC utilization | FC3 10→12 lane padding 및 group/drain overhead |
| operand 20 B/clk로 16 MAC/clk 공급 | weight BRAM 지배, A/B activation 비대칭/작은 용량 |
| full model SRAM residency, 이미지 간 W 외부 재전송 불필요 | resident 불가 모델은 4 B/clk 외부 DMA 병목 |
| 중간 activation A/B 유지, 불필요한 host roundtrip 없음 | DMA/compute 순차, FIFO/overlap 없음 |
| dimension/base/quantization configurable | M=1, K alignment/capacity, K tiling continuation 없음 |

## 참고 회로도 대조

- 제공 회로도 p1–3 제안된 분리 → 실제 구현 완료 (npu_top은 simulation adapter).
- p4–11 memory/MAC/accumulator width, signed extension, accumulator 및 result register 경로와 실제 RTL 일치.
- p15 ARGMAX 13 cycles; p18 DMA N+2; p21 R+1/5/6; p22 FC2 4134는 현재 event/PERF_COUNT로 재확인.
- 중간발표 old mlp_top/control LUT 그림은 최종 구조와 상이; 최종 architecture 그림에 IC를 core 안에 넣지 않음.
- 합성 flatten rebuilt가 일부 hierarchy를 재구성할 수 있음; schematic 가독성 때문에 최종 구현 설정 변경하지 않음.

## 추가 검토(선택) — 계획만

- N tiling / 다른 MLP shape: software capacity/packing 검증 후 동일 reference compare 계획; 이번 실행 제외.
- im2col/Toeplitz: A/B K capacity, 펼친 입력 traffic와 DMA cycle 증가 비교 계획; 이번 실행 제외.
- Batch / weight reuse / DMA overlap / double buffering / configurable accumulator: 향후 구조 변경안; 구현·실험 없음.
