# AISSD Final Project Report — 근거 및 검토 체크리스트

단계 1 검토 완료: 2026-12-06. 이 문서는 보고서 본문에 삽입하지 않는 근거·검토 기록이다. 아래 초기 근거 목록과 알려진 값은 실제 소스·보존 증빙에 대조했으며, 원시 파일 부재 등 재확인 한계는 0절 및 4절에 명시했다. `REPORT_GUIDELINES.md`/`REPORT_CONTENT_PLAN.md`의 승인 범위를 따른다. 다음 단계 미착수.

## 0. 이번 단계의 실제 확인 결과

### 저장소·환경·수행 범위

- 현재 브랜치 `final-project/m0-m8-20261203`, HEAD `c17649cc4889ff9d555a6b6f2c346f0d429d822c`: 기획 기준과 일치. 시작 시 tracked 수정 없음, 사용자 제공 `AISSD_report_codex/` 전체가 untracked 상태였음. 해당 패키지를 stage/add/commit하지 않음.
- 수정 대상은 `00_docs/final_project/FINAL_REPORT_DRAFT.md`와 본 `REPORT_REVIEW.md` 두 파일. CODEX_PROMPT/GUIDELINES/CONTENT_PLAN, 원본 DOCX·참고 PNG, 기존 evidence·RTL/TB/실행 스크립트 보존.
- 실행은 파일 읽기·SHA 검사·기존 수치 재계산·DOCX XML/내장 이미지 확인만. 새 추론/정확도/시뮬레이션/합성/배치배선/캡처 없음. DOCX/PPTX 제작·commit/push 없음.
- 현재 Conda는 PATH에 없어 `& 'C:/ProgramData/anaconda3/Scripts/conda.exe' run -n aissd python ...` 사용. 실제 Python은 `C:/Users/darwin5991/.conda/envs/aissd/python.exe`, **3.11.18**, numpy/Pillow 있음. 과거 실행 기록 3.11.16과 구분; 설치/업그레이드 없음. python-docx/LibreOffice는 확인한 환경에 없음.
- DOCX는 원본 ZIP/XML의 모든 문단·표 텍스트와 내장 PNG 17개를 확인. 별도 참고 PNG 5개도 모두 시각 확인. 완성 DOCX 레이아웃 렌더/검증은 이번 범위 아님. 읽기용 내장 이미지 추출만 ignored `99_build/report_stage1_review/docx_media/`에 보존.
- 원본 DOCX SHA-256: `e7216d0539ca18058019a352b0fb87ab0af3e0a41381b41cb531b731f2bb8838`.

### 근거 일치와 현재 가용성

| 확인 대상 | 실제 결과 | 해석 / 한계 |
|---|---|---|
| 최종 BMEM source manifest의 RTL 32개 | 현재 파일 SHA-256 32/32 일치 | 보존 구현 결과와 현재 RTL bytes 연결 확인 |
| 구현 metrics의 최종 raw report 10개 | SHA-256 10/10 일치 | 실제 routed utilization/timing/power/DRC 등 보존 |
| GUI manifest의 PNG 41개 | SHA-256 41/41 일치 | 12 schematic + 29 waveform. 신규 캡처 아님 |
| XDC | 현재 CRLF SHA는 다르나 LF 정규화 SHA가 기록과 일치 | `git ls-files --eol`: index LF/worktree CRLF. 제약 문장·10.000 ns 동일, 파일 수정 안 함 |
| 원본 Checkpoint | SHA가 loader 및 최종 Manifest의 `aaa85326...13bd`와 일치 | 모델 변경 없음. Stage 1에서 모델 추론 미실행 |
| BMEM layer-wise/resident 비교 JSON | 양쪽 FC1 512/512, FC2 128/128, FC3 12/12, ARGMAX 1/1, mismatch0 | 과거 실행의 compact 증빙. 현재 재시뮬레이션 결과 아님 |
| 보존 `03_verification/xsim.log` | TB FC1/2/3 logical 512/128/10, pad2, ARGMAX expected7=actual7, `NPU_EXTERNAL_PASS` | 실제 기존 로그의 비교 행 직접 확인 |
| DMA/GEMM CSV·cycle JSON·measurements | 25222/4134/105, DMA N+2, ARGMAX13, residual0 및 Bias/PSUM overlap0 일치 | 원시 events.csv를 다시 분석한 것은 아님 |
| `07_runs/npu/final_layerwise_20261203_074932_230104` 및 final_resident 경로 | 현재 없음 | 최종 NPZ/HEX/output raw/events/WDB 재검사 불가. 다른 과거 run을 최종 run으로 대체하지 않음 |
| `99_build/final_project/bmem_m6/routed.dcp`, bmem_ip_v2 및 기존 raw build | 현재 해당 최종 경로 미확보 | 기존 PDF/GUI/raw report는 있으나 새 GUI·파형 탐색/재현에는 원본 복구 필요 |

