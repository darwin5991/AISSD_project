# AISSD Final Project Report — 근거 및 검토 체크리스트

초기 리뷰 기준 2026-12-06. Codex는 단계 1 수행 후 각 항목의 실제 확인 결과, 남은 문제, 수정 위치를 갱신한다. 이 문서는 보고서 본문에 그대로 삽입하지 않는다. `REPORT_GUIDELINES.md`/`REPORT_CONTENT_PLAN.md`의 합의와 승인 범위를 따른다.

## 1. 원본 자료 및 근거 탐색 경로

- 기준 repo `darwin5991/AISSD_project`, `final-project/m0-m8-20261203` HEAD `c17649cc4889ff9d555a6b6f2c346f0d429d822c` (2026-12-03). 현재 로컬 상태가 더 최신일 수 있다. 파일 존재/버전과 일치 여부를 확인.
- `references/AISSD_Report_Template.docx`: 공동 작성 양식, 1-A 전체도에 학생별 영역, 1-B 상세도, 2-A 모델 및 약어, 2-B-1~3 Python 출력+HEX, 2-C 메모리 접근 방법/과정, 3-A~C Input/Weight/Compute waveforms 및 Terminal, 3-D accuracy proof, 4-A/4-B 실제 Vivado 캡처, 5-A~C 자체 평가, 6 역할. 학생별 명칭/분담은 최신 사용자 확정 기준. 양식의 기존 초안이 구형 구조일 수 있으므로 최신 RTL 확인. 원본 Verilog 코드 본문 설명 금지/주석 포함 별도 zip 제출 조건 유지.
- `references/verification_example.png`: 과제 Ground Truth HEX/비교 로직/Terminal 예시. 본문은 코드 캡처 대신 검증 방법 설명과 실제 출력 증빙 사용.
- `references/waveform_transfer.png`, `references/waveform_computing.png`: 과제 data transmission, computing start/end 확대 파형 참고. 파일의 실제 내용 확인 후 적용.
- `references/reuse_01.png`, `references/reuse_02.png`: 강의 Spatial/Temporal Reuse/Bandwidth 계산 참고. 정의 및 분석 경계를 구분.

다음 경로는 repo root 기준. 원본을 읽고 최신 상태를 확인한다.

| 주제 | 근거 경로 |
|---|---|
| 기존 보고서, 전체 상태 | `00_docs/final_project/FINAL_REPORT_DRAFT.md`, `FINAL_STATUS.md`, `PRESENTATION_PLAN.md`, `DESIGN_HISTORY.md` (후자의 개발 기록은 본문에 복사하지 않음) |
| Architecture, memory, interface | `00_docs/final_project/analysis/ARCHITECTURE_ANALYSIS.md`, `MEMORY_ANALYSIS.md`, `INTERFACE.md` |
| Cycle/Roofline | `00_docs/final_project/analysis/CYCLE_ANALYSIS.md`, `ROOFLINE_ANALYSIS.md` |
| 검증/구현 | `00_docs/final_project/results/VERIFICATION_REPORT.md`, `IMPLEMENTATION_REPORT.md`, 같은 폴더 `RUNS.json`, `implementation_metrics.json` |
| 증빙 | `00_docs/final_project/evidence/EVIDENCE_INDEX.md`, `MANUAL_CAPTURE_GUIDE.md`, `gui/README.md`, `gui/manifest.json`, `REFERENCE_REVIEW.md` |
| Top, Memory, GEMM, DMA | `04_rtl/accelerator_top.sv`, `04_rtl/memory/npu_memory_wrapper.sv`, `04_rtl/controller/gemm_controller.sv`, `04_rtl/controller/dma_controller.sv` |
| MAC | `04_rtl/mac_array/` (`dot_product4.sv`, `signed_multiplier8.sv` 등) |
| Accumulator | `04_rtl/accumulator_postprocess/` (`accumulator_postprocess.sv`, `accumulator_lane.sv`, `accumulator32.sv`, `accumulator_update.sv`, `bias_align.sv`, `postprocess_lane.sv`, `signed_shifter32.sv`, `arithmetic_rshift32.sv`) |
| Model/quantization | `03_model/src/models.py`, `03_model/src/quantization.py`, `03_model/notebooks/mlp_int8_analysis.ipynb`, `03_model/checkpoints/MLP_MNIST_GPU_FINAL_BEST.pth` |
| Python data/reference | `90_scripts/npu/model_loader.py`, `memory_builder.py`, `reference.py`, `assembler.py`, `comparator.py` (같은 폴더) |
| 최종 run 생성 및 검증 | `90_scripts/final_project/run.py` |
| TB/DMEM | `05_tb/npu/tb_npu_top.sv`, `final_project_monitor.svh`, `external_dmem.sv` (같은 폴더) |
| Packing 근거 | `00_docs/final_project/evidence/02_data_extraction/packing_examples.csv` |
| 실측 원시/manifest | `00_docs/final_project/evidence/05_analysis/{bmem_layerwise,bmem_resident}/` (`manifest.json`, `dma_analysis.csv`, `gemm_analysis.csv` 등) |
| FPGA constraint/report | `06_fpga/constraints/accelerator_top_ooc.xdc`, `00_docs/final_project/evidence/04_implementation/bmem/` |

