# AISSD Final Project Report — 근거 및 검토 체크리스트

보고서 검토 및 문장형 작성 기록: 2026-12-06. 이 문서는 보고서 본문에 삽입하지 않는 근거·검토 기록이다. 0~6절은 최초 검토, 7절은 사용자 확정 수정, 8절은 문장형 작성, 9절은 이후 사용자 검토에 따른 제출용 본문 정리 기록이다. 최신 본문 범위와 자체 검토 결과는 9절을 우선 적용하고 기존 기술 근거·확인 필요 상태는 보존한다. DOCX·Figure 제작 및 실험 등 후속 단계는 미착수.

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
| 5-A | Reuse/BW / Output Spatial Reuse [확인 필요] | 최초 강의 PNG 기초 대조·수치 계산 완료. 사용자 결정으로 Output Spatial Reuse 정의는 Figure 단계 최종 대조 필요 | 표의 S4/1/4, T1/1/(K/4)는 유지. Figure 제작 시 Output reduction 정의·표현 재확인 | 중간 | 기초 검토 완료 / 정의 최종 확인 보류 |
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

## 7. 사용자 검토 후 확정 수정 반영 (2026-12-06)

### 7-1. 적용 범위 및 작성 지침

- 수정 기준 HEAD: `1963bc8d253821187aaed464bb96560587d3e5ab`. 이전 0~6절은 최초 Stage 1 검토 당시 기록이며, 이 절은 그 이후의 사용자 확정 수정이다. 기존 지침·기획 중 본문에 넣을 세부 수준이 다르면 이 절의 최신 결정을 우선 적용.
- 이번 수정은 `FINAL_REPORT_DRAFT.md`와 본 리뷰의 Markdown 편집만. 기술적 키워드·개괄식 유지. 새 시뮬레이션/합성/배치배선/Accuracy/캡처·Figure 제작, RTL/Tester/TB/Python 연산 코드 변경 없음. 다음 단계 미착수.
- 1-A, 1-B-3, 2-B-1~3의 구성, 3-D 전체 계약, 4번 상태 및 6번 역할 유지. 3-A~C의 기존 측정값과 Figure 구성도 유지.
- 최소 Bit Width 표는 현재 초안에 유지하되 **최종 보고서에서는 문장으로 설명**. 최소 폭의 계산 근거와 실제 32-bit 선택 의도의 미확인 상태는 보존.
- 1-B-2의 중첩은 Result Register 분리와 이전 결과 저장/다음 Bias 초기화·누산이라는 설계 특징 중심. ARGMAX의 실제 SRAM read-data 유지 방식은 변경하지 않음.
- 1-B-4 본문은 고정 처리 지연을 고려한 제어, read 후 1 cycle MAC 입력, 그룹 마지막 read 후 5 cycles Result 저장/6 cycles SRAM 저장만 명시. 아래 세부 타이밍은 작업 참고.
- 2-A는 모델 구조·Quantization·Fractional Bits 표 중심. 상세 반올림·누산 F/Shift 수치·미확인 F 선정 과정은 작업 참고로 이동. Bias의 비포화 범위 선정 기록만 본문에 간략히 유지. 2-B에도 상세 반올림 설명을 추가하지 않음.
- 2-C는 Memory Map·DMA 전송 설정·LOAD/STORE·TB 비교 중심. 내부 Weight Offset, Timer, ARGMAX SW, 파일 저장 구현 및 내부 SRAM 추출 관련 부가 설명은 아래에 보존.
- 3-A~C 본문은 입력/출력·검증 결과·소요 cycles를 유지. 정확한 캡처 cycle 범위와 세부 이벤트는 7-4에서 관리. FC2/3은 **동일 Bank·주소·Word의 이전 Output write와 다음 Input read**를 대응시켜야 하며, 기존 이미지 두 장만으로 완료 처리하지 않음.
- Output Spatial Reuse 표의 값은 현재 유지하되 **Figure 제작 단계에서 강의 자료와 정의·표현을 최종 대조**. 기존 기초 대조와 별개인 최종 확인 항목으로 유지.
- Roofline은 최종 보고서에서 그래프 중심으로 간략히 설명. 계산·분석 경계·상한 해석은 7-5에 보존. 지금은 그래프를 만들지 않음.
- 범용성 본문은 크기/주소/Quantization 설정, Packing/Encoding/연산 순서에 의한 재사용, 큰 모델 및 Matmul/Conv 적용 가능성으로 축소. 구체적 K/N·분할 방법·제약은 참고 자료로 유지. 미검증 연산을 지원 검증 결과로 표현하지 않음.
- 5-B는 SRAM Weight 상주에 의한 여러 이미지의 순차 재사용과, 현재 없는 여러 이미지 병렬 처리 시 Weight 공유 기능을 구분.
- 5-C는 기존 Output Stationary와 주요 연산 모듈을 유지하며 Batch 병렬 처리 / Input·Weight 재사용 확대 / Convolution Adapter / Accumulator PSUM 유지·재입력 / DMA·연산 중첩 / DSP 활용의 여섯 방향. 유사 항목 통합, 효과는 미구현 가능성으로만 설명.
- 3-D의 최종 검증 방식·Terminal 형식·1% 갱신/10% 확정·GEMM+ARGMAX 누적 Compute Cycles·host Runtime·결과 파일 계약 유지. 상세 Terminal 예시는 기존 `REPORT_CONTENT_PLAN.md` 3-D에 그대로 보존. 실제 구현과 10,000장 실행은 최종 별도 승인 전 보류.

### 7-2. 본문에서 이동한 메모리·누산·제어 타이밍 원문

아래는 이전 초안에서 제외한 기술적 설명이며 이번에 다시 측정한 결과가 아니다.

**Memory Wrapper**

- 최종 검증 구성은 Block Memory Generator(BMG) IP 기반. Synchronous read 1 cycle, write/비활성 구간 read-data 유지. Reset은 저장 내용을 초기화하지 않음.