### 본문 반영·수정한 판단

| 항목 | 원본/기획과 실제 차이 | 1차 처리 |
|---|---|---|
| DOCX 1-B-4 Control Unit | 자동 FC1→FC2→FC3와 ARGMAX까지 수행하는 구형 설명 | 한 번의 GEMM 시작은 한 레이어, 레이어 순서와 ARGMAX 시작은 외부 제어로 수정 |
| DOCX 2-C | TB 포트로 내부 SRAM 직접 기록/결과 읽기 설명 | 외부 DMEM 초기화→DMA LOAD/STORE→외부 DMEM 비교로 수정 |
| DOCX Memory 설명 | 추론 중 외부 메모리에 전혀 접근하지 않는 표현 | Weight 상주 후 파라미터 재적재·중간 Activation 전송 불필요로 한정; Input/최종 결과는 외부 전송 |
| 기획 ARGMAX Word Register | 실제 engine/unit에 별도 Word data 레지스터 없음 | SRAM read-data 출력 유지와 Byte 선택으로 설명; 존재하지 않는 Register 추가 금지 |
| DOCX/기존 문서 역할 | 최신 분담과 다르거나 비어 있음 | 사용자 확정 역할을 1-B·4-A·6에 일관 적용 |
| 표지 | DOCX는 3조, 홍동의 20214290 / 권준형 20203974 / 서동민 20226057 / 최우은 20222410으로 기재 | 실제 기재 매핑은 확인. 최신 지침의 최종 확인 요구에 따라 확정 기입 보류; 혼재가 실제 확인되었다고 단정하지 않음 |
| Fractional Bits | 옛 analysis notebook 기본 Q4.4·int32 bias/nearest-even은 현재 계약과 다름 | loader/reference/scenario의 최종 값 우선. 기존 architecture §2.2에 Bias 비포화 범위 선정 기록 있음; Input/Weight/Output 최종 후보 선정 경로는 미확인 |
| GUI FC2/3 Input | 이전 마지막 write와 다음 첫 read의 주소가 다름 | 같은 Buffer 연속 사용 근거와 동일 Word 대응 근거를 구분. 후자는 보완 필요 |
| 강의 Reuse | reuse_01은 8 iCh×2 oCh 예시, 현재는 4×4 | 강의 reduction convention에 맞춰 S=4/1/4, T=1/1/(K/4). PSUM 32-bit와 최종 Output 8-bit BW 분리 |
| 기존 Evidence Index/Presentation Plan | 옛 학생별 번호·역할 및 과거 roofline 단위 유지 | 본문만 최신 합의로 수정. 기존 증빙 인덱스·발표 계획을 이번에 확대 수정하지 않음 |

### 직접 재계산한 수치

