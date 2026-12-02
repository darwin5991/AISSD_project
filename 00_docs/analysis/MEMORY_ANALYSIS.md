# Memory 분석

## 실제 logical capacity

| Bank | width × depth | 주소 bit | bytes | 역할 |
|---|---:|---:|---:|---|
| A | 32 × 196 | 8 | 784 | 최초 input, FC2 output / FC3 input |
| B | 32 × 128 | 7 | 512 | FC1 output / FC2 input, FC3 output |
| W0–W3 각각 | 32 × 29280 | 15 | 117120 | lane별 output row, 연속 input 4개/word |
| Bias | 32 × 163 | 8 | 652 | output group당 signed INT8 ×4 |
| 합계 | 117607 words | — | 470428 (459.402 KiB) | 7 single-port banks |

- 근거: `04_rtl/memory/npu_memory_wrapper.sv`, `single_port_bram.sv`.
- 물리 BRAM allocation은 M5/M6 실제 utilization으로 별도 기록; logical bytes를 BRAM 사용량으로 대체하지 않음.
- 기존 메모리: inferred block RAM / W ram_decomp=area. `reg` 배열 문법이 FF 구현을 의미하지 않음.
- 동기 read 1 clock; en=0 / write 중 rdata 유지; reset은 rdata만 0, 저장 내용 미초기화.
- BMEM 목표: 동일 bank 크기/enable, NO_CHANGE write, primitive output register 없음; async reset 관측 호환은 adapter로 검증.

## 실제 GEMM 접근 이벤트 및 traffic

| Layer | Input read words | W read words/bank | W 합계 bytes | Input read bytes | Bias read words | Output write words | 내부 합계 bytes |
|---|---:|---:|---:|---:|---:|---:|---:|
| FC1 | 25088 | 25088 | 401408 | 100352 | 128 | 128 | 502784 |
| FC2 | 4096 | 4096 | 65536 | 16384 | 32 | 32 | 82176 |
| FC3 | 96 | 96 | 1536 | 384 | 3 | 3 | 1944 |
| 합계 | 29280 | 29280 | 468480 | 117120 | 163 | 163 | 586904 |

- 실제 counts: `cycle_analysis.json` read_issue/bias_load/output_writes; 각 W bank read_en은 input read_en과 동일.
- bias read는 bias_en (group first read) G회, bias load와 시점 구분.
- input word 32b + W 4×32b = 160b/clk = 20 B/clk (operand peak 2 GB/s @100MHz).
- Input 4개를 4 lane에 broadcast: SRAM 추가 read 없이 16 multiplier 공급.
- Psum stationary: 4×INT32 accumulator 내부 유지, 매 MAC마다 SRAM partial sum 왕복 없음.
- Input vector는 output group마다 다시 읽음; W SRAM도 이미지마다 다시 읽음. 외부 weight residency와 내부 weight reuse 구분.
- 외부 model bytes: W 468480 + Bias 652 = 469132. Image 784; validation output STORE 652; ARGMAX SW 4 (Tester interface).
- layerwise: W0–W3/Bias 15 LOAD; resident: 5 LOAD; byte 총량 동일, engine overhead 차이 20 cycles.

## Packing 및 실행 순서

- signed bytes b0..b3 → `(b3&255)<<24 | (b2&255)<<16 | (b1&255)<<8 | (b0&255)`.
- W bank j word `g*Q+i` = `W[4g+j,4i:4i+4]`; output row가 bank/lane 결정.
- Bias word g = output rows 4g..4g+3. FC3 rows 10/11 W/Bias=0; physical output 12 bytes 검증.
- Resident W word bases FC1=0, FC2=25088, FC3=29184; Bias bases=0/128/160.
- Layerwise: 외부 DMEM 동일 layer slice source → 내부 W/Bias offset 0으로 재적재.
- Input 최초 A → FC1 B → FC2 A → FC3 B → ARGMAX. FC2/3 input Golden HEX는 설명용; LOAD에 사용하지 않음.

## 검증된 지원 범위 / 제약

- M=1; K≥8, 4의 배수; CSR K 10b (≤1020), 실제 A≤784/B≤512 및 offset 고려.
- N=1..512; G=ceil(N/4)≤128; output opposite A/B, padded output capacity 확인.
- W `base+GQ≤29280`, Bias `base+G≤163`; DMA aligned positive multiple-of-4 / single actual bank 범위 software 검증.
- ARGMAX aligned A/B, 1..10 element, signed first maximum; 실제 10-element는 3 read +10 compare.
- N tiling/layerwise mapping은 현재 자원 재사용 가능성; 추가 모델/Convolution/N tiling 실험 이번 실행 없음.
- K tiling 누산 continuation ISA/제어 없음; 기존 한 번 GEMM 후 INT8 postprocess 때문에 단순 분할 합산 불가.
- 메모리 에너지 절감은 미측정; power는 최종 routed vectorless 추정만.