**Accumulator 중첩 타이밍**

- 이전 그룹 마지막 누산 T → T+1 결과 보존과 다음 Bias 초기화 → T+2 이전 Output 저장과 다음 그룹 Partial Sum 소비 중첩. 기존 제어·이벤트 분석과 부합, Figure 표식은 후속 검토.

**GEMM 상세 타이밍**

- 고정 지연 제어: SRAM read R → R+1 MAC Input → R+3 이후 Partial Sum valid → R+4 누산. 그룹 마지막 read 기준 R+5 Result capture, R+6 SRAM write.
- 그룹 경계 1 cycle read gap. 이전 결과 후처리·저장과 다음 Bias 초기화·누산 중첩. 최초 Bias 초기화는 첫 MAC Input과 겹침. 마지막 Output write 완료 시 GEMM 종료.

### 7-3. 본문에서 이동한 양자화·전송 구현 원문

**Quantization 상세 및 선정 근거의 확인 범위**

- Offline: FP32 값 × `2^F` → round-to-nearest ties-to-even → signed 8-bit clip. 연산 시 Bias Alignment, 32-bit 누산, 출력 Requantization 수행. 이전 Output과 다음 Input의 F 동일.
- 누산 F12/9/9, Bias Shift +3/+1/+2, Output Right Shift 10/7/7. RTL 출력 변환은 산술 우측 shift·saturation이며 offline 반올림과 구분.
- F 선정: 기존 설계 문서는 Bias F9/8/7을 관측 분포의 비포화 표현 범위 기준으로 선택했다고 기록. F 증가 시 표현 간격 감소·범위 축소. [확인 필요] Input F5·Weight F7·Output F2의 최종 후보 비교·최적성 근거는 추가 확인. 과거 notebook Accuracy는 3-D로 전용하지 않음.

**2-C 전송·관측 구현 세부**

- 단일 이미지 검증 Memory Map. 내부 주소는 SRAM 접근용 공간이며 용량 비례 그림 아님. 측정 Timer 기록 영역 생략.
- 실제 layer-wise 검증은 외부 Layer Slice를 내부 W/Bias offset 0으로 LOAD. 외부 Offset을 항상 내부 Offset으로 적용하지 않음.
- 연산 후 DMA STORE: Output A/B 주소 → 외부 Result 영역. FC1/FC2/FC3 Offset 0/512/640 Bytes, ARGMAX는 외부 제어의 SW로 Offset 652에 기록. 총 656 Bytes(164 Words).
- 종료 후 TB가 별도 Golden Memory와 외부 DMEM 비교. FC1 512개, FC2 128개, FC3 10개+Padding 2개, ARGMAX 1 Word 검사. `$fdisplay`로 결과 파일 저장; 기존 실행은 Python도 독립 Reference와 strict 비교.
- 내부 SRAM 직접 초기화·내부 결과 추출로 정답 판정하지 않음. DMA는 A LOAD/B STORE에 한정되지 않고 7개 Bank 양방향 접근 지원.

### 7-4. 이미지 제작용 Waveform 구간 (미제작)

- 아래 범위와 이벤트는 이전 초안의 후보 기록을 보존한 것. 이번에 캡처하거나 원시 파형을 재검증하지 않음. 단위 c는 기록된 cycle 번호이며 본문의 소요 cycles와 구분.
- FC2 기존 이전 B write는 Word127, 다음 첫 read는 Word0. FC3 기존 이전 A write는 Word31, 다음 첫 read는 Word0. 동일 주소 대응의 완료 증빙이 아니므로, 후속 승인 후 같은 주소의 이전 write 또는 다음 read 패널을 선택해야 함.
- 기존 PNG/WCFG는 후보 자료로 유지. 최종 WDB 부재와 동일 Word 패널 보완 필요 상태는 기존 검토 목록대로 유지.

**FC1 후보 구간**

| Figure 자리 | 기존 후보 / cycle 범위 | 표시·확인 내용 |
|---|---|---|
| 3-A-1 Input 전송 | start, c43~57; end, c234~247 | DMEM read→A write 동일 Word·주소·Enable·시작/완료 |
| 3-A-2 Weight 전송 | W0 start, c299~313; end, c25382~25395 | W0 대표 LOAD, 첫 Word `00060201`; 나머지 Bank 반복 생략 |
| 3-A-3 Computing Start | start, c101134~101151 | start→SRAM read→MAC Input→유효 Partial Sum/누산 |
| 3-A-4 Computing End | end, c126348~126363 | 마지막 read c126352→Result capture→write c126358→done |
| 3-A-5 Output Group 전환 | group, c101329~101344 | 마지막 read c101333, gap c101334, 다음 read c101335, Bias/Result c101338, write c101339 |
| 3-A-6 비교 Terminal | 기존 xsim.log FC1 행, 실제 화면 미확보 | 첫 8개 실제 값·전체 512개 비교 수·mismatch 0. 예시 화면 생성 금지 |

**FC2 후보 구간**

| Figure 자리 | 기존 후보 / cycle 범위 | 표시·확인 내용 |
|---|---|---|
| 3-B-1 Input 전송 | 이전 B write, c126352~126362 + FC2 start, c143353~143370 | B SRAM→MAC. 이전 마지막 write Word127과 다음 첫 read Word0은 다르므로 동일 Word 대응 증빙 [확인 필요] |
| 3-B-2 Weight 전송 | W0 start, c126597~126611; end, c130688~130701 | 외부 FC2 Slice→내부 W0 offset0, 첫 Word `1E020F0C` |
| 3-B-3 Computing Start | 위 FC2 start | B read→MAC/누산. 새 Input LOAD로 표시하지 않음 |
| 3-B-4 Computing End | end, c147479~147494 | 마지막 read c147483→A write c147489→done |
| 3-B-5 비교 Terminal | 기존 xsim.log FC2 행, 실제 화면 미확보 | 실제 첫 8개·전체 128개 비교·mismatch 0 |