- SRAM 470428/1024 = 459.40234375 KiB. Weight 468480/1024 = 457.5 KiB.
- signed 전체 범위+현재 Bias Shift: FC1 누산 [−12,745,728, +12,846,072] →25 bits; FC2 [−8,323,328, +8,388,862] →25 bits; FC3 [−2,081,280, +2,097,660] →23 bits. 8-bit 곱 16 bits, 네 곱 합 18 bits. 최소 폭과 실제 32-bit의 설계 의도는 별개.
- GEMM 유효 MAC 합 468224, 발행 29280 cycles, Operand 585600 Bytes, GEMM 합 29461 cycles. AI=0.7995628415 MACs/Byte, 처리량=15.8930110994 MACs/cycle, BW 상한=15.9912568306 MACs/cycle.
- FC3: 96 issue/105=91.4286%, 1280/(96×16)=83.3333%, 1280/(105×16)=76.1905%. 별도 Padding stall을 추가하지 않음.
- FC2 W1 첫 주소 `0x10035180`/line54369, FC2 W0 line25089, Input line117284는 기존 Manifest와 Packing 소스의 주소 계산으로 확인. 원본 HEX의 해당 줄 직접 확인 완료로 표시하지 않음.
- 후속 단계의 10,000장 출력/저장 계약은 본문 3-D와 CONTENT_PLAN에 유지. 과거 notebook/다른 run의 Accuracy나 runtime을 채워 넣지 않음.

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

## 4. 확인 및 보류 목록 (Stage 1 실제 결과)

