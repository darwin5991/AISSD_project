# Roofline — 추가 검토(선택), 이론 상한

- 실제 core clock 100 MHz, 16 MAC/clk, 1 MAC=2 OP → compute peak 3.2 GOPS.
- Roofline은 overlap 가능한 이상적 상한; 현재 순차 DMA/compute 실제 latency는 [Cycle 분석](<CYCLE_ANALYSIS.md>).

| 계층/실행 | bytes 기준 | BW | ridge (OP/B) | useful AI (OP/B) | 해석 |
|---|---:|---:|---:|---:|---|
| Internal operand read | (25088+4096+96)×20=585600 | 2 GB/s | 1.6 | 936448/585600=1.5991257 | padding 외 거의 peak 공급 |
| Internal 전체 SRAM | 586904 (bias/output 포함) | bank별 분리 | 단일 aggregate BW 부적절 | 1.5955724 | bias/write는 독립 bank/path, operand BW와 별개 |
| External cold resident | 469132 model+784 image+4 index=469920 | 0.4 GB/s | 8 | 1.992952 | cold load 지배 |
| External cold layerwise | 같은 469920 | 0.4 GB/s | 8 | 1.992952 | byte 동일, DMA command overhead 증가 |
| External warm resident | 784 image+4 index=788 | 0.4 GB/s | 8 | 1188.385787 | compute 지배 가능; 실제는 순차 합산 |

- External index SW는 Tester/외부 DMEM interface transaction; core ARGMAX는 4b result 출력만.
- Golden validation STORE 추가 652B 및 timer SW는 위 추론 traffic에서 제외.
- resident warm: 엔진 input198+GEMM29461+ARGMAX13=29672 cycles, 296.72 µs. IC/CSR/SW overhead 미포함.
- 모든 레이어 useful MAC 합=468224, issued MAC 합=468480; FC3 padding 256 MAC 차이.
- SRAM 2 GB/s는 20 B/clk operand ceiling, DMA 400 MB/s는 burst steady state; 작은 DMA command의 실제 BW는 N+2로 감소.
- Batch 4 / double buffering 효과는 추가 이론 검토 대상만; 이번 작업에서 RTL/연산 실험하지 않음.