**FC3 후보 구간**

| Figure 자리 | 기존 후보 / cycle 범위 | 표시·확인 내용 |
|---|---|---|
| 3-C-1 Input 전송 | 이전 A write, c147483~147493 + FC3 start, c148359~148376 | A SRAM→MAC. 이전 마지막 write Word31과 첫 read Word0을 같은 데이터라고 연결하지 않음. 동일 Word 대응 [확인 필요] |
| 3-C-2 Weight 전송 | W0 start, c147632~147646; end, c147723~147736 | FC3 Weight LOAD, 첫 Word `FDD2DEFC`, Zero Padding 설명 |
| 3-C-3 Computing Start | 위 FC3 start | A Input read와 valid/누산 |
| 3-C-4 Computing End | end, c148456~148471 | 마지막 read c148460→B write c148466, 최종 Word `000002EF`, done |
| 3-C-5 비교 Terminal | 기존 xsim.log FC3·ARGMAX 행, 실제 화면 미확보 | 현재 첫 8개 출력·전체 10+2개 비교·ARGMAX 7. 전체 10개 표 출력은 후속 승인 필요 |

### 7-5. Roofline 계산과 범용성·개선안의 기술 참고

#### ⑤ Roofline 분석

- 내부 Input/Weight 공급 경로 기준. Peak 16 MACs/cycle, Operand BW 20 Bytes/cycle, Ridge 0.8 MACs/Byte.
- 유효 MAC 468,224. 발행 Input/Weight bytes = (25,088+4,096+96)×20 = 585,600 Bytes. Arithmetic Intensity 약 0.79956 MACs/Byte.
- 세 GEMM 합 29,461 cycles, 실측 기반 약 15.893 MACs/cycle. 해당 AI의 BW 상한 약 15.991 MACs/cycle로 계산 상한과 가까운 Operand 공급 구성.
- Bias/Output은 별도 Bank·경로이므로 위 BW/AI에서 제외. 내부 경계의 상한·실측 비교이며 전체 시스템/외부 DMA 효율 우위를 의미하지 않음. 실제 DMA/GEMM은 순차 실행.

> **Figure 5-A-⑤ 자리(선택).** x축 MACs/Byte, y축 MACs/cycle. BW limit·Compute Peak·위 측정점. [기존 Roofline](<../analysis/ROOFLINE_ANALYSIS.md>)은 주파수 환산 단위이므로 후속 승인 후 재표현.

#### ⑥ 범용성 및 확장 가능성

- K/N·주소·Bias/Output Shift·ReLU 설정, 소프트웨어 Packing·실행 순서 변경으로 하드웨어 재사용.
- 단일 벡터, K≥8 및 4의 배수. K field 최대 1,020이나 실제 Input A≤784/B≤512에서 Offset 차감. N=1~512, 4개 단위 Padding, 반대 A/B Output·Weight/Bias 용량 제약도 함께 적용.
- 실제 검증: 목표 MLP 전체 상주/레이어별 적재. 더 큰 모델 Output 방향 분할, GEMV 반복 Matrix Multiplication, Window 재구성 Convolution은 **미검증 가능성**.
- Input 방향 분할은 중간 Output의 8-bit Requantization으로 정밀도 손실 가능. 임의 K 분할의 완전 정확한 32-bit 연속 누산 지원 주장은 하지 않음.

**통합 전 Input/Weight 재사용 개선안**

| 개선 방향 | 방법·기대 효과 | 필요한 조건 / 제약 |
|---|---|---|
| Input Temporal Reuse | MAC 앞 Input Register Buffer/cache로 그룹 간 벡터 재사용 | 현재 순서 유지 시 재사용 범위 저장 공간 필요. 작은 Tile이면 loop 순서·추가 PSUM 상태 검토 |
| Weight reuse | Batch/반복용 작은 Buffer·공유 공급 | 실제 반복 사용 일정·보존 경로 필요, SRAM 상주와 구분 |

- 위 세부 분석은 참고용으로 보존. 본문은 최신 확정 수준으로 축약했으며, 적용 가능성/미구현 개선안을 실험 결과로 바꾸지 않음.

### 7-6. 이번 수정의 문서 검토 결과

- 유지 확인: 1-A·1-B-3·2-B·3-D·4번·6번 및 5-A의 Cycle/MAC 활용률 분석은 수정 전 본문과 동일. Fractional Bits 표·최소 Bit Width 표도 동일. 3-A~C의 입력/출력·전송/연산 cycles·비교 결과 유지.
- 본문에서 제외한 메모리·제어·양자화·전송 세부와 정확한 Waveform 후보 구간은 7-2~7-5에 원문 보존. 본문에는 1/5/6 cycles 제어 요약과 소요 cycles만 남김.
- 두 문서의 상대 링크 73개 존재·표 열 수 일치 및 `git diff --check` 확인. Markdown 두 파일만 변경, 새 실행·코드 변경·Figure 제작 없음.
- 확인 필요 사항 유지: FC2/FC3 동일 주소의 Output/Input 파형, Output Spatial Reuse 정의의 강의 대조, 최종 NPZ/HEX/WDB/DCP 확보, Input/Weight/Output F 선정 근거, Design Runs 대체 여부 및 표지 정보. 이번 수정에서 해결·검증 완료로 바꾸지 않음.
- 사용자 검토 후 중지. 실제 Figure 첨부·제작과 Accuracy 구현/10,000장 실행 등 후속 작업은 별도 승인 전 진행하지 않음.

## 8. 문장형 Markdown 보고서 작성 및 자체 검토 (2026-12-06)

### 8-1. 최신 승인 범위와 산출물

