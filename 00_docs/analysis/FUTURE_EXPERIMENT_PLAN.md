# 추가 검토(선택) — 실행하지 않은 향후 실험 계획

- 이번 실행 대상 아님; 추가 RTL/operator/다른 모델·Convolution 추론 실행 없음.
- 별도 승인 후 동일 최종 RTL 유지 가능한 software mapping부터 검토.

| 후보 | 검증 계획 | 예상 제약 / 비교 지표 |
|---|---|---|
| 다른 MLP shape | 독립 integer reference, fixed sample, 동일 assembler→external DMEM compare | M1, K≥8/4정렬, A784/B512, GQ≤29280, BiasG≤163; padded MAC/cycle/traffic |
| 여러 이미지 layerwise | 기존 sample0/1부터 ordered streaming, 모든 layer bit-exact | weight image별 reload vs resident byte/command overhead; dataset Accuracy와 별개 |
| N tiling | output group별 W/Bias slice, output offset, concat 후 reference compare | opposite A/B output capacity, output 유지/overwrite, GQ bank bounds |
| im2col | convolution을 GEMV 입력으로 펼침, Python mapping/reference 분리 | 펼친 K가 A/B capacity 이내; 외부 expanded-input bytes, packing overhead |
| Toeplitz / tiled Toeplitz | 동일 정수 convolution과 matrix mapping 비교, tile boundary 확인 | matrix expansion으로 W capacity 증가, N tile별 DMA량·padding·cycle |

- K tiling: 현재 accumulator continuation 없음; 새 ISA/제어/정밀도 설계가 필요하므로 동일 RTL 실험으로 주장하지 않음.
- Batch4 / weight reuse / FIFO / double buffering / DMA overlap / weight stationary: 향후 구조 변경안만.
- 평가 지표: useful MACs, issued MACs, ideal/padded/measured cycles, external/internal bytes, 실제 E2E, resource/timing, bit-exact outputs.