## 2. 알려진 수치 및 동작 교차검증

### 구현 및 메모리
- 최종 BMEM 기준 4×4 MAC, SRAM logical 470,428 B =459.4 KiB (Weight 468,480 B=457.5 KiB). 각 Weight Bank 29,280 Words: FC1 25,088 + FC2 4,096 + FC3 96. Bias 163 Words: 128+32+3. A=196 Words, B=128 Words. 32-bit Word, LSB 첫 8-bit 값. DMA READ/WRITE는 7개 Bank 모두 지원.
- `gemm_controller`: `q=dim[9:2]`, `groups=ceil(dim[19:10]/4)`를 8-bit에 저장, `input_word` 8-bit, `group_index` 7-bit, `weight_cursor` 15-bit. K 정렬(4의 배수), K/N field 및 group count, 7-bit group index, 실제 A/B depth, Output opposite buffer, bias/weight 주소/용량 제약을 함께 확인. 최대치가 dimension field 폭만으로 정해지지 않음. 큰 모델 지원 사례의 범위와 분할 필요 조건은 이 제약 내에서 분석.
- DMA N Word의 read S+1..S+N, capture read+1, write read+2, E=S+N+2. GEMM R read→R+1 MAC input→R+3 psum valid→R+4 accumulator consume→마지막 R+5 result capture/next bias→R+6 output write. G=ceil(N/4), Q=K/4, issue=GQ, gap=G−1, 준비1, tail6, measured=GQ+G+6. Start 수락 S 제외, 최종 write E 포함, E−S. Done은 CSV posedge 직전 관측 E+1. 실제 waveform NBA 전후 차이 유의. `CYCLE_ANALYSIS.md` 이벤트 및 PERF_COUNT 교차 일치 근거는 내부 리뷰에 유지.
- GEMM FC1/2/3 25222/4134/105 cycles, 유효 MAC401408/65536/1280, ideal25088/4096/80, issue25088/4096/96, nonissue134/38/9. 최초 bias와 첫 input 겹침, G회 Bias load와 G−1회 read gap을 혼동하지 않음. FC3 마지막 그룹 유효 MAC8, 처음 8 outputs 64 cycles, 마지막 2 outputs 32 cycles. 발행 중 83.33%, 발행률91.43%, 최종76.19%.
- GEMM total29461, ARGMAX13, compute sum29474 (현 단일 이미지 결과 참고, 10,000장 최종 실제 측정으로 대체). Warm engine input198+29461+13=29672; 실제 controller 포함 warm 구간 29915(input LOAD 수락→ARGMAX 마지막 비교) /29928(→END). 순수 resident cold147406/layerwise147676; 검증/타이머 포함 프로그램과 구분. 본문에 불필요하면 생략, 주파수 환산 금지.
- Internal operand read 585,600 Bytes, useful 468,224 MAC, AI 0.79956 MAC/Byte, peak16, BW20 Bytes/cycle, ridge0.8, measured15.893... MACs/cycle. Actual roofline is theoretical upper bound, not cross-design superiority. External model 469,132 Bytes, image784, class4; cold 469,920 Bytes; warm 788 Bytes (validation store/timers 제외). External BW4 Bytes/cycle. 현재 DMA/GEMM 동시 실행 불가; Roofline overlap 가정과 실측 순차 시간 구분. Internal operand만의 분석 경계 유지; Bias/Output/PSUM SRAM traffic과 혼용 금지.
- Worst-case bit widths: 8-bit signed product 최대 +16384, 4개 합 최대 +65536 → signed18 bits; FC1 K784 max +12,845,056 (bias 추가 후도 25), FC2 K512 max +8,388,608 →25, FC3 K128 max +2,097,152 →23. 해당 bias alignment 포함 확인. 실제 product 16-bit signed →32 sign extend; 32-bit product register/datapath. 32-bit 선정의 역사적 의도는 검증되지 않았음.