- 기준 HEAD `afd807572fb1f17620b9e6b38d9d84c9c0ab20ba`. 사용자가 1차 내용 검토 완료 후 문장형 Markdown 작성을 명시적으로 승인했다. 기존 단계표의 Figure 첨부 중심 Stage 2 대신 **이번에는 문장형 Markdown 작성만** 수행한다. 이후 DOCX/캡처/실험 승인이 포함된 것으로 해석하지 않음.
- `00_docs/final_project/FINAL_REPORT.md` 신규 생성. 검토 완료된 `FINAL_REPORT_DRAFT.md`는 보존하고 수정하지 않음. 본 리뷰에 확인 필요 사항·작업 자료·자체 검토 결과를 별도 기록.
- 항목 번호·제목·1-B 담당 및 4-A/4-B 구성·5-A의 여섯 분석 순서·6번 역할 유지. 4-A의 기존 캡처 항목은 각각의 소제목과 Caption으로 풀어 표시.
- 기술적 키워드를 연결된 한국어 기술 보고서 문장으로 전환. 최소 Bit Width는 16/18/25/25/23-bit 및 실제 32-bit 구현을 문장으로 설명. 폭 선정 당시 의도·4×4/순차 Comparator의 역사적 선택 이유는 검증된 사실로 추가하지 않음.
- 본문에서 작업용 Figure 표·제작 지침·evidence 경로·미확인 태그·Git/실행 로그를 제외. Figure 번호와 Caption만 배치하며 실제 이미지는 삽입하지 않음. 기존 초안의 Figure별 경로는 초안과 7-4에 보존.
- 3-D는 기존 Accuracy 빈 표 및 Terminal Caption만 표시. 실제 Accuracy/정답 수·Terminal 이미지는 공란. 4번은 소제목·캡처 Caption만 유지하며 환경/자원/Timing/Power의 상세 문장과 수치는 작성하지 않음. 기존 측정 범위·OOC/Power 한계·환경은 0~7절 및 구현 증빙에 유지.
- 새 Figure/캡처·DOCX·시뮬레이션·합성·배치배선·MNIST Accuracy 검증 및 RTL/Tester/TB/Python 코드 변경 없음. 이번 요청에 따른 commit/push 없음.

### 8-2. 초안 대비 내용 대응 검토

| 항목 | 문장형 반영 | 검토 판단 |
|---|---|---|
| 1-A | GEMV·설정 변경, Top 내/외부 제어, 4×4/shared input, signed Packing, Output Stationary, A/B, FC3 Padding·ARGMAX 제외 | 초안의 구조·사양 표 유지 |
| 1-B-1 | 7 Banks·용량·Weight/Bias 배치·A/B 충돌 방지·Read Latency·owner MUX | BMG/Reset/비활성 세부 재도입 없음 |
| 1-B-2 | Bias Alignment·유효 누산·별도 Result·중첩·후처리·32-bit 범위, 실제 SRAM read-data 기반 ARGMAX·13 cycles | 최소 폭 표만 문장으로 전환. 과거 선정 의도 단정 없음 |
| 1-B-3 | Input/Product/Partial Sum Register, signed extension·Valid, 16 MACs/cycle·160 bits/cycle, DMA 양방향·4 Byte 증가·N+2 | 새로운 Pipeline/동작 추가 없음 |
| 1-B-4 | 설정·그룹 Counter·주소 생성 표, 1/5/6 cycles 제어, Top 연결 | 세부 R+3/4·경계 타이밍은 작업 참고에 유지 |
| 2-A | 모델·약어·FXP 해석·Fractional Bits 표·검증된 Bias 범위 선정 설명 | 상세 반올림·누산 F/Shift 숫자 및 미확인 최적성 주장 없음 |
| 2-B | Weight/Input/Golden의 생성·Packing·주소 계산·코드 예제·Golden 표/FC3 기대값 | 실제 HEX 줄 재확인은 미완료. 주소 대응은 배치 계산으로 표현하고 직접 파일 확인 완료로 서술하지 않음 |
| 2-C | 외부 DMEM 초기화·DMA 설정·Memory Map·LOAD/STORE·656 B 레코드·TB/Python 비교 | 내부 Weight offset0/Timer/SW/$fdisplay/내부 추출 설명 재도입 없음 |
| 3-A~C | ID0/label7, CPU integer Golden, 두 적재 방식의 기존 일치 결과, 레이어별 전송/연산 cycles·일치 수·ARGMAX | Accuracy/새 실행과 구분. 전송 수치와 검증 개수 유지 |
| 3-D | Accuracy 빈 표·GPU/RTL Terminal Caption | 구현/실행·진행 출력/저장 계약은 8-3 및 기존 CONTENT_PLAN에 보존 |
| 4 | 전체/팀원별 Schematic, Device/Resource/Timing/Power의 캡처 제목·Caption | 상세 작성·실제 첨부 보류. Design Runs 미해결 상태 유지 |
| 5-A | 연계 설계·Reuse/BW, Cycle/활용률 표·원인 표·FC3 Lane 분석, 간결한 Roofline, 범용성 | 내부 BW 분석 경계·단일 이미지 검증·미검증 확장 구분 |
| 5-B/C | SRAM Weight 순차 재사용/병렬 공유 부재, 용량·Padding·배타적 DMA, 미구현 개선 여섯 방향 | 개선 효과는 가능성. 타 설계 대비 성능 우위 단정 없음 |
| 6 | 팀원 이름·역할 표 | 초안의 확정 역할 그대로 유지, 미확인 학번 임의 기입 없음 |

기존 초안의 Figure 제작 표에서만 쓰던 대표 Word(`00060201`, `FDD2DEFC`, 최종 `000002EF` 등), 파형 신호·표식·정확한 구간·현재 출력 형식은 캡처용 참고 자료에 남긴다. 본문은 데이터 준비/검증 결과 설명에 필요한 예제와 캡션만 사용하며, 아직 없는 이미지에서 값을 확인했다고 쓰지 않는다.

### 8-3. Accuracy의 최종 구현·출력·저장 계약 보존

아래는 초안의 계약 원문이다. 문장형 본문 3-D에서 제외한 작업 사항이며, 이번에 구현하거나 실행한 내용이 아니다. Python GPU·Vivado Terminal의 상세 예상 형식도 기존 `REPORT_CONTENT_PLAN.md` 3-D에서 유지한다.

