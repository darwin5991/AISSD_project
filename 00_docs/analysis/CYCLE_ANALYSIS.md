# Cycle 분석: 실제 RTL 이벤트 / PERF_COUNT
- 100 MHz (10 ns); 1 MAC = 2 OP. 엔진 start 수락 S 제외, 최종 write E 포함; cycle = E−S.
- CSV는 posedge 직전 신호 샘플. done=1 관측은 E+1; E=done 관측−1. time_ns 열의 `$time %t` 값은 ps 단위이므로 /1000하여 ns 변환.
- 근거: `04_rtl/controller/gemm_controller.sv` read_en/last_input/next_bias 및 delay_line 1/5/6; `mac_array` valid 3단, accumulator는 유효 psum을 다음 edge에 소비.
- 외부 PERF_COUNT 값과 event E−S 전부 일치. 기능 결과는 외부 DMEM Golden/Python으로 별도 검증.

## GEMM 배타적 issue 기준 partition

| Layer | K/N | 유효 MAC | issue MAC | 이상 최소 | padded issue | PREP | 그룹 공백 | tail | 실측 | 유효 활용률 | 물리 발행률 | GOPS |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| fc1 | 784/512 | 401408 | 401408 | 25088 | 25088 | 1 | 127 | 6 | 25222 | 99.4687% | 99.4687% | 3.1830 |
| fc2 | 512/128 | 65536 | 65536 | 4096 | 4096 | 1 | 31 | 6 | 4134 | 99.0808% | 99.0808% | 3.1706 |
| fc3 | 128/10 | 1280 | 1536 | 80 | 96 | 1 | 2 | 6 | 105 | 76.1905% | 91.4286% | 2.4381 |

- G=ceil(N/4), Q=K/4; E−S = PREP 1 + GQ issue + (G−1) read 공백 + tail 6 = GQ+G+6; residual=0.
- 첫 read=S+2; last read=S+GQ+G; 마지막 output write=last read+6.
- R read → R+1 MAC 입력 → R+3 뒤 psum valid → R+4 accumulator 소비 → last R+5 result capture/next bias → last R+6 output write.
- MAC/accumulation/result write는 issue와 중첩: 별도 cycle로 중복 합산하지 않음.
- 그룹 사이 read 공백은 G−1개; bias load는 G개. 최초 bias load는 첫 MAC 입력과 겹침. `bias마다 추가 1-cycle stall` 주장은 부정확.
- 후속 bias load=이전 그룹 last read+5; 이 edge의 psum_valid=0. 모든 layer bias/psum 겹침=0. 첫/마지막/연속 그룹 경계 이벤트를 직접 확인.
- FC3: useful ideal 80 vs padded issue 96, padding 환산 16 cycle; 실제 stall로 부르지 않음. 실제 nonissue는 1+2+6=9 cycle.

## DMA 측정

- 고정 32-bit/edge; N words read S+1..S+N, capture R+1, write R+2, E=S+N+2. 정상 양방향 N+2, command별 overhead 2.
| 명령 | bytes | 최소 cycles | 실측 | overhead | MB/s |
|---|---:|---:|---:|---:|---:|
| input_load | 784 | 196 | 198 | 2 | 395.960 |
| fc1_W0_load | 100352 | 25088 | 25090 | 2 | 399.968 |
| fc1_W1_load | 100352 | 25088 | 25090 | 2 | 399.968 |
| fc1_W2_load | 100352 | 25088 | 25090 | 2 | 399.968 |
| fc1_W3_load | 100352 | 25088 | 25090 | 2 | 399.968 |
| fc1_Bias_load | 512 | 128 | 130 | 2 | 393.846 |
| fc1_validation_store | 512 | 128 | 130 | 2 | 393.846 |
| fc2_W0_load | 16384 | 4096 | 4098 | 2 | 399.805 |
| fc2_W1_load | 16384 | 4096 | 4098 | 2 | 399.805 |
| fc2_W2_load | 16384 | 4096 | 4098 | 2 | 399.805 |
| fc2_W3_load | 16384 | 4096 | 4098 | 2 | 399.805 |
| fc2_Bias_load | 128 | 32 | 34 | 2 | 376.471 |
| fc2_validation_store | 128 | 32 | 34 | 2 | 376.471 |
| fc3_W0_load | 384 | 96 | 98 | 2 | 391.837 |
| fc3_W1_load | 384 | 96 | 98 | 2 | 391.837 |
| fc3_W2_load | 384 | 96 | 98 | 2 | 391.837 |
| fc3_W3_load | 384 | 96 | 98 | 2 | 391.837 |
| fc3_Bias_load | 12 | 3 | 5 | 2 | 240.000 |
| fc3_validation_store | 12 | 3 | 5 | 2 | 240.000 |