### 실제 데이터 추출
- `model_loader.py`/`quantization.py`/`memory_builder.py`: normalized pixels F5, F7 weights, F9/8/7 bias, output F2. nearest-even + clip offline; independent reference uses integer matmul, wrap32, bias shift, optional ReLU, arithmetic right shift, saturate signed8. FC3 dummy channels padded zeros. `run.py` prepares original_fp32.npz, quantized.npz, reference.npz, `input/dmem.hex`, `input/imem.hex`, `input/golden.hex`, extracted layer-specific HEX files (inspection only). Verify actual final run paths/contents. FC2/3 Golden input from previous Python output is not injected into DUT.
- `memory_builder.py`: external BASE 0x10000000, W0/1/2/3 0x10000000/0x1001C980/0x10039300/0x10055C80, bias0x10072600, image0x1007288C, result0x10072B9C (single image). Layers Weight byte offsets0/0x18800/0x1C800, Bias0/0x200/0x280. FC2 W1 line54369, Input line117284. External result stride656, fields offset0/512/640/652. Layerwise internal dest offset can be zero; resident offset based on full SRAM map. Addresses confirm from manifest. Metadata is SW-side; hardware does not read JSON.
- Known packing examples (`packing_examples.csv`, verify against actual data before screenshots):

| Layer | W0 | W1 | W2 | W3 | Bias | Input | Golden |
|---|---|---|---|---|---|---|---|
| FC1 | 00060201 | 0A030304 | 05060303 | 08080509 | EED8E8DD | F2F2F2F2 | 00000000 |
| FC2 | 1E020F0C | 01010F02 | 0D01FCFC | F71E0004 | 10DED2BE | 00000000 | 00003E17 |
| FC3 | FDD2DEFC | 020A050B | EE09E603 | 05000900 | F207C7F1 | 00003E17 | FFFAECC2 |

- Actual ID0 FC3 logits [-62,-20,-6,-1,-5,-33,-60,53,-17,2], pad[0,0], argmax7. Golden packed last words fffaecc2,35c4dffb,000002ef,00000007. Full 8×8 FP32/quantized data must be obtained from actual source; past chat examples included hypothetical values and must not be reused as real data.
- Current TB reads `golden.hex` to `logic [31:0] golden[0:163]` in `final_project_monitor.svh` via `$readmemh`, compares actual DMEM after done when `GOLDEN` plusarg present. Logical output match count, pad count, mismatch, first 8 values, argmax. Existing Python comparator additionally uses `reference.npz` and strict dumped words. External dump uses `$fdisplay`, not `$writememh`. Existing one-image TB fixed length is not yet 10,000-image label validation.