최종 단계 출력·저장 계약(이번에는 미구현):

1. 동일 Checkpoint·전처리·순서의 MNIST test 10,000장. Python FP32/FXP 모두 CUDA 실행, FXP는 RTL wrap/shift/saturation의 정수 정확성 확인. 불가하면 제약 보고·사용자 결정 요청. Python 중간 진행 출력 없이 최종 정확도·정답 수 표시.
2. TB가 `labels.hex`를 별도 Label Memory로 읽고 외부 DMEM의 이미지별 실제 ARGMAX와 직접 비교·정답 수 누적. 결과 순서·비교 시점·중복/누락/X·반복 실행·주소/메모리·Counter 범위 사전 검토. DUT 변경 없이 Tester/TB/소프트웨어 변경 우선.
3. 개별 이미지 비교값 출력 없음. 1%(100장)마다 같은 줄 갱신, 10%(1,000장)마다 줄 확정. CR/flush 미지원이면 10%마다 출력. 완료 이미지 수·누적 GEMM+ARGMAX Compute Cycles(64-bit 이상)·실제 Wall-clock Runtime 표시. DMA/외부 명령 제어 제외, `$time`을 Runtime으로 사용하지 않음.
4. 종료 후 DMEM ARGMAX 파일 보존. Python에서 RTL prediction 자동 cross-compare는 추가하지 않음. 원본 로그와 재구성 출력 구분.
5. `labels.hex`, `rtl_predictions.hex`, `fp32_predictions.hex`, `fxp_predictions.hex`: 동일 순서, 각각 10,000개 32-bit Words. `rtl_metrics.json`: 진행별 누적 cycles/host Runtime·최종 결과·측정 기준. 원본 `xsim.log`, Python 로그, Dataset/Checkpoint 해시·설정·이미지 순서 Metadata 보존.

### 8-4. 자체 검토 결과와 미완성 항목

| 검토 기준 | 확인 결과 |
|---|---|
| 초안 보존 | `git diff --quiet -- FINAL_REPORT_DRAFT.md` 정상 종료. 기존 초안 변경 없음 |
| 항목·구성 | 초안의 37개 제목·소제목을 모두 유지. 4-A의 기존 표 항목은 추가 소제목으로 구분 |
| 표·수치 | 유지 대상 데이터 표 13개가 초안과 동일. 최소 Bit Width 표는 문장으로 전환. 각 레이어의 전송량·소요 cycles·일치 개수·ARGMAX 및 분석 수치를 본문과 대조 |
| Figure | 번호·Caption 52개, 번호 중복 없음. 실제 이미지·경로·제작 지침 본문 미포함 |
| 3-D / 4 | Accuracy 표의 결과 칸 공란, Terminal은 Caption만 유지. 4번은 제목·캡처 Caption 외 상세 본문 없음 |
| 표현 오류 | MAC 부분합 생성/별도 누산, 16-bit 곱/32-bit 경로, SRAM read-data 유지, 주소 계산/실제 HEX 재검사, 엔진 cycles/전체 추론 시간 구분 확인 |
| 중복 설명 | 1번 구조·동작, 2번 데이터 준비·전송, 3번 검증 사실, 5번 분석으로 설명 목적 구분. SRAM 배치·Packing/재사용 등 연결에 필요한 요약만 반복 |
| 주장 범위 | 역사적 설계 의도·다른 설계 대비 성능 우위 추가 없음. 큰 모델·분할·Matmul/Conv·여섯 개선 방향은 미검증 가능성으로 표현 |
| 문서 형식·범위 | 본문 개괄식 bullet·작업 메모·불확실성 태그 없음. 표 열 수·불필요한 줄끝 공백 검사 및 `git diff --check` 통과. 새 실행·코드 변경 없음 |

- 자체 검토에서 주요 기술 내용의 새 누락·수치 변경은 발견하지 않았다. 작업 메타데이터·3-D 구현 계약·4번 상세 작성은 사용자 결정에 따라 본문에서 제외하고 초안/본 리뷰에 보존했다. Figure가 실제 삽입된 제출 완성본이라는 의미는 아니다.
- **FC2/FC3 Input 파형:** 동일 Bank·주소의 이전 Output write와 다음 Input read를 대응시킨 실제 패널 선정은 미완료. 본문 Caption은 필요한 최종 내용을 지정한 것이며 캡처 완료 주장이 아님.
- **Output Spatial Reuse:** 표의 기존 값 4를 유지하고 네 곱의 reduction이라는 해석 경계를 설명. 강의 자료와의 최종 정의·표현 대조는 이후 Figure 단계에서 필요하며 이번에 해결된 항목으로 바꾸지 않음.
- **원본 증빙:** 최종 NPZ/HEX/WDB/DCP 미확보 상태, FP32/FXP 전체 8×8 출력·실제 HEX 줄 재확인, Terminal/Device/XDC/Timing/Power 캡처와 Design Runs 대체 여부는 기존 검토 목록 유지.
- **선정 근거·표지:** Input/Weight/Output F 최종 선정 과정 및 당시 4×4·32-bit·순차 Comparator 선택 의도는 여전히 미확인. 팀 번호·학번은 확정하지 않고 본문에 임의 기입하지 않음.
- 이번 범위는 문장형 Markdown 작성으로 종료. 사용자 검토와 별도 승인 전 DOCX·Figure 제작·캡처·Accuracy 구현/실행 및 다음 단계로 진행하지 않음.

## 9. 제출용 본문 정리 (2026-12-06)

### 9-1. 최신 사용자 결정 및 변경 범위