## 전체 프로그램 및 측정 구간

- ARGMAX: 3 word read + 10 byte compare = 13 cycles; PERF timer 제외.
- 아래 프로그램은 Golden 검증 STORE 3개와 명령별 timer 기록 포함. 순수 추론 latency로 오인 금지.
| 스케줄 | Start→END | engine 합 (ARGMAX 포함) | 비엔진 (scalar/CSR/timer/IC) | 검증 STORE | 순수 엔진 합 (검증 STORE 제외) |
|---|---:|---:|---:|---:|---:|
| layerwise 검증/계측 | 148593 | 147154 | 1439 | 169 | 146985 |
| resident 검증/계측 | 148013 | 147134 | 879 | 169 | 146965 |
| layerwise 순수 추론 | 147676 | 146985 | 691 | 0 | 146985 |
| resident 순수 추론 | 147406 | 146965 | 441 | 0 | 146965 |
- 위 순수 엔진 합에는 모델 LOAD 포함; resident warm input+GEMM+ARGMAX 엔진 합=198+29461+13=29672 cycle.
- 순수 추론 프로그램은 validation STORE/TSTART/TSTOP/CSRR/timer SW 제거, ARGMAX SW만 수행. 별도 실제 실행/ARGMAX 비교 통과.
- 순수 cold E2E: layerwise147676 cycle=1.47676 ms (engine146985+control691), resident147406=1.47406 ms (engine146965+control441). 검증/계측 추가 overhead 각각917/607 cycle.
- resident 모델 적재 이후 관측 구간: input LOAD 수락→ARGMAX 마지막 비교29915 cycle, →END29928 cycle. 별도 warm reset 실행이 아닌 실제 cold 프로그램 내 segment.
- layer-wise는 동일 총 파라미터 bytes를 15 DMA로 전송, resident는 5 DMA. 같은 1장 cold 실행에서 명령 overhead 차이 20 engine cycle.

## 파형 / 원시 수치

- `07_runs/npu/final_layerwise_20261203_074932_230104`: logs/events.csv, logs/wave.wdb, wave.wcfg, wave.vcd, cycle_analysis.json, gemm_analysis.csv, dma_analysis.csv; source `a5539437b0ba87918e8bf62513b3106f4407012e`.
- `07_runs/npu/final_resident_20261203_075031_dccd5f`: logs/events.csv, logs/wave.wdb, wave.wcfg, wave.vcd, cycle_analysis.json, gemm_analysis.csv, dma_analysis.csv; source `a5539437b0ba87918e8bf62513b3106f4407012e`.
- `07_runs/npu/final_layerwise_inference_20261203_075220_c38a9c`: logs/events.csv, logs/wave.wdb, wave.wcfg, wave.vcd, cycle_analysis.json, gemm_analysis.csv, dma_analysis.csv; source `a5539437b0ba87918e8bf62513b3106f4407012e`.
- `07_runs/npu/final_resident_inference_20261203_075442_624e23`: logs/events.csv, logs/wave.wdb, wave.wcfg, wave.vcd, cycle_analysis.json, gemm_analysis.csv, dma_analysis.csv; source `a5539437b0ba87918e8bf62513b3106f4407012e`.