| 섹션 | 이슈/태그 | 이유/근거 | 다음 처리 | 중요도 | 상태 |
|---|---|---|---|---|---|
| 공통 | 최신 branch/RTL/evidence 연결 | HEAD 동일, RTL32·raw report10·GUI41 해시 일치, XDC는 줄끝 차이만 | 0절의 실제 검사 범위 유지 | 높음 | 확인 완료 |
| 공통/2-B/3/4 | 최종 원시 artifact 부재 [확인 필요] | 최종 run·NPZ/HEX/WDB/events/DCP/IP의 기록 경로 없음 | 기존 보관본 확보 우선. 새 데이터 생성/재실행은 별도 승인 범위에서 결정 | 높음 | 미해결, 본문 표시 |
| 표지/6 | 팀 번호·학번·이름 [사용자 결정 필요] | DOCX의 3조·4인 매핑은 읽었으나 최종 사용자 확인 미완료 | 0절 실제 기재값 확인, 본문 표지는 공란 유지 | 중간 | 사용자 확인 대기 |
| 1-A/5-A | K/N 및 실제 용량 제약 | GEMM q8/group7/weight15, A196/B128/Bias163, scenario K≥8/4정렬·N≤512 확인 | Offset+K/4≤Input depth, Output base+G≤반대 depth, W base+GQ≤29280, Bias base+G≤163 동시 만족 | 높음 | 확인 완료 |
| 1-B | 4×4·순차 Comparator 선정 의도 [확인 필요] | 실제 구조/효과 확인, 당시 대안 비교 기록 미확보 | 본문에 효과는 분석, 의도는 미확인으로 구분 | 중간 | 미확인 유지 |
| 1-B | 32-bit 선택 이유 / 최소 Bit Width | signed 전체 범위+Bias 재계산 16/18/25/25/23, RTL 폭 일치 | 최소 폭 확인 완료. 32-bit 선택의 역사적 이유는 추가 근거 필요 | 중간 | 분석 완료 / 의도 미확인 |
| 1-B | Result/Bias/Done 타이밍 | RTL delay1/5/6, cycle JSON/CSV 및 대표 GUI 확인 | 원시 events 재분석은 못함. 후속 Figure 표식을 실제 edge와 정렬 | 높음 | 보존 근거 확인 완료 |
| 1-B ARGMAX | 별도 Word Register 오기 | engine/unit에 없음, SRAM read-data가 유지 | 본문·Figure 계획을 실제 경로로 수정 | 높음 | 충돌 해결 |
| 2-A | F 최종 선정 근거 [확인 필요] | loader/scenario의 값 확인. architecture §2.2에 Bias 분포/비포화 선정 기록, 옛 notebook은 다른 기본 규칙 | Input/Weight/Output 최종 후보·오차 선택 근거 추가 확인, 최적성 주장 금지 | 중간 | 부분 확인 |
| 2-B | FP32/FXP 전체 실제 출력·HEX [의도적 보류] | CSV 예제·파일 SHA는 존재, 최종 NPZ/HEX 없음 | 원본 확보 후 8×8·Bias·Input/Golden Terminal+Editor 대응 캡처. 이번 출력 스크립트 미수정 | 높음 | 단계 2, 원본 필요 |
| 2-C | Memory map / address | wrapper Bank decode·builder·run.py·Manifest·DMA CSV 일치 | 표·Layer Offset·656 B 레코드 반영. HEX line은 계산 확인과 실제 줄 확인 구분 | 높음 | 구조/주소 확인 완료 |
| 3-A~C | Waveform 선택 / FC2·3 같은 Word [확인 필요] | GUI 경로·범위 확인. FC2 이전 Word127/다음 Word0, FC3 이전 Word31/다음 Word0 | 후속 동일 주소 패널 선정·원시 WDB 확보 필요. 데이터 값이 같아도 주소가 다르면 동일 Word 증명 아님 | 높음 | 단계 2 보완 |
| 3-A~C | 기존 TB 비교 / Terminal 형식 [의도적 보류] | 164 Word Golden, 512/128/10+2, ARGMAX7의 기존 로그 확인 | 현재 첫8개·요약 출력 사용 가능. 새 표 출력/10개 전체 출력은 승인 후 | 중간 | 검증 확인 / 캡처 보류 |
| 3-D | 10,000장 Accuracy [의도적 보류] | 이번 단일 이미지 증빙으로 대체 불가. 현재 monitor 고정 164 Words | 최종 별도 승인 후 CUDA 정수 정확성·Label 직접 비교·원시 저장 계약 구현 | 높음 | 최종 단계 미착수 |
| 3-D | 진행 출력·host runtime [확인 필요] | XSim CR/flush·host stream 검토 안 함 | 1% 갱신/10% 확정, 불가 시 10% display. `$time` Runtime 사용 금지 | 중간 | 최종 단계 |
| 3-D | 장시간·반복 실행·64-bit counts [확인 필요] | 고정 watchdog/IMEM/DMEM·HALTED 재실행·기존 timer 폭 검토 필요 | 최종 승인 후 소규모 사전검사, 누적 GEMM+ARGMAX(≥64-bit), 순서/누락/X 검사 | 높음 | 최종 단계 |
| 4-A/B | 실제 캡처 [의도적 보류] | schematic12·waveform29 보존, Device/Terminal/XDC/Timing/Power 실제 화면 부족 | Stage1 제목·자리·실제 출처만 반영. DCP/WDB 미확보 고려 | 높음 | 단계 2 |
| 4-B-2 | Design Runs 완료 row [사용자 결정 필요] | non-project flow, source-review xpr를 완료 run으로 표현 불가 | 실제 Utilization Report 대체 허용 또는 별도 project-mode OOC 재현 승인 | 높음 | 미해결 |
| 4-B | OOC·Power·DRC 해석 | raw timing WNS/WHS 양수, I/O delay 미제약216/75, DRC43, activity 없는 power 확인 | 본문4 캡처 자리·범위만, 실제 값은 본 리뷰 보존 | 높음 | 확인 완료 |
| 5-A | Reuse/BW | 강의 PNG 모두 확인, reduction convention과 현재 4×4/Output Stationary 대조 | Input/Weight/Output S4/1/4, T1/1/(K/4), 최종 Output 평균 BW 반영 | 중간 | 확인 완료 |
| 5-A/B | cycles/FC3/Roofline | CSV 수치·독립 산술 재계산 일치, residual0 | 5-A 결과표/원인표 분리, 주파수 환산 단위 제거 | 높음 | 확인 완료 |
| 5-A/C | 범용성/개선 | 전체 상주·layer-wise 실검증과 기타 가능성 구분 | 큰 모델/분할/Matmul/Conv/Batch는 미검증·조건부, Output Stationary 유지안 반영 | 중간 | 본문 반영 완료 |