- 사용자가 문장형 보고서를 검토한 뒤 제출 본문과 Figure 제작용 참고 정보를 더 엄격하게 구분하도록 확정했다. 기존 8절의 표 13개·5-A 소제목 유지 결정 중 이번 요청과 다른 부분은 이 절의 기준으로 갱신한다.
- 수정 파일은 `FINAL_REPORT.md`와 본 리뷰뿐이며 `FINAL_REPORT_DRAFT.md`는 보존. 3-D/4/6과 Figure Caption 전체는 수정 전 문서와 동일하게 유지한다.
- 1-A 설계 사양 표·GEMM 주소 생성 표·Golden HEX 줄 번호 표·Memory Map 표·FC3 그룹별 분석 표·개선 방향 표를 본문에서 제외한다. SRAM 용량·Fractional Bits·Accuracy 공란·5-A의 세 분석 표·역할 표는 유지한다.
- 5-A의 ①~⑥ 추가 번호/소제목을 제거하고 연계 설계→Reuse/BW→cycles/활용률→추가 cycles/FC3 Padding→Roofline→범용성 순서의 문단으로 연결한다. FC3의 1,024/256 MAC, 16/8 MACs/cycle, 64/32 cycles, 100%/50%, 80/96/9/105 cycles 및 83.33%/91.43%/76.19% 계산 결과는 문장으로 유지한다.
- 구체적인 데이터·HEX·주소·Offset·결과 레코드 크기, 최대 정수값 계산 등은 아래와 기존 초안에 보존하고 본문에서 반복하지 않는다. 2-B는 항목별 데이터 추출·양자화·Packing·HEX 저장 과정 두 문단으로 정리한다.
- 2-C는 DMA LOAD/STORE 및 외부 DMEM의 TB 비교를 설명한다. Activation Output은 DMA STORE로 회수하지만 ARGMAX Index는 외부 제어로 별도 기록한다고 구분한다. 실제 SW 구현 세부는 기존 7-3에 유지하고 본문에는 재도입하지 않는다.
- 2-A에는 보고서에서 사용하는 GEMV/DMA/TB 등 약어의 명칭을 보완하되, 새 연산 기능·모델·설계 의도·성능 분석을 추가하지 않는다.
- 5-B는 재사용·Padding·용량/전송·Logic 자원 제약 중심으로 축약한다. 5-C는 기존 여섯 개선 방향을 세 문단으로 통합하며 Output Stationary 유지와 가능성 표현을 따른다. 미측정·미검증·타 가속기 미비교라는 부가 문구를 본문에 반복하지 않는다.
- 실제 Figure 제작·첨부·캡처, DOCX, 시뮬레이션/합성/배치배선, RTL/TB/Python 수정 및 Accuracy 실행 없음. 현재 요청에 따른 commit/push 없음.

### 9-2. 축소한 기술 정보의 보존 위치

| 본문 변경 | 보존 위치 |
|---|---|
| 1-A 사양 표·1-B 최대 정수값/주소 생성 표 | 기존 초안 1-A/1-B 및 아래 원문 보존 |
| FXP 복원식·8-bit Bias F9 설명 | 기존 초안 2-A 및 아래 원문 보존 |
| 2-B의 정수/실수·HEX·주소/줄 번호 예제 | 기존 초안 2-B, 7절의 파형/데이터 참고 및 아래 수정 전 문장 보존 |
| 2-C Memory Map·Offset·656 B 레코드 | 기존 초안 2-C, 7-3 및 아래 원문 보존 |
| 3-B의 개별 Output·HEX와 파형 전달 세부 | 기존 초안 3-B/3-C, 7-4의 같은 주소 패널 검토 및 아래 원문 보존 |
| FC3 그룹별 분석 표·5-C 세부 구현 조건 | 기존 초안 5-A/5-C 및 아래 원문 보존 |
| 5-A 상세 Roofline·지원 범위/미검증 상태 | 기존 0~7절 및 `analysis/` 원자료. 본문에서는 내부 경계/측정점·가능성 표현 유지 |

### 9-3. Figure 및 계산 검토용 기존 정보 (본문 제외)

아래는 이번 수정 전 문장형 문서에서 옮긴 참고 정보이다. 새로운 측정·캡처 결과가 아니며, 파일 가용성·동일 주소 파형·Output Spatial Reuse 정의 등 기존 확인 필요 상태는 그대로이다.

**기존 표: 항목 | 설계 사양**

| 항목 | 설계 사양 |
|---|---|
| 병렬 연산 | 4×4 PE, 최대 16 MACs/cycle |
| 데이터 / 누산 | Signed 8-bit FXP / signed 32-bit Partial Sum·Accumulator |
| SRAM | 7 Banks, logical capacity 470,428 B = 459.4 KiB |
| MAC 피연산자 공급 | Input 32 + Weight 128 = 160 bits/cycle |
| DMA | 연속 전송 구간 최대 32 bits/cycle |

**기존 표: 데이터 | 주소 생성 원리**

| 데이터 | 주소 생성 원리 |
|---|---|
| Input | 그룹 내 순차 증가, 새 그룹에서 시작 위치로 복귀 |
| Weight | 네 Bank가 같은 주소 사용, 그룹을 넘어 순차 증가 |
| Bias | 그룹마다 한 Word read |
| Output | 그룹마다 한 Word 저장, Input과 반대 A/B 사용 |

**기존 표: FC3**

| FC3 | 처음 8 Output (2개 그룹) | 마지막 2 Output (1개 그룹) |
|---|---:|---:|
| 필요한 유효 MAC | 1,024 | 256 |
| 발행 cycle당 유효 MAC | 16 | 8 |
| 연산 발행 cycles | 64 | 32 |
| 발행 중 유효 비율 | 100% | 50% |

**기존 표: 개선 방향**