### Vivado & waveform evidence (stage 2)
- Final actual verification sample ID0 label7 only; BMEM layerwise and resident both pass FC1 512, FC2 128, FC3 10+2 padding, ARGMAX1 (653 values in total, not 653 images). No 10,000 accuracy measured. No intentional mismatch injection/new model operator test completed.
- `evidence/gui/README.md` lists actual GUI captures 41 PNG (12 schematic +29 waveform), raw WCFG/Tcl/hash. WDB/DCP ignored local raw artifact paths may not be accessible through Git. Use existing files, verify actual content. Actual GUI versus event-based plots/PDF render distinguish. No user desktop capture. No simulated output screenshot constructed from invented numbers.
- Selected waveform files under `00_docs/final_project/evidence/gui/`: `fc1_input_start.png` (+end if needed), `fc{1,2,3}_weight_start.png` (+end if needed), `fc{1,2,3}_compute_start.png`, `fc{1,2,3}_compute_end.png`, `fc1_group_zoom.png`, `fc2_input_previous_write.png`, `fc3_input_previous_write.png`. For FC2/3 input, pair previous write and next compute start with matching addresses/words as appropriate; do not equate final word of previous layer with first word of next read if addresses differ. Select actual corresponding word/cycle evidence. Existing full captures optional not required.
- Final raw run example `07_runs/npu/final_layerwise_20261203_074932_230104`, `logs/controls_capture_final/wave.wdb`, `logs/events.csv`, `logs/xsim.log`; verify matching BMEM evidence/source version. Other run paths in `results/RUNS.json`. GEMM start/end edges from manual guide: FC1 S101136→E126358, FC2 S143355→E147489, FC3 S148361→E148466. FC1 group example lastR101333, gap101334, nextR101335, bias/result101338, write101339. Raw CSV time_ns column is actually ps; waveform cycle c rising edge 10*c+5 ns. Don't use time scale conversion as main report performance result.
- Terminal: actual `GOLDEN_VALUE|GOLDEN_COMPARE|NPU_EXTERNAL_PASS` from correct existing log. Avoid old run `final_layerwise_20261203_073646_858e91` where erroneous instrumentation reported ARGMAX751 (corrected later). Raw logs preserve original. Formatting changes not implemented in Stage 1.
- Final FPGA: Vivado 2025.2 (build6299465 per guide), Artix-7 `xc7a100tcsg324-1`, OOC `accelerator_top`, 10.000 ns/100MHz, final BMEM LUT3502 FF1179 RAMB36=104 RAMB18=11 BRAM109.5/135 DSP0/240, WNS+0.470ns/WHS+0.161ns TNS/THS0, routed nets5494/5494. Final DCP `99_build/final_project/bmem_m6/routed.dcp`. Do not mix M5 inferred or earlier branch metrics. Final BMEM Power 0.127W (dynamic .038/static .089), vectorless/default activity, confidence Medium, not measured on board. OOC internal timing only, board I/O/reset physical validation not established; no_input_delay216/no_output_delay75 and DRC warnings43 (reset/BRAM etc.) in source report. No negative slack.
- Known 4-B-2 blocker: completed Design Runs row absent in non-project OOC flow. Existing source-review `.xpr` is not completed implementation. Do not fabricate row. Stage 2 user decision whether actual utilization report acceptable or project-mode OOC reproduce required; new measurement needs approval. Device/XDC/Timing/Power/Terminal actual screenshots remaining according to capture guide. Use actual data and preserve source evidence. Stage 1 place placeholders only.

## 3. 범용성/개선에 대한 내부 참고 (본문에는 요약만)