## 5. 단계 1 완료 조건

- [x] 기존 원본 보고서·공동 DOCX/내장17그림·참고PNG5·패키지MD4개·RTL·Python·보존 증빙 확인 후 1-A~6 개괄식 작성.
- [x] 2-C DMA 중심, 5번 결과/원인 분석 분리·범용성 요약, 6번 확정 분담 반영.
- [x] Figure 위치/종류/필요 데이터/파형 범위·미확보 상태 표시. 4번 캡처 자리와 3-D 수치 공란 유지.
- [x] 기존 검증 사실/계산/공학적 해석/제안/미확인 구분. 본문에 작업 hash·개발 로그·RTL/TB 코드 설명 없음.
- [x] 실제 확인·부분 확인·미확인·의도적 보류로 검토 목록 갱신. 원본과 현재 구현의 차이를 0절에 기록.
- [x] 변경 파일·검토 결과·후속 작업 기록. 링크/표/필수 항목 및 git diff 점검 결과는 6절에 기록.
- [x] RTL/TB/실행 스크립트·원본 자료 변경, Accuracy 실행, 새 시뮬레이션/합성/배치배선·캡처, commit/push 없음. Stage 1 결과 보고 후 중지, 다음 단계는 별도 승인 필요.

## 6. 1차 산출물 및 후속 단계

- `FINAL_REPORT_DRAFT.md`: 1 구조·모듈별 설계 원리, 2 FXP/추출·DMA 접근, 3 기존 ID0 기능 검증 및 Figure 계획, 4 캡처 자리, 5 Reuse/cycles/FC3/Roofline·제약/개선, 6 최신 분담으로 재구성.
- 본 리뷰: 실제 파일 가용성·해시/수치 대조·구형 설명 충돌·미해결/승인 항목 갱신. 새 지침/계획 MD는 만들지 않음.
- 최종 문서 점검: 1~6 본항목·14개 소항목, 문서 내 상대 링크 55개 존재 확인, Accuracy 표 공란, 실제 이미지 첨부 없음, 주파수 환산 성능 단위 없음. RTL/리포트/GUI 해시·cycle partition을 포함한 **읽기·문서 검사 10개 항목** 충족. 새 하드웨어 테스트 10개를 실행했다는 뜻이 아님.
- `git diff --check` 오류 없음. 시작 시와 비교해 tracked 변경은 보고서 한 파일이며 본 리뷰는 원래부터 untracked인 사용자 패키지 안에 있음. 리뷰를 포함해 실제 편집한 문서는 두 파일, git add/commit 없음. Git의 LF→CRLF 안내는 자동 줄끝 변환 경고이며 RTL 변경이 아님.
- 읽기 검사 결과 JSON: ignored `99_build/report_stage1_review/stage1_audit.json`. 현재 runtime, 32/10/41개 해시 대조·55개 링크·누산 범위 재계산·최종 raw 경로 부재 상태 보존. 원본 증빙을 대체하는 실험 결과 파일이 아님.
- 사용자 검토 후 가능한 다음 작업: 원시 NPZ/HEX/WDB/DCP 확보 범위 확인 → 기존 Figure 첨부·실제 Terminal/HEX 대응 및 FC2/3 같은 주소 파형 보완 → 4번 실제 화면 검토. Design Runs 대체/재현 방식과 표지는 사용자 결정 사항. **현재 실행하지 않음.**
- Stage 3 Figure 디자인/표현 통일·최종 DOCX, 최종 단계 Accuracy 구현/실행은 각각 별도 승인 대상.