| 개선 방향 | 방법·기대 효과 | 필요한 조건 / 제약 |
|---|---|---|
| Batch 병렬 처리 | MAC·Accumulator·Activation Buffer 복제, Weight Bank 공유를 통한 Batch 간 Weight Spatial Reuse 확대 가능성 | 추가 Activation 용량/BW·동기 제어, 필요 시 Bias 공급 확대 |
| Input/Weight 데이터 재사용 확대 | 입력 Buffer/cache 및 Weight 보존·공유 공급으로 그룹/Batch 간 재사용 확대 가능성 | 재사용 범위 저장 공간·일정 필요. 작은 Tile은 loop 순서·추가 PSUM 상태 검토, SRAM 상주와 구분 |
| Convolution Adapter 추가 | Window 추출·재배치 경로로 기존 MAC/Accumulator·Weight Banking 재사용 가능성 | Window/stride/padding·Activation 용량·정수 형식 검토 |
| Accumulator Partial Sum 유지·재입력 | 32-bit PSUM 보존·재입력 및 마지막 Tile 후처리로 분할 연산 확장 가능성 | 추가 상태·저장/입력 경로 필요 |
| DMA 전송과 연산 중첩 | 추가 Buffer·Bank별 제어로 다음 데이터 선적재 가능성 | 배타적 owner 확장, Single-port 충돌·BW 검증 |
| DSP 활용 | 기존 곱셈기 DSP mapping으로 LUT 부담 완화 가능성 | 자원·배선·Timing 실제 비교 필요 |

**최소 Bit Width 계산**

Signed 8-bit 전체 범위에서 곱셈 결과를 표현하려면 최소 16-bit가 필요하며, 네 곱의 합에는 최소 18-bit가 필요하다. 최대 양수 곱은 16,384이고 네 곱의 합은 65,536이다. 목표 레이어의 K와 현재 Bias Alignment를 포함해 계산하면 FC1과 FC2의 누산에는 각각 최소 25-bit, FC3에는 최소 23-bit가 필요하다. 실제 구현은 16-bit 곱을 32-bit로 sign extension하고 이후 합산·누산 경로를 32-bit로 구성하므로, 계산한 목표 모델의 Worst-case 범위를 수용한다.

**FXP 해석**

데이터에는 signed 8-bit FXP(Fixed-point) Per-tensor Quantization을 적용한다. FP32 값을 지정된 Fractional Bits(F)의 정수 코드로 양자화하며, 저장 코드는 `2^(−F)`를 곱해 실수로 해석한다. F는 저장 Bit Width와 별개이므로 8-bit Bias에도 F9를 사용할 수 있다.

**FC2 Output 예제**

Weight는 Bank마다 4,096 Words를 적재하며 LOAD에 Bank당 4,098 cycles, 네 Bank 합계 16,392 cycles가 소요된다. Bias는 32 Words로 LOAD에 34 cycles가 소요된다. GEMM은 4,134 cycles, Output STORE는 34 cycles이다. TB에서 Output 128개가 모두 Golden과 일치하였고 mismatch는 0이었다. 첫 네 정수 코드는 [23,62,0,0]이며 Packed Word는 `00003E17`이다.

**2-B-1 기존 추출·Packing 예제**

학습된 PyTorch Checkpoint에서 FC1~FC3의 Weight와 Bias를 추출한 뒤, 지정된 F에 따라 signed 8-bit FXP로 양자화한다. Weight는 Output Row에 따라 네 Bank로 분배하고, 각 Row에서 연속된 네 값을 32-bit Word로 Packing한다. FC3의 마지막 두 Row에는 Weight와 Bias를 Zero Padding한다. 이렇게 준비한 파라미터를 외부 DMEM에 적재할 `dmem.hex`에 배치한다.

Packing은 첫 값을 [7:0], 다음 값을 [15:8]에 저장하는 little-endian byte 순서를 따른다. 예를 들어 FC2 W0의 첫 네 정수 코드 [12,15,2,30]은 `1E020F0C`가 된다. 같은 레이어의 첫 Bias 네 개 [−66,−46,−34,16]은 `10DED2BE`로 저장된다.

DMEM Address는 Bank Base Address, Layer Offset 및 Data Offset(Bytes)의 합으로 계산한다. HEX의 1-based Line 번호는 `(DMEM Address − DMEM Base Address)/4 + 1`이다. 이 배치에서 FC2 W1의 첫 Word 주소는 `0x1001C980 + 0x18800 = 0x10035180`이며 Line 54,369에 대응한다. FC2 W0의 첫 Word는 Line 25,089에 대응한다.

Bank 내 Word Offset은 해당 레이어의 시작을 기준으로 한다. FC2는 한 Row가 128 Words이므로, 같은 Bank에 배치된 Row0와 Row4의 시작 Word Offset은 128만큼 차이 난다.

**2-B-2 기존 Input 예제**

MNIST 픽셀은 `(pixel/255 − 0.1307)/0.3081`로 정규화한 뒤 signed 8-bit FXP F5로 양자화한다. 784개 값을 네 개씩 Packing하여 196 Words를 구성하고 `dmem.hex`에 저장한다.

검증 이미지 ID0의 첫 네 정수 코드는 모두 −14이며, F5로 복원한 값은 각각 −0.4375이다. 이 네 값을 Packing한 Word는 `F2F2F2F2`이다. Input Base Address는 `0x1007288C`이므로 첫 Word는 HEX Line 117,284에 대응하며, 이후 Word마다 Data Offset이 4 Byte씩 증가한다.

FC2와 FC3의 실제 Input은 이전 레이어가 생성한 F2 Output이다. Python Golden에서 추출한 후속 레이어의 Input HEX는 검증과 설명에 사용하며, 실제 가속기에는 이전 RTL Output을 그대로 연결한다.

**2-B-3 기존 Golden 예제**

기대 Output은 양자화된 Input, Weight 및 Bias를 사용하는 독립 Python integer Golden Model로 계산한다. 이 모델은 주소와 Packing에 의존하지 않고 32-bit wrap, Bias Alignment, 선택적 ReLU, Arithmetic Right Shift 및 signed 8-bit Saturation을 반영한다.

기대 결과는 FC1, FC2, FC3 및 ARGMAX 순서로 Packing하여 `golden.hex`에 저장한다. 총 164 Words이며 TB의 결과 비교에 사용한다.