- Layer-wise parameter loading verified. Larger models can load layers/tiles instead of all resident, but individual K/N, bank depth, activation input/output and bias capacity, controller fields are constraints. Output dimension tiling can preserve independent outputs; if output exceeds activation capacity, store and assemble externally, handle next layer re-encoding/ARGMAX in SW or tiled execution. Validate alignment/padding/addresses. Not an implemented tested general flow.
- Matrix multiplication: split rows/columns into GEMV input vectors and reuse appropriate weights, assemble results in SW. Convolution: transform windows to vectors (e.g. im2col), weights to FC-like matrix, repeat GEMV, assemble feature map; handle stride, padding, activation/quantization, data capacity. Conceptual possible with suitable software/precision, no actual performance/functional verification; cannot claim native matrix/conv accelerator.
- Input dimension tiling: previous 8-bit output could act as next Bias with ReLU disabled until final, shift/F alignment and Bias Bank re-load through software/DMA. Current result always goes through 8-bit saturation, Bias sign-extends 8-bit only. User accepts approximate/precision loss in possible use. Not generally bit-exact for arbitrary input; intermediate clipping, rounding, shift range and ordering matter. 32-bit partial sum retention/re-input would enable more faithful partitioned accumulation; existing structure does not currently guarantee it. Keep concrete examples out of 5-A body, optional reference only.
- Output Stationary trade-off, Input temporal buffer, Batch duplicated datapaths/Weight sharing, Window Adapter, 32-bit accumulation extension, DMA bank-level concurrency, DSP mapping are proposals, not tested effects. Avoid whole dataflow replacement. Input buffer capacity/scheduling, weight reuse across batch, accumulator state, memory arbitration needed for respective ideas. No speculative new RTL experiments now.

## 4. 미확인/보류 목록 (초기 상태, 갱신 필수)

| 섹션 | 이슈/태그 | 이유/근거 | 다음 처리 | 중요도 | 상태 |
|---|---|---|---|---|---|
| 공통 | 최신 소스/branch/evidence 일치 [확인 필요] | 기획 기준 12/3, 로컬 변경 가능 | git status/HEAD/기존 파일 및 실제 소스 비교, 충돌 보고 | 높음 | 미확인 |
| 표지/6 | 학번·이름 매핑 [사용자 결정 필요] | 공동 DOCX 표지 이름 혼재 | 학번 확인 요청, 사용자 확정 역할 유지 | 중간 | 미확인 |
| 1-A/5-A | K/N 지원 범위 [확인 필요] | dimension/주소 폭, 실제 SRAM depth, group counter, alignment 제한 | 소스에서 범위 확인; 과도한 범용 주장 금지 | 높음 | 검토 예정 |
| 1-B | 4×4 선정 실제 근거 [확인 필요] | 구조 효과는 분석 가능, 결정 기록 미확인 | 기존 자료 조사, 사후 분석과 설계 의도 구분 | 중간 | 검토 예정 |
| 1-B | 32-bit 선택/최소 Bit Width [내용 보완 필요] | 실제 datapath 및 worst-case 근거 | signed 최대값+bias 확인, 의도 미확인 시 표시 | 중간 | 검토 예정 |
| 1-B | Result register/Bias/Done 타이밍 [확인 필요] | R+1/5/6 계약 | 기존 소스 및 raw trace 교차확인 | 높음 | 검토 예정 |
| 2-A | Fractional Bits 실제 최종 선정 근거 [확인 필요] | notebook 탐색과 최종 값 연결 불확실 | calibration 기록 읽고 근거 있는 설명만 | 중간 | 미확인 |
| 2-B | FP32/FXP/Packing actual print [의도적 보류] | 일부 예시 형식만 존재 | 단계 1 실제 파일 위치/계획, 단계 2 실제 값 출력 스크립트 및 캡처 | 높음 | 단계 2 |
| 2-C | Memory map 및 addresses [확인 필요] | single image actual vs internal schedule | manifest 및 address decode 확인 | 높음 | 검토 예정 |
| 3-A~C | waveform 선택, FC2/3 동일 데이터 대응 [확인 필요] | 기존 GUI 확보, 표시 적합성 확인 필요 | 단계 1 위치/범위; 단계 2 캡처 검토 및 필요 시 승인 후 보완 | 높음 | 단계 2 |
| 3-A~C | TB terminal format [의도적 보류] | 현재 직접 비교 있음, 표 형태 출력은 신규 | 기존 로그 우선; 개선은 단계 2 승인 이후 | 중간 | 단계 2 |
| 3-D | 10,000장 accuracy TB/스크립트 [의도적 보류] | 아직 미실행; single-image golden path fixed | 최종 단계에 label compare, raw result dump, progress, CUDA exactness, runtime, 파일 계약 구현/검증 | 높음 | 최종 |
| 3-D | 1% overwrite & elapsed time [확인 필요] | XSim/Tcl/host 출력 지원 불명 | 최종 단계에 실제 지원 확인, 불가 시 10% display, host wall clock 명확 | 중간 | 최종 |
| 3-D | 장시간/반복 실행 & 64-bit counts [확인 필요] | 현재 TB halt restart 검사, watchdog, program/data constraints | 최종 승인 이후 소규모 사전 test와 repeat schedule/DMEM result mapping 검증 | 높음 | 최종 |
| 4-A/B | 실제 Schematic, Device, XDC, Timing, Power 캡처 [의도적 보류] | 일부 확보/일부 미확보 | stage1 자리/경로만, stage2 검토 | 높음 | 단계 2 |
| 4-B-2 | Design Runs row [사용자 결정 필요] | non-project OOC에 completed row 없음 | 실제 utilization report 대체 또는 별도 project-mode 재현 승인 | 높음 | 미해결 |
| 4-B | OOC 범위/Power/DRC [확인 필요] | board 검증 아님; vectorless | 실측 범위 정확히 표현, 경고 보존 | 높음 | 검토 예정 |
| 5-A | S/T Reuse 정의/BW [내용 보완 필요] | 사용자 참고 강의 기준, output reduction convention | 실제 loop/경계 및 강의 정의 확인 | 중간 | 검토 예정 |
| 5-A/B | ideal/measured/FC3/roofline [확인 필요] | 기존 분석 근거 있음 | 계산 교차검증, 비발행과 lane 비효율 구분 | 높음 | 검토 예정 |
| 5-A/C | 큰 모델/분할/matmul/conv 및 개선안 [내용 보완 필요] | layerwise만 실검증; 나머지 이론 가능 | 본문 짧게 가능성/제약 표현, 새 실험 금지 | 중간 | 검토 예정 |

## 5. 단계 1 완료 조건

- [ ] 기존 원본 보고서와 RTL, Python, 검증 증빙 확인 후 전체 항목(1-A~6)을 번호에 맞게 개괄식 작성.
- [ ] 사용자 합의 중 최신 수정사항(특히 2-C DMA 중심, 5번 분석 분리/범용성 간략화, 6번 분담)을 누락하지 않음.
- [ ] 실제 Figure 위치/종류/필요 데이터/파형 범위, 자료 누락 상태 표시. 4번 캡처 자리와 3-D 공란 유지.
- [ ] 근거/실측/해석/예상/미확인 구분, 보고서에 불필요한 code/hash/worklog 없음.
- [ ] `REPORT_REVIEW.md`의 미확인 목록을 실제 확인 결과로 갱신하고, 불확실하거나 변경된 판단을 사용자에게 보고.
- [ ] 변경한 파일, 주요 수정, 기존 근거, 남은 문제와 다음 단계 작업 목록 제시. `git diff` 확인. 기존 자료 보존, 사용자 미승인 변경/commit/push 없음.
- [ ] RTL/TB/스크립트 변경, 10,000장 실행, 새 합성, 실제 캡처 작업을 이번에 하지 않음. 1차 결과 보고 후 중지.