| 기대 결과 | Words | HEX Line(1-based) |
|---|---:|---|
| FC1 | 128 | 1~128 |
| FC2 | 32 | 129~160 |
| FC3 (Padding 포함) | 3 | 161~163 |
| ARGMAX | 1 | 164 |

ID0의 FC3 기대 정수 코드는 [−62,−20,−6,−1,−5,−33,−60,53,−17,2]이다. 이를 F2로 복원하면 [−15.50,−5.00,−1.50,−0.25,−1.25,−8.25,−15.00,13.25,−4.25,0.50]이며, 기대 ARGMAX는 7이다. Padding을 포함한 FC3의 Packed Words는 `FFFAECC2`, `35C4DFFB`, `000002EF`이고, ARGMAX Word는 `00000007`이다.

**2-C 기존 Memory Map·Offset**

검증 환경은 `dmem.hex`를 External DMEM에 적재한다. 외부 제어는 DMA에 Source/Destination Address, Length(Bytes), LOAD/STORE 및 시작 요청을 전달한다. DMA LOAD는 외부의 Input, Weight 및 Bias를 지정된 내부 SRAM으로 옮긴다. Memory Wrapper는 전송 주소로 Bank를 선택하고 Word 주소로 변환한다. 주소와 길이는 Byte 단위이며 4 Byte 정렬된 범위를 사용한다.

| External DMEM | Base Address | Internal SRAM | Base Address |
|---|---|---|---|
| W0 | 0x10000000 | A | 0x80000000 |
| W1 | 0x1001C980 | B | 0x80020000 |
| W2 | 0x10039300 | W0 | 0x80040000 |
| W3 | 0x10055C80 | W1 | 0x80060000 |
| Bias | 0x10072600 | W2 | 0x80080000 |
| Input | 0x1007288C | W3 | 0x800A0000 |
| Result | 0x10072B9C | Bias | 0x800C0000 |

위 표는 단일 이미지 검증의 주소 배치이다. 외부의 각 Weight Bank 영역과 Bias 영역은 FC1, FC2, FC3 순서로 배치한다. Weight의 Layer Offset은 각각 `0`, `0x18800`, `0x1C800` Bytes이고, Bias는 `0`, `0x200`, `0x280` Bytes이다. 내부 SRAM 주소 공간은 Bank 접근을 위한 구분이며, 실제 저장 용량은 Bank별 Word 수에 따른다.


연산 결과는 DMA STORE를 통해 Output이 저장된 A/B Buffer에서 외부 Result 영역으로 전송한다. FC1, FC2 및 FC3의 Result Offset은 각각 0, 512, 640 Bytes이며 ARGMAX 결과 Offset은 652이다. 전체 결과 레코드는 656 Bytes, 즉 164 Words이다.

레이어별 STORE 이후에도 내부 Output은 유지되므로 다음 레이어는 A/B Buffer의 이전 결과를 직접 사용한다. 전체 종료 후 TB는 별도 Golden Memory와 외부 DMEM을 비교하여 FC1 512개, FC2 128개, FC3 10개와 Padding 2개, ARGMAX 1 Word를 검사한다. 결과 파일도 보존하며, 기존 검증에서는 Python이 독립 Reference와 strict 비교를 추가로 수행하였다. DMA의 양방향 접근은 7개 SRAM Bank 모두에 적용된다.

### 9-4. 수정 후 자체 검토 결과

- 본문 표는 총 7개이며 SRAM 용량·Fractional Bits·Accuracy 공란·Reuse/BW·cycles/활용률·추가 cycles 원인·역할 표를 기존 초안과 동일하게 유지했다. 5-A의 표는 지정한 3개뿐이며 ①~⑥ 소제목, FC3 그룹별 표와 5-C 개선 표는 제거했다.
- 1-B의 1/5/6 cycles 제어 관계, 최소 필요 Bit Width와 32-bit 구현, SRAM read-data 기반 ARGMAX, A/B·Weight Banking을 유지했다. 2-A의 복원식/F9 부가 설명 및 2-B/2-C의 구체 주소·HEX 예시는 본문에서 제외했다.
- 2-B-1~3은 각각 두 문단이다. 기존 Figure Caption 52개는 번호·문구·순서를 수정 전과 동일하게 유지했다. 2-C는 Activation Output의 DMA STORE와 ARGMAX의 별도 외부 기록을 구분한다.
- 레이어별 Input/Output, Weight/Bias Word 수, DMA/GEMM cycles, 일치 개수·mismatch0·ARGMAX7과 GEMM/ARGMAX 합계를 대조했다. FC3의 1,024/256 MAC, 64/32 issue cycles, 유효 Lane 차이와 80/96/9/105 cycles, 83.33%/91.43%/76.19% 계산 결과를 문장에 유지했다.
- 5-A의 기존 분석 순서와 내부 BW 경계·Roofline 지표를 유지하고 상세 계산/미비교 문구를 반복하지 않았다. 범용성과 여섯 개선 방향은 가능성으로 표현하며 구현 성과로 바꾸지 않았다. 5-B는 같은 수치·세부 제약을 반복하는 대신 제한 요인을 요약했다.
- 3-D 공란·4번 캡처 자리·6번 내용의 동일성을 확인했다. `FINAL_REPORT_DRAFT.md` 변경 없음, 본문 표 열 수 및 줄끝 공백 검사와 `git diff --check` 통과. 문서 검토이며 새 하드웨어/모델 검증 결과가 아니다.
- 주요 합의 내용의 누락이나 새로운 성능 주장 추가는 발견하지 않았다. 원시 증빙·동일 주소 파형·Output Spatial Reuse 정의·Design Runs·표지 등의 기존 확인 필요 항목은 이번에 해결된 것으로 처리하지 않는다.
- Markdown 정리 후 종료한다. 사용자 승인 전 실제 Figure/DOCX 제작이나 실험·Accuracy 실행 등 다음 단계로 진행하지 않는다.
