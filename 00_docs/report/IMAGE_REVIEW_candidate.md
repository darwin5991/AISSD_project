# Figure 이미지 검토 목록

2026-12-07 · 1차 기술 검토용. 실제 캡처 / 도식 초안 / 보고서 요약표를 구분한다. 본문·기존 증빙·RTL은 수정하지 않았다.

HTML 검토 · [기술 검토 및 미확보 사항](<TECHNICAL_REVIEW_candidate.md>) · 기계 판독 목록

| Figure | 상태 | 이미지/파일 수 |
|---|---|---:|
| [1-A](#figure-1-a) | 초안 준비 | 2 |
| [1-B-1](#figure-1-b-1) | 초안 준비 | 2 |
| [1-B-2a](#figure-1-b-2a) | 준비 | 1 |
| [1-B-2b](#figure-1-b-2b) | 준비 | 1 |
| [1-B-2c](#figure-1-b-2c) | 준비 | 1 |
| [1-B-3a](#figure-1-b-3a) | 준비 | 1 |
| [1-B-3b](#figure-1-b-3b) | 초안 준비 | 2 |
| [1-B-3c](#figure-1-b-3c) | 초안 준비 | 2 |
| [1-B-4](#figure-1-b-4) | 초안 준비 | 2 |
| [2-A](#figure-2-a) | 초안 준비 | 2 |
| [2-B-1a](#figure-2-b-1a) | 준비 | 3 |
| [2-B-1b](#figure-2-b-1b) | 준비 | 9 |
| [2-B-2a](#figure-2-b-2a) | 준비 | 1 |
| [2-B-2b](#figure-2-b-2b) | 준비 | 3 |
| [2-B-3a](#figure-2-b-3a) | 준비 | 1 |
| [2-B-3b](#figure-2-b-3b) | 준비 | 3 |
| [2-Ca](#figure-2-ca) | 초안 준비 | 2 |
| [2-Cb](#figure-2-cb) | 초안 준비 | 2 |
| [3-A-1](#figure-3-a-1) | 부분 확보 | 2 |
| [3-A-2](#figure-3-a-2) | 부분 확보 | 2 |
| [3-A-3](#figure-3-a-3) | 준비 | 1 |
| [3-A-4](#figure-3-a-4) | 준비 | 1 |
| [3-A-5](#figure-3-a-5) | 준비 | 1 |
| [3-A-6](#figure-3-a-6) | 준비 | 1 |
| [3-B-1](#figure-3-b-1) | 부분 확보 | 2 |
| [3-B-2](#figure-3-b-2) | 부분 확보 | 2 |
| [3-B-3](#figure-3-b-3) | 준비 | 1 |
| [3-B-4](#figure-3-b-4) | 준비 | 1 |
| [3-B-5](#figure-3-b-5) | 준비 | 1 |
| [3-C-1](#figure-3-c-1) | 부분 확보 | 2 |
| [3-C-2](#figure-3-c-2) | 부분 확보 | 2 |
| [3-C-3](#figure-3-c-3) | 준비 | 1 |
| [3-C-4](#figure-3-c-4) | 준비 | 1 |
| [3-C-5](#figure-3-c-5) | 부분 확보 | 1 |
| [3-D-1](#figure-3-d-1) | 보류 | 0 |
| [3-D-2](#figure-3-d-2) | 보류 | 0 |
| [4-A-1](#figure-4-a-1) | 부분 확보 | 3 |
| [4-A-2](#figure-4-a-2) | 준비 | 6 |
| [4-A-3a](#figure-4-a-3a) | 준비 | 7 |
| [4-A-3b](#figure-4-a-3b) | 준비 | 5 |
| [4-A-4a](#figure-4-a-4a) | 준비 | 7 |
| [4-A-4b](#figure-4-a-4b) | 준비 | 5 |
| [4-A-5](#figure-4-a-5) | 준비 | 5 |
| [4-B-1](#figure-4-b-1) | 미확보 | 0 |
| [4-B-2](#figure-4-b-2) | 부분 확보 | 4 |
| [4-B-3a](#figure-4-b-3a) | 준비 | 2 |
| [4-B-3b](#figure-4-b-3b) | 부분 확보 | 3 |
| [4-B-4a](#figure-4-b-4a) | 부분 확보 | 3 |
| [4-B-4b](#figure-4-b-4b) | 부분 확보 | 3 |
| [5-A-2](#figure-5-a-2) | 초안 준비 | 2 |
| [5-A-5](#figure-5-a-5) | 초안 준비 | 2 |
| [5-C](#figure-5-c) | 초안 준비 | 2 |

## Figure 1-A

AI 가속기의 전체 구조와 팀원별 설계 영역.

상태: **초안 준비** · 유형: 신규 기술 초안

- Fig_1-A_draft.png

1-A Fig_1-A_draft.png

- [Fig_1-A_draft.svg](<../assets/diagrams/svg/Fig_1-A_draft_candidate.svg>)

**기술 확인**

- Top 내부 6개 주요 블록 및 데이터/제어 연결, 팀원별 영역. Tester/Instruction Controller는 도식에 포함하지 않음.

**추가 수정·캡처**

- 없음

**원본·근거**

- [04_rtl/accelerator_top.sv](<../../04_rtl/accelerator_top.sv>)

## Figure 1-B-1

Memory Wrapper의 SRAM Bank 구성, 접근 경로 및 데이터 Packing.

상태: **초안 준비** · 유형: 신규 기술 초안

- Fig_1-B-1_draft.png

1-B-1 Fig_1-B-1_draft.png

- [Fig_1-B-1_draft.svg](<../assets/diagrams/svg/Fig_1-B-1_draft_candidate.svg>)

**기술 확인**

- 7 single-port banks, 1-cycle read, owner 외부 선택, DMA read 응답 Bank 유지, A/B Ping-pong, Weight/Bias packing.

**추가 수정·캡처**

- 없음

**원본·근거**

- [04_rtl/memory/npu_memory_wrapper.sv](<../../04_rtl/memory/npu_memory_wrapper.sv>)

## Figure 1-B-2a

네 Lane의 Accumulator & Postprocess 구성.

상태: **준비** · 유형: 기존 이미지 재사용

- Fig_1-B-2a.png

1-B-2a Fig_1-B-2a.png


**기술 확인**

- 4 lanes: 각 32-bit Accumulator/Result Register와 후처리, 출력 4×8-bit packing.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/01_architecture/accumulator_parallel.png

## Figure 1-B-2b

단일 Lane의 Bias Alignment, 누산, Result Register 및 후처리 경로.

상태: **준비** · 유형: 기존 이미지 재사용

- Fig_1-B-2b.png

1-B-2b Fig_1-B-2b.png


**기술 확인**

- Bias 8→32 sign extension 및 signed shift, 누산 feedback, 별도 Result Register, ReLU→shift→signed saturation.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/01_architecture/accumulator_lane.png

## Figure 1-B-2c

SRAM read-data를 이용한 ARGMAX의 Byte 선택 및 최댓값 갱신 경로.

상태: **준비** · 유형: 기존 이미지 재사용

- Fig_1-B-2c.png

1-B-2c Fig_1-B-2c.png


**기술 확인**

- 32-bit Word 저장소는 SRAM read-data 출력이며 ARGMAX 내부 Word Register가 아니다. 12-bit Best Record=4-bit index+8-bit score.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/01_architecture/argmax_detail.png

## Figure 1-B-3a

shared input을 사용하는 4×4 MAC Array.

상태: **준비** · 유형: 기존 이미지 재사용

- Fig_1-B-3a.png

1-B-3a Fig_1-B-3a.png


**기술 확인**

- 공유 Input 4×8-bit, Weight 16×8-bit, 4개의 32-bit Partial Sum, Register 경계.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/01_architecture/mac_parallel.png

## Figure 1-B-3b

단일 Output Lane의 곱셈, Register 및 Adder Tree 구성.

상태: **초안 준비** · 유형: 신규 기술 초안

- Fig_1-B-3b_draft.png

1-B-3b Fig_1-B-3b_draft.png

- [Fig_1-B-3b_draft.svg](<../assets/diagrams/svg/Fig_1-B-3b_draft_candidate.svg>)

**기술 확인**

- 곱 16-bit→32-bit sign extension, Product Reg 및 PSUM Reg, Adder 중간 Register 없음.

**추가 수정·캡처**

- 없음

**원본·근거**

- [04_rtl/mac_array/mac_array.sv](<../../04_rtl/mac_array/mac_array.sv>)
- [04_rtl/mac_array/dot_product4.sv](<../../04_rtl/mac_array/dot_product4.sv>)

## Figure 1-B-3c

DMA의 양방향 전송과 주소·데이터 보관 경로.

상태: **초안 준비** · 유형: 신규 기술 초안

- Fig_1-B-3c_draft.png

1-B-3c Fig_1-B-3c_draft.png

- [Fig_1-B-3c_draft.svg](<../assets/diagrams/svg/Fig_1-B-3c_draft_candidate.svg>)

**기술 확인**

- Source read R, data/address capture R+1, destination write R+2, 주소 +4B, LOAD/STORE 양방향.

**추가 수정·캡처**

- 없음

**원본·근거**

- [04_rtl/controller/dma_controller.sv](<../../04_rtl/controller/dma_controller.sv>)

## Figure 1-B-4

GEMM Controller의 연산 설정, Counter·주소 생성 및 고정 지연 제어.

상태: **초안 준비** · 유형: 신규 기술 초안

- Fig_1-B-4_draft.png

1-B-4 Fig_1-B-4_draft.png

- [Fig_1-B-4_draft.svg](<../assets/diagrams/svg/Fig_1-B-4_draft_candidate.svg>)

**기술 확인**

- K/N 순회, 주소 생성, R+1 MAC input, 마지막 R+5 Result/R+6 write, 그룹 gap1.

**추가 수정·캡처**

- 없음

**원본·근거**

- [04_rtl/controller/gemm_controller.sv](<../../04_rtl/controller/gemm_controller.sv>)

## Figure 2-A

MNIST MLP의 FC Layer 구성과 ReLU·ARGMAX 처리 흐름.

상태: **초안 준비** · 유형: 신규 기술 초안

- Fig_2-A_draft.png

2-A Fig_2-A_draft.png

- [Fig_2-A_draft.svg](<../assets/diagrams/svg/Fig_2-A_draft_candidate.svg>)

**기술 확인**

- 784→512 ReLU→128 ReLU→10→ARGMAX. FC3 physical12, valid10 구분.

**추가 수정·캡처**

- 없음

**원본·근거**

- [03_model/src/models.py](<../../03_model/src/models.py>)

## Figure 2-B-1a

FC2 Weight·Bias의 FP32 값, FXP 코드 및 Python의 Bank별 Packing 결과.

상태: **준비** · 유형: 단일 ID0 데이터 신규 재생성, 실제 신규 Terminal 캡처 (기존 로그는 재표시)

- 2-B-1a_weight_terminal.png

2-B-1a 2-B-1a_weight_terminal.png

- 2-B-1a_packing_terminal.png

2-B-1a 2-B-1a_packing_terminal.png

- 2-B-1a_bias_terminal.png

2-B-1a 2-B-1a_bias_terminal.png


**기술 확인**

- 실제 FP32 FC2 Weight(128×512) 전체의 F7 nearest-even/clip 코드와 Bias128개의 F8 코드를 재계산 대조. 표시8×8 및 Bank별 row j/j+4 packed16 Words를 실제 dmem.hex 해당 줄과 대조.
- 실제 conhost의 Python stdout. 새로 재생성한 ID0 실제 Python 출력 텍스트 재표시.
- 실제 conhost의 Python stdout. 새로 재생성한 ID0 실제 Python 출력 텍스트 재표시.
- 실제 conhost의 Python stdout. 새로 재생성한 ID0 실제 Python 출력 텍스트 재표시.

**추가 수정·캡처**

- 없음

**원본·근거**

- 07_runs/npu/final_layerwise_20261207_000315_4db609/manifest.json
- 07_runs/npu/final_layerwise_20261207_000315_4db609/input/dmem.hex
- 07_runs/npu/final_layerwise_20261207_000315_4db609/input/golden.hex
- 07_runs/npu/final_layerwise_20261207_000315_4db609/quantized.npz
- 07_runs/npu/final_layerwise_20261207_000315_4db609/reference.npz
- 07_runs/npu/final_layerwise_20261207_000315_4db609/extracted/original_fp32.npz
- 00_docs/final_project/figure_preparation_20261207/terminal_text/2-B-1a_weight.txt
- 00_docs/final_project/figure_preparation_20261207/terminal_text/2-B-1a_packing.txt
- 00_docs/final_project/figure_preparation_20261207/terminal_text/2-B-1a_bias.txt

## Figure 2-B-1b

외부 DMEM HEX의 FC2 Weight·Bias 배치.

상태: **준비** · 유형: 단일 ID0 데이터 신규 재생성, 실제 신규 파일 편집기 캡처 (Vim)

- 2-B-1b_fc2_w0_vim_editor.png

2-B-1b 2-B-1b_fc2_w0_vim_editor.png

- 2-B-1b_fc2_w1_vim_editor.png

2-B-1b 2-B-1b_fc2_w1_vim_editor.png

- 2-B-1b_fc2_w2_vim_editor.png

2-B-1b 2-B-1b_fc2_w2_vim_editor.png

- 2-B-1b_fc2_w3_vim_editor.png

2-B-1b 2-B-1b_fc2_w3_vim_editor.png

- 2-B-1b_fc2_w0_row4_vim_editor.png

2-B-1b 2-B-1b_fc2_w0_row4_vim_editor.png

- 2-B-1b_fc2_w1_row5_vim_editor.png

2-B-1b 2-B-1b_fc2_w1_row5_vim_editor.png

- 2-B-1b_fc2_w2_row6_vim_editor.png

2-B-1b 2-B-1b_fc2_w2_row6_vim_editor.png

- 2-B-1b_fc2_w3_row7_vim_editor.png

2-B-1b 2-B-1b_fc2_w3_row7_vim_editor.png

- 2-B-1b_fc2_bias_vim_editor.png

2-B-1b 2-B-1b_fc2_bias_vim_editor.png


**기술 확인**

- 실제 dmem.hex의 FC2 W0/W1/W2/W3 및 Bias를 읽기 전용 편집기로 표시. 각 Bank의 첫 Row와 다음 Row(offset128) 위치를 분리해 캡처. 주소/줄 번호는 DATA 대응 표 참조.
- 실제 Vim 편집기의 read-only 모드에서 dmem.hex line 25089를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. HEX는 ASCII word-per-line 형식이며 전용 binary HEX Editor 화면이 아님.
- 실제 Vim 편집기의 read-only 모드에서 dmem.hex line 54369를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. HEX는 ASCII word-per-line 형식이며 전용 binary HEX Editor 화면이 아님.
- 실제 Vim 편집기의 read-only 모드에서 dmem.hex line 83649를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. HEX는 ASCII word-per-line 형식이며 전용 binary HEX Editor 화면이 아님.
- 실제 Vim 편집기의 read-only 모드에서 dmem.hex line 112929를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. HEX는 ASCII word-per-line 형식이며 전용 binary HEX Editor 화면이 아님.
- 실제 Vim 편집기의 read-only 모드에서 dmem.hex line 25217를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. HEX는 ASCII word-per-line 형식이며 전용 binary HEX Editor 화면이 아님.
- 실제 Vim 편집기의 read-only 모드에서 dmem.hex line 54497를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. HEX는 ASCII word-per-line 형식이며 전용 binary HEX Editor 화면이 아님.
- 실제 Vim 편집기의 read-only 모드에서 dmem.hex line 83777를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. HEX는 ASCII word-per-line 형식이며 전용 binary HEX Editor 화면이 아님.
- 실제 Vim 편집기의 read-only 모드에서 dmem.hex line 113057를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. HEX는 ASCII word-per-line 형식이며 전용 binary HEX Editor 화면이 아님.
- 실제 Vim 편집기의 read-only 모드에서 dmem.hex line 117249를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. HEX는 ASCII word-per-line 형식이며 전용 binary HEX Editor 화면이 아님.

**추가 수정·캡처**

- 없음

**원본·근거**

- 07_runs/npu/final_layerwise_20261207_000315_4db609/manifest.json
- 07_runs/npu/final_layerwise_20261207_000315_4db609/input/dmem.hex
- 07_runs/npu/final_layerwise_20261207_000315_4db609/input/golden.hex
- 07_runs/npu/final_layerwise_20261207_000315_4db609/quantized.npz
- 07_runs/npu/final_layerwise_20261207_000315_4db609/reference.npz
- 07_runs/npu/final_layerwise_20261207_000315_4db609/extracted/original_fp32.npz
- 00_docs/final_project/figure_preparation_20261207/data/dmem.hex

## Figure 2-B-2a

MNIST Input의 정규화, FXP 변환 및 32-bit Packing 결과.

상태: **준비** · 유형: 단일 ID0 데이터 신규 재생성, 실제 신규 Terminal 캡처 (기존 로그는 재표시)

- 2-B-2a_input_terminal.png

2-B-2a 2-B-2a_input_terminal.png


**기술 확인**

- 실제 MNIST ID0 pixel과 normalized FP32, F5 decoded FXP/HEX, F2F2F2F2 packing. 첫 nonzero pixel 영역도 별도 출력.
- 실제 conhost의 Python stdout. 새로 재생성한 ID0 실제 Python 출력 텍스트 재표시.

**추가 수정·캡처**

- 없음

**원본·근거**

- 07_runs/npu/final_layerwise_20261207_000315_4db609/manifest.json
- 07_runs/npu/final_layerwise_20261207_000315_4db609/input/dmem.hex
- 07_runs/npu/final_layerwise_20261207_000315_4db609/input/golden.hex
- 07_runs/npu/final_layerwise_20261207_000315_4db609/quantized.npz
- 07_runs/npu/final_layerwise_20261207_000315_4db609/reference.npz
- 07_runs/npu/final_layerwise_20261207_000315_4db609/extracted/original_fp32.npz
- 00_docs/final_project/figure_preparation_20261207/terminal_text/2-B-2a_input.txt

## Figure 2-B-2b

외부 DMEM HEX에 저장된 Input Activation.

상태: **준비** · 유형: 단일 ID0 데이터 신규 재생성, 실제 신규 파일 편집기 캡처 (Vim)

- 2-B-2b_input_vim_editor.png

2-B-2b 2-B-2b_input_vim_editor.png

- 2-B-2b_input_vim_editor_v2.png

2-B-2b 2-B-2b_input_vim_editor_v2.png

- 2-B-2b_input_nonzero_vim_editor.png

2-B-2b 2-B-2b_input_nonzero_vim_editor.png


**기술 확인**

- dmem.hex line117284~117285, DMEM0x1007288C/0x10072890의 실제 Word F2F2F2F2를 Python packing과 대조.
- 실제 Vim 편집기의 read-only 모드에서 dmem.hex line 117284를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. HEX는 ASCII word-per-line 형식이며 전용 binary HEX Editor 화면이 아님.
- 실제 Vim 편집기의 read-only 모드에서 dmem.hex line 117284를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. HEX는 ASCII word-per-line 형식이며 전용 binary HEX Editor 화면이 아님.
- 실제 Vim 편집기의 read-only 모드에서 dmem.hex line 117334를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. HEX는 ASCII word-per-line 형식이며 전용 binary HEX Editor 화면이 아님.

**추가 수정·캡처**

- 없음

**원본·근거**

- 07_runs/npu/final_layerwise_20261207_000315_4db609/manifest.json
- 07_runs/npu/final_layerwise_20261207_000315_4db609/input/dmem.hex
- 07_runs/npu/final_layerwise_20261207_000315_4db609/input/golden.hex
- 07_runs/npu/final_layerwise_20261207_000315_4db609/quantized.npz
- 07_runs/npu/final_layerwise_20261207_000315_4db609/reference.npz
- 07_runs/npu/final_layerwise_20261207_000315_4db609/extracted/original_fp32.npz
- 00_docs/final_project/figure_preparation_20261207/data/dmem.hex

## Figure 2-B-3a

Python Golden Model의 레이어별 기대 Output과 ARGMAX.

상태: **준비** · 유형: 단일 ID0 데이터 신규 재생성, 실제 신규 Terminal 캡처 (기존 로그는 재표시)

- 2-B-3a_golden_terminal.png

2-B-3a 2-B-3a_golden_terminal.png


**기술 확인**

- 독립 integer Golden의 FC1/FC2 첫8개, FC3 전체10개 및 pad2=0, ARGMAX7. Golden과 DUT actual은 별도 출처로 유지.
- 실제 conhost의 Python stdout. 새로 재생성한 ID0 실제 Python 출력 텍스트 재표시.

**추가 수정·캡처**

- 없음

**원본·근거**

- 07_runs/npu/final_layerwise_20261207_000315_4db609/manifest.json
- 07_runs/npu/final_layerwise_20261207_000315_4db609/input/dmem.hex
- 07_runs/npu/final_layerwise_20261207_000315_4db609/input/golden.hex
- 07_runs/npu/final_layerwise_20261207_000315_4db609/quantized.npz
- 07_runs/npu/final_layerwise_20261207_000315_4db609/reference.npz
- 07_runs/npu/final_layerwise_20261207_000315_4db609/extracted/original_fp32.npz
- 00_docs/final_project/figure_preparation_20261207/terminal_text/2-B-3a_golden.txt

## Figure 2-B-3b

레이어별 기대 결과를 저장한 Golden HEX.

상태: **준비** · 유형: 단일 ID0 데이터 신규 재생성, 실제 신규 파일 편집기 캡처 (Vim)

- 2-B-3b_golden_end_vim_editor.png

2-B-3b 2-B-3b_golden_end_vim_editor.png

- 2-B-3b_golden_fc2_vim_editor.png

2-B-3b 2-B-3b_golden_fc2_vim_editor.png

- 2-B-3b_golden_fc1_vim_editor.png

2-B-3b 2-B-3b_golden_fc1_vim_editor.png


**기술 확인**

- 실제 golden.hex line1~128/129~160/161~163/164 구조. FC3 마지막4 Words FFFAECC2/35C4DFFB/000002EF/00000007 직접 대조.
- 실제 Vim 편집기의 read-only 모드에서 golden.hex line 161를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. HEX는 ASCII word-per-line 형식이며 전용 binary HEX Editor 화면이 아님.
- 실제 Vim 편집기의 read-only 모드에서 golden.hex line 129를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. HEX는 ASCII word-per-line 형식이며 전용 binary HEX Editor 화면이 아님.
- 실제 Vim 편집기의 read-only 모드에서 golden.hex line 1를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. HEX는 ASCII word-per-line 형식이며 전용 binary HEX Editor 화면이 아님.

**추가 수정·캡처**

- 없음

**원본·근거**

- 07_runs/npu/final_layerwise_20261207_000315_4db609/manifest.json
- 07_runs/npu/final_layerwise_20261207_000315_4db609/input/dmem.hex
- 07_runs/npu/final_layerwise_20261207_000315_4db609/input/golden.hex
- 07_runs/npu/final_layerwise_20261207_000315_4db609/quantized.npz
- 07_runs/npu/final_layerwise_20261207_000315_4db609/reference.npz
- 07_runs/npu/final_layerwise_20261207_000315_4db609/extracted/original_fp32.npz
- 00_docs/final_project/figure_preparation_20261207/data/golden.hex

## Figure 2-Ca

External DMEM과 Internal SRAM의 Memory Map.

상태: **초안 준비** · 유형: 신규 기술 초안

- Fig_2-Ca_draft.png

2-Ca Fig_2-Ca_draft.png

- [Fig_2-Ca_draft.svg](<../assets/diagrams/svg/Fig_2-Ca_draft_candidate.svg>)

**기술 확인**

- External manifest bases, SRAM bank bases, Layer-wise 내부 offset0, Resident layer offset, 결과656B record 구분.

**추가 수정·캡처**

- 없음

**원본·근거**

- [90_scripts/npu/memory_builder.py](<../../90_scripts/program/memory_builder.py>)
- 00_docs/final_project/evidence/05_analysis/bmem_layerwise/manifest.json

## Figure 2-Cb

DMA LOAD/STORE에 의한 데이터 적재·결과 회수 및 TB 비교 과정.

상태: **초안 준비** · 유형: 신규 기술 초안

- Fig_2-Cb_draft.png

2-Cb Fig_2-Cb_draft.png

- [Fig_2-Cb_draft.svg](<../assets/diagrams/svg/Fig_2-Cb_draft_candidate.svg>)

**기술 확인**

- 모든 Bank DMA 양방향 접근, 검증용 STORE, ARGMAX 별도 SW, TB 외부 DMEM 비교.

**추가 수정·캡처**

- 없음

**원본·근거**

- [90_scripts/final_project/run.py](<../../90_scripts/scenarios/run_layerwise.py>)
- [05_tb/npu/final_project_monitor.svh](<../../05_tb/system/final_project_monitor.svh>)

## Figure 3-A-1

FC1 Input의 외부 DMEM 읽기와 내부 Buffer A 쓰기 파형.

상태: **부분 확보** · 유형: 기존 이미지 재사용

- Fig_3-A-1_fc1_input_start.png

3-A-1 Fig_3-A-1_fc1_input_start.png

- Fig_3-A-1_fc1_input_end.png

3-A-1 Fig_3-A-1_fc1_input_end.png


**기술 확인**

- 2026-12-03 기존 Vivado 2025.2 sample ID0 BMEM layerwise WDB 캡처. PNG SHA를 manifest와 대조. 신규 시뮬레이션 아님.

**추가 수정·캡처**

- DMA source 주소/데이터와 목적지 base·write_valid는 보이나 SRAM 측 실제 write enable/address/data가 모두 같은 화면에 없다. se/sw/sa/sd/sr 등 인터페이스를 추가한 캡처 필요.

**원본·근거**

- 00_docs/final_project/evidence/gui/fc1_input_start.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc1_input_start.wcfg
- 00_docs/final_project/evidence/gui/fc1_input_end.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc1_input_end.wcfg
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/gui/capture_spec.json

## Figure 3-A-2

FC1 Weight의 대표 Bank LOAD 파형.

상태: **부분 확보** · 유형: 기존 이미지 재사용

- Fig_3-A-2_fc1_weight_start.png

3-A-2 Fig_3-A-2_fc1_weight_start.png

- Fig_3-A-2_fc1_weight_end.png

3-A-2 Fig_3-A-2_fc1_weight_end.png


**기술 확인**

- 2026-12-03 기존 Vivado 2025.2 sample ID0 BMEM layerwise WDB 캡처. PNG SHA를 manifest와 대조. 신규 시뮬레이션 아님.

**추가 수정·캡처**

- DMA source 주소/데이터와 목적지 base·write_valid는 보이나 SRAM 측 실제 write enable/address/data가 모두 같은 화면에 없다. se/sw/sa/sd/sr 등 인터페이스를 추가한 캡처 필요.

**원본·근거**

- 00_docs/final_project/evidence/gui/fc1_weight_start.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc1_weight_start.wcfg
- 00_docs/final_project/evidence/gui/fc1_weight_end.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc1_weight_end.wcfg
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/gui/capture_spec.json

## Figure 3-A-3

FC1 연산 시작과 SRAM 읽기·MAC 입력·누산 파형.

상태: **준비** · 유형: 기존 이미지 재사용

- Fig_3-A-3_fc1_compute_start.png

3-A-3 Fig_3-A-3_fc1_compute_start.png


**기술 확인**

- 2026-12-03 기존 Vivado 2025.2 sample ID0 BMEM layerwise WDB 캡처. PNG SHA를 manifest와 대조. 신규 시뮬레이션 아님.
- FC1 start c101136, SRAM read 후 MAC valid, Input/Weight word와 Bias/Result 제어 확인.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/gui/fc1_compute_start.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc1_compute_start.wcfg
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/gui/capture_spec.json

## Figure 3-A-4

FC1 마지막 연산과 SRAM 결과 저장·완료 파형.

상태: **준비** · 유형: 기존 이미지 재사용

- Fig_3-A-4_fc1_compute_end.png

3-A-4 Fig_3-A-4_fc1_compute_end.png


**기술 확인**

- 2026-12-03 기존 Vivado 2025.2 sample ID0 BMEM layerwise WDB 캡처. PNG SHA를 manifest와 대조. 신규 시뮬레이션 아님.
- 마지막 read c126352→최종 write c126358, done. GEMM25222 cycles의 기존 증빙.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/gui/fc1_compute_end.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc1_compute_end.wcfg
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/gui/capture_spec.json

## Figure 3-A-5

FC1 Output Group 전환과 결과 저장·다음 Bias 초기화의 중첩 파형.

상태: **준비** · 유형: 기존 이미지 재사용

- Fig_3-A-5_fc1_group_zoom.png

3-A-5 Fig_3-A-5_fc1_group_zoom.png


**기술 확인**

- 2026-12-03 기존 Vivado 2025.2 sample ID0 BMEM layerwise WDB 캡처. PNG SHA를 manifest와 대조. 신규 시뮬레이션 아님.
- 마지막 read c101333→gap c101334→다음 read c101335, Bias/Result c101338, write c101339.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/gui/fc1_group_zoom.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc1_group_zoom.wcfg
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/gui/capture_spec.json

## Figure 3-A-6

FC1 Output 512개의 Golden 비교 결과.

상태: **준비** · 유형: 실제 신규 Terminal 캡처 (기존 로그는 재표시)

- 3-A-6_comparison_terminal.png

3-A-6 3-A-6_comparison_terminal.png


**기술 확인**

- 보존된 expected/actual 행만 표 형식으로 변환. 실제 전체 비교 수와 mismatch 0 요약 보존. 과거 로그 재표시이며 새 RTL 실행이 아님.
- 실제 conhost의 Python stdout. 기존 2026-12-03 XSim 비교 로그의 표 형식 재표시, 새 시뮬레이션 아님.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/03_verification/xsim.log
- 00_docs/final_project/evidence/05_analysis/bmem_layerwise/comparison.json
- 00_docs/final_project/figure_preparation_20261207/terminal_text/3-A-6_comparison.txt

## Figure 3-B-1

Buffer B의 동일 주소에 대한 FC1 Output 쓰기와 FC2 Input 읽기 파형.

상태: **부분 확보** · 유형: 기존 이미지 재사용

- Fig_3-B-1_fc2_input_previous_write.png

3-B-1 Fig_3-B-1_fc2_input_previous_write.png

- Fig_3-B-1_fc2_compute_start.png

3-B-1 Fig_3-B-1_fc2_compute_start.png


**기술 확인**

- 2026-12-03 기존 Vivado 2025.2 sample ID0 BMEM layerwise WDB 캡처. PNG SHA를 manifest와 대조. 신규 시뮬레이션 아님.

**추가 수정·캡처**

- 기존 FC1 마지막 Output write는 Word 127, 다음 Input 첫 read는 Word 0이다. 같은 주소·Word 대응 증빙으로 사용할 수 없음. 같은 Word write/read 추가 캡처 필요; 최종 WDB 미확보.

**원본·근거**

- 00_docs/final_project/evidence/gui/fc2_input_previous_write.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc2_input_previous_write.wcfg
- 00_docs/final_project/evidence/gui/fc2_compute_start.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc2_compute_start.wcfg
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/gui/capture_spec.json

## Figure 3-B-2

FC2 Weight의 대표 Bank LOAD 파형.

상태: **부분 확보** · 유형: 기존 이미지 재사용

- Fig_3-B-2_fc2_weight_start.png

3-B-2 Fig_3-B-2_fc2_weight_start.png

- Fig_3-B-2_fc2_weight_end.png

3-B-2 Fig_3-B-2_fc2_weight_end.png


**기술 확인**

- 2026-12-03 기존 Vivado 2025.2 sample ID0 BMEM layerwise WDB 캡처. PNG SHA를 manifest와 대조. 신규 시뮬레이션 아님.

**추가 수정·캡처**

- DMA source 주소/데이터와 목적지 base·write_valid는 보이나 SRAM 측 실제 write enable/address/data가 모두 같은 화면에 없다. se/sw/sa/sd/sr 등 인터페이스를 추가한 캡처 필요.

**원본·근거**

- 00_docs/final_project/evidence/gui/fc2_weight_start.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc2_weight_start.wcfg
- 00_docs/final_project/evidence/gui/fc2_weight_end.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc2_weight_end.wcfg
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/gui/capture_spec.json

## Figure 3-B-3

FC2 연산 시작과 Input 공급·누산 파형.

상태: **준비** · 유형: 기존 이미지 재사용

- Fig_3-B-3_fc2_compute_start.png

3-B-3 Fig_3-B-3_fc2_compute_start.png


**기술 확인**

- 2026-12-03 기존 Vivado 2025.2 sample ID0 BMEM layerwise WDB 캡처. PNG SHA를 manifest와 대조. 신규 시뮬레이션 아님.
- FC2 B read 시작, 첫 Input Word00000000, FC1 Output SRAM 재사용. 새 Input DMA LOAD가 아님.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/gui/fc2_compute_start.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc2_compute_start.wcfg
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/gui/capture_spec.json

## Figure 3-B-4

FC2 마지막 연산과 Buffer A 결과 저장·완료 파형.

상태: **준비** · 유형: 기존 이미지 재사용

- Fig_3-B-4_fc2_compute_end.png

3-B-4 Fig_3-B-4_fc2_compute_end.png


**기술 확인**

- 2026-12-03 기존 Vivado 2025.2 sample ID0 BMEM layerwise WDB 캡처. PNG SHA를 manifest와 대조. 신규 시뮬레이션 아님.
- FC2 마지막 read c147483→A write c147489. GEMM4134 cycles의 기존 증빙.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/gui/fc2_compute_end.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc2_compute_end.wcfg
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/gui/capture_spec.json

## Figure 3-B-5

FC2 Output 128개의 Golden 비교 결과.

상태: **준비** · 유형: 실제 신규 Terminal 캡처 (기존 로그는 재표시)

- 3-B-5_comparison_terminal.png

3-B-5 3-B-5_comparison_terminal.png


**기술 확인**

- 보존된 expected/actual 행만 표 형식으로 변환. 실제 전체 비교 수와 mismatch 0 요약 보존. 과거 로그 재표시이며 새 RTL 실행이 아님.
- 실제 conhost의 Python stdout. 기존 2026-12-03 XSim 비교 로그의 표 형식 재표시, 새 시뮬레이션 아님.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/03_verification/xsim.log
- 00_docs/final_project/evidence/05_analysis/bmem_layerwise/comparison.json
- 00_docs/final_project/figure_preparation_20261207/terminal_text/3-B-5_comparison.txt

## Figure 3-C-1

Buffer A의 동일 주소에 대한 FC2 Output 쓰기와 FC3 Input 읽기 파형.

상태: **부분 확보** · 유형: 기존 이미지 재사용

- Fig_3-C-1_fc3_input_previous_write.png

3-C-1 Fig_3-C-1_fc3_input_previous_write.png

- Fig_3-C-1_fc3_compute_start.png

3-C-1 Fig_3-C-1_fc3_compute_start.png


**기술 확인**

- 2026-12-03 기존 Vivado 2025.2 sample ID0 BMEM layerwise WDB 캡처. PNG SHA를 manifest와 대조. 신규 시뮬레이션 아님.

**추가 수정·캡처**

- 기존 FC2 마지막 Output write는 Word 31, 다음 Input 첫 read는 Word 0이다. 같은 주소·Word 대응 증빙으로 사용할 수 없음. 같은 Word write/read 추가 캡처 필요; 최종 WDB 미확보.

**원본·근거**

- 00_docs/final_project/evidence/gui/fc3_input_previous_write.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc3_input_previous_write.wcfg
- 00_docs/final_project/evidence/gui/fc3_compute_start.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc3_compute_start.wcfg
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/gui/capture_spec.json

## Figure 3-C-2

FC3 Weight의 대표 Bank LOAD 파형.

상태: **부분 확보** · 유형: 기존 이미지 재사용

- Fig_3-C-2_fc3_weight_start.png

3-C-2 Fig_3-C-2_fc3_weight_start.png

- Fig_3-C-2_fc3_weight_end.png

3-C-2 Fig_3-C-2_fc3_weight_end.png


**기술 확인**

- 2026-12-03 기존 Vivado 2025.2 sample ID0 BMEM layerwise WDB 캡처. PNG SHA를 manifest와 대조. 신규 시뮬레이션 아님.

**추가 수정·캡처**

- DMA source 주소/데이터와 목적지 base·write_valid는 보이나 SRAM 측 실제 write enable/address/data가 모두 같은 화면에 없다. se/sw/sa/sd/sr 등 인터페이스를 추가한 캡처 필요.

**원본·근거**

- 00_docs/final_project/evidence/gui/fc3_weight_start.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc3_weight_start.wcfg
- 00_docs/final_project/evidence/gui/fc3_weight_end.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc3_weight_end.wcfg
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/gui/capture_spec.json

## Figure 3-C-3

FC3 연산 시작과 Input 공급·누산 파형.

상태: **준비** · 유형: 기존 이미지 재사용

- Fig_3-C-3_fc3_compute_start.png

3-C-3 Fig_3-C-3_fc3_compute_start.png


**기술 확인**

- 2026-12-03 기존 Vivado 2025.2 sample ID0 BMEM layerwise WDB 캡처. PNG SHA를 manifest와 대조. 신규 시뮬레이션 아님.
- FC3 A read 시작, 첫 Input Word00003E17, FC2 Output 재사용.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/gui/fc3_compute_start.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc3_compute_start.wcfg
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/gui/capture_spec.json

## Figure 3-C-4

FC3 마지막 연산과 Buffer B 결과 저장·완료 파형.

상태: **준비** · 유형: 기존 이미지 재사용

- Fig_3-C-4_fc3_compute_end.png

3-C-4 Fig_3-C-4_fc3_compute_end.png


**기술 확인**

- 2026-12-03 기존 Vivado 2025.2 sample ID0 BMEM layerwise WDB 캡처. PNG SHA를 manifest와 대조. 신규 시뮬레이션 아님.
- FC3 마지막 read c148460→B write c148466, Word000002EF. GEMM105 cycles.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/gui/fc3_compute_end.png
- 00_docs/final_project/figure_preparation_20261207/presets/fc3_compute_end.wcfg
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/gui/capture_spec.json

## Figure 3-C-5

FC3 Output 10개·Padding 2개 및 ARGMAX의 Golden 비교 결과.

상태: **부분 확보** · 유형: 실제 신규 Terminal 캡처 (기존 로그는 재표시)

- 3-C-5_comparison_terminal.png

3-C-5 3-C-5_comparison_terminal.png


**기술 확인**

- 보존된 expected/actual 행만 표 형식으로 변환. 실제 전체 비교 수와 mismatch 0 요약 보존. 과거 로그 재표시이며 새 RTL 실행이 아님.
- 실제 conhost의 Python stdout. 기존 2026-12-03 XSim 비교 로그의 표 형식 재표시, 새 시뮬레이션 아님.

**추가 수정·캡처**

- FC3 전체 10개 및 Padding 2개의 개별 actual 값이 기존 로그에는 없음(첫8개+전체 요약만 있음). 새 Golden으로 actual을 보충하지 않음. 원본 output dump 복구 또는 단일 BMEM 시뮬레이션 필요.

**원본·근거**

- 00_docs/final_project/evidence/03_verification/xsim.log
- 00_docs/final_project/evidence/05_analysis/bmem_layerwise/comparison.json
- 00_docs/final_project/figure_preparation_20261207/terminal_text/3-C-5_comparison.txt

## Figure 3-D-1

Python GPU의 FP32·FXP MNIST Test Accuracy 비교 결과.

상태: **보류** · 유형: 


**기술 확인**

- 없음

**추가 수정·캡처**

- 사용자 지시: 10,000장 Accuracy 및 전체 데이터셋 추론은 최종 단계까지 보류. 이미지·결과를 생성하지 않음.

**원본·근거**

- 없음

## Figure 3-D-2

RTL MNIST Test Accuracy와 진행률별 Compute Cycles·Runtime.

상태: **보류** · 유형: 


**기술 확인**

- 없음

**추가 수정·캡처**

- 사용자 지시: 10,000장 Accuracy 및 전체 데이터셋 추론은 최종 단계까지 보류. 이미지·결과를 생성하지 않음.

**원본·근거**

- 없음

## Figure 4-A-1

전체 AI 가속기의 Schematic.

상태: **부분 확보** · 유형: 기존 이미지 재사용, 기존 routed PDF 재사용, 기존 routed PDF 래스터화

- Fig_4-A-1_4A_core.png

4-A-1 Fig_4-A-1_4A_core.png

- [Fig_4-A-1_context.pdf](<../assets/schematics/exports/core_overview.pdf>)
- Fig_4-A-1_context.png

4-A-1 Fig_4-A-1_context.png


**기술 확인**

- GUI title routed.dcp, manifest의 final BMEM DCP SHA 및 PDF export_status의 open_checkpoint 출처 확인. 최신 RTL source manifest 대조. 전체/내부 PDF와 원본 GUI 확대 화면을 함께 보존.

**추가 수정·캡처**

- 전체도와 IP별 화면은 확보. 전체도에서 주요 영역을 직접 확대한 추가 GUI 화면은 없음. DCP 복구 후 보완.

**원본·근거**

- 00_docs/final_project/evidence/gui/4A_core.png
- [00_docs/final_project/evidence/04_implementation/schematics/core.pdf](<../assets/schematics/exports/core_overview.pdf>)
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/04_implementation/schematics/export_status.txt

## Figure 4-A-2

Memory Wrapper의 SRAM Bank와 접근 경로 Schematic.

상태: **준비** · 유형: 기존 이미지 재사용, 기존 routed PDF 재사용, 기존 routed PDF 래스터화

- Fig_4-A-2_4A_memory_banks.png

4-A-2 Fig_4-A-2_4A_memory_banks.png

- Fig_4-A-2_4A_bmem_a.png

4-A-2 Fig_4-A-2_4A_bmem_a.png

- [Fig_4-A-2_context.pdf](<../assets/schematics/exports/memory_overview.pdf>)
- [Fig_4-A-2_context.png](<../assets/schematics/Fig_4-A-2_context_candidate.png>)

![4-A-2 Fig_4-A-2_context.png](<../assets/schematics/Fig_4-A-2_context_candidate.png>)

- Fig_4-A-2_full_inside.png

4-A-2 Fig_4-A-2_full_inside.png

- [Fig_4-A-2_full_inside.pdf](<../assets/schematics/exports/memory_inside.pdf>)

**기술 확인**

- GUI title routed.dcp, manifest의 final BMEM DCP SHA 및 PDF export_status의 open_checkpoint 출처 확인. 최신 RTL source manifest 대조. 전체/내부 PDF와 원본 GUI 확대 화면을 함께 보존.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/gui/4A_memory_banks.png
- 00_docs/final_project/evidence/gui/4A_bmem_a.png
- [00_docs/final_project/evidence/04_implementation/schematics/memory.pdf](<../assets/schematics/exports/memory_overview.pdf>)
- 00_docs/final_project/evidence/04_implementation/schematics/details/memory_inside.png
- [00_docs/final_project/evidence/04_implementation/schematics/details/memory_inside.pdf](<../assets/schematics/exports/memory_inside.pdf>)
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/04_implementation/schematics/export_status.txt

## Figure 4-A-3a

Accumulator & Postprocess의 전체 및 단일 Lane Schematic.

상태: **준비** · 유형: 기존 이미지 재사용, 기존 routed PDF 재사용, 기존 routed PDF 래스터화

- Fig_4-A-3a_4A_accumulator_parallel.png

4-A-3a Fig_4-A-3a_4A_accumulator_parallel.png

- Fig_4-A-3a_4A_accumulator_lane.png

4-A-3a Fig_4-A-3a_4A_accumulator_lane.png

- Fig_4-A-3a_4A_accumulator_postprocess.png

4-A-3a Fig_4-A-3a_4A_accumulator_postprocess.png

- [Fig_4-A-3a_context.pdf](<../assets/schematics/exports/accumulator_overview.pdf>)
- [Fig_4-A-3a_context.png](<../assets/schematics/Fig_4-A-3a_context_candidate.png>)

![4-A-3a Fig_4-A-3a_context.png](<../assets/schematics/Fig_4-A-3a_context_candidate.png>)

- Fig_4-A-3a_full_inside.png

4-A-3a Fig_4-A-3a_full_inside.png

- [Fig_4-A-3a_full_inside.pdf](<../assets/schematics/exports/accumulator_inside.pdf>)

**기술 확인**

- GUI title routed.dcp, manifest의 final BMEM DCP SHA 및 PDF export_status의 open_checkpoint 출처 확인. 최신 RTL source manifest 대조. 전체/내부 PDF와 원본 GUI 확대 화면을 함께 보존.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/gui/4A_accumulator_parallel.png
- 00_docs/final_project/evidence/gui/4A_accumulator_lane.png
- 00_docs/final_project/evidence/gui/4A_accumulator_postprocess.png
- [00_docs/final_project/evidence/04_implementation/schematics/accumulator.pdf](<../assets/schematics/exports/accumulator_overview.pdf>)
- 00_docs/final_project/evidence/04_implementation/schematics/details/accumulator_inside.png
- [00_docs/final_project/evidence/04_implementation/schematics/details/accumulator_inside.pdf](<../assets/schematics/exports/accumulator_inside.pdf>)
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/04_implementation/schematics/export_status.txt

## Figure 4-A-3b

ARGMAX의 비교·최댓값 저장 회로 Schematic.

상태: **준비** · 유형: 기존 이미지 재사용, 기존 routed PDF 재사용, 기존 routed PDF 래스터화

- Fig_4-A-3b_4A_argmax.png

4-A-3b Fig_4-A-3b_4A_argmax.png

- [Fig_4-A-3b_context.pdf](<../assets/schematics/exports/argmax_overview.pdf>)
- [Fig_4-A-3b_context.png](<../assets/schematics/Fig_4-A-3b_context_candidate.png>)

![4-A-3b Fig_4-A-3b_context.png](<../assets/schematics/Fig_4-A-3b_context_candidate.png>)

- Fig_4-A-3b_full_inside.png

4-A-3b Fig_4-A-3b_full_inside.png

- [Fig_4-A-3b_full_inside.pdf](<../assets/schematics/exports/argmax_inside.pdf>)

**기술 확인**

- GUI title routed.dcp, manifest의 final BMEM DCP SHA 및 PDF export_status의 open_checkpoint 출처 확인. 최신 RTL source manifest 대조. 전체/내부 PDF와 원본 GUI 확대 화면을 함께 보존.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/gui/4A_argmax.png
- [00_docs/final_project/evidence/04_implementation/schematics/argmax.pdf](<../assets/schematics/exports/argmax_overview.pdf>)
- 00_docs/final_project/evidence/04_implementation/schematics/details/argmax_inside.png
- [00_docs/final_project/evidence/04_implementation/schematics/details/argmax_inside.pdf](<../assets/schematics/exports/argmax_inside.pdf>)
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/04_implementation/schematics/export_status.txt

## Figure 4-A-4a

MAC Array의 전체 및 주요 곱셈·합산 회로 Schematic.

상태: **준비** · 유형: 기존 이미지 재사용, 기존 routed PDF 재사용, 기존 routed PDF 래스터화

- Fig_4-A-4a_4A_mac_parallel.png

4-A-4a Fig_4-A-4a_4A_mac_parallel.png

- Fig_4-A-4a_4A_mac_lane.png

4-A-4a Fig_4-A-4a_4A_mac_lane.png

- Fig_4-A-4a_4A_mac_product.png

4-A-4a Fig_4-A-4a_4A_mac_product.png

- [Fig_4-A-4a_context.pdf](<../assets/schematics/exports/mac_overview.pdf>)
- [Fig_4-A-4a_context.png](<../assets/schematics/Fig_4-A-4a_context_candidate.png>)

![4-A-4a Fig_4-A-4a_context.png](<../assets/schematics/Fig_4-A-4a_context_candidate.png>)

- Fig_4-A-4a_full_inside.png

4-A-4a Fig_4-A-4a_full_inside.png

- [Fig_4-A-4a_full_inside.pdf](<../assets/schematics/exports/mac_inside.pdf>)

**기술 확인**

- GUI title routed.dcp, manifest의 final BMEM DCP SHA 및 PDF export_status의 open_checkpoint 출처 확인. 최신 RTL source manifest 대조. 전체/내부 PDF와 원본 GUI 확대 화면을 함께 보존.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/gui/4A_mac_parallel.png
- 00_docs/final_project/evidence/gui/4A_mac_lane.png
- 00_docs/final_project/evidence/gui/4A_mac_product.png
- [00_docs/final_project/evidence/04_implementation/schematics/mac.pdf](<../assets/schematics/exports/mac_overview.pdf>)
- 00_docs/final_project/evidence/04_implementation/schematics/details/mac_inside.png
- [00_docs/final_project/evidence/04_implementation/schematics/details/mac_inside.pdf](<../assets/schematics/exports/mac_inside.pdf>)
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/04_implementation/schematics/export_status.txt

## Figure 4-A-4b

DMA의 전송 제어와 데이터 경로 Schematic.

상태: **준비** · 유형: 기존 이미지 재사용, 기존 routed PDF 재사용, 기존 routed PDF 래스터화

- Fig_4-A-4b_4A_dma_valid.png

4-A-4b Fig_4-A-4b_4A_dma_valid.png

- [Fig_4-A-4b_context.pdf](<../assets/schematics/exports/dma_overview.pdf>)
- [Fig_4-A-4b_context.png](<../assets/schematics/Fig_4-A-4b_context_candidate.png>)

![4-A-4b Fig_4-A-4b_context.png](<../assets/schematics/Fig_4-A-4b_context_candidate.png>)

- Fig_4-A-4b_full_inside.png

4-A-4b Fig_4-A-4b_full_inside.png

- [Fig_4-A-4b_full_inside.pdf](<../assets/schematics/exports/dma_inside.pdf>)

**기술 확인**

- GUI title routed.dcp, manifest의 final BMEM DCP SHA 및 PDF export_status의 open_checkpoint 출처 확인. 최신 RTL source manifest 대조. 전체/내부 PDF와 원본 GUI 확대 화면을 함께 보존.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/gui/4A_dma_valid.png
- [00_docs/final_project/evidence/04_implementation/schematics/dma.pdf](<../assets/schematics/exports/dma_overview.pdf>)
- 00_docs/final_project/evidence/04_implementation/schematics/details/dma_inside.png
- [00_docs/final_project/evidence/04_implementation/schematics/details/dma_inside.pdf](<../assets/schematics/exports/dma_inside.pdf>)
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/04_implementation/schematics/export_status.txt

## Figure 4-A-5

GEMM Controller의 제어 회로 Schematic.

상태: **준비** · 유형: 기존 이미지 재사용, 기존 routed PDF 재사용, 기존 routed PDF 래스터화

- Fig_4-A-5_4A_gemm_state.png

4-A-5 Fig_4-A-5_4A_gemm_state.png

- [Fig_4-A-5_context.pdf](<../assets/schematics/exports/gemm_overview.pdf>)
- [Fig_4-A-5_context.png](<../assets/schematics/Fig_4-A-5_context_candidate.png>)

![4-A-5 Fig_4-A-5_context.png](<../assets/schematics/Fig_4-A-5_context_candidate.png>)

- Fig_4-A-5_full_inside.png

4-A-5 Fig_4-A-5_full_inside.png

- [Fig_4-A-5_full_inside.pdf](<../assets/schematics/exports/gemm_inside.pdf>)

**기술 확인**

- GUI title routed.dcp, manifest의 final BMEM DCP SHA 및 PDF export_status의 open_checkpoint 출처 확인. 최신 RTL source manifest 대조. 전체/내부 PDF와 원본 GUI 확대 화면을 함께 보존.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/evidence/gui/4A_gemm_state.png
- [00_docs/final_project/evidence/04_implementation/schematics/gemm.pdf](<../assets/schematics/exports/gemm_overview.pdf>)
- 00_docs/final_project/evidence/04_implementation/schematics/details/gemm_inside.png
- [00_docs/final_project/evidence/04_implementation/schematics/details/gemm_inside.pdf](<../assets/schematics/exports/gemm_inside.pdf>)
- 00_docs/final_project/evidence/gui/manifest.json
- 00_docs/final_project/evidence/04_implementation/schematics/export_status.txt

## Figure 4-B-1

배치·배선된 AI 가속기의 Device Utilization Diagram.

상태: **미확보** · 유형: 


**기술 확인**

- 없음

**추가 수정·캡처**

- 실제 Device 탭 캡처 없음. routed DCP도 없어 현재 추가 캡처 불가. 자원 사용 표를 배치 위치 그림으로 대체하지 않음.

**원본·근거**

- 없음

## Figure 4-B-2

AI 가속기의 Resource Usage Report.

상태: **부분 확보** · 유형: 기존 요약 그림 재사용 (GUI 아님), 실제 신규 Terminal 캡처 (기존 로그는 재표시), 실제 신규 파일 편집기 캡처 (Vim)

- 4-B-2_utilization_logic_terminal.png

4-B-2 4-B-2_utilization_logic_terminal.png

- 4-B-2_utilization_memory_terminal.png

4-B-2 4-B-2_utilization_memory_terminal.png

- 4-B-2_utilization_vim_editor.png

4-B-2 4-B-2_utilization_vim_editor.png

- Fig_4-B-2_existing_table.png

4-B-2 Fig_4-B-2_existing_table.png


**기술 확인**

- 최종 BMEM LUT3502, FF1179, RAMB36 104/RAMB18 11=109.5 tiles, DSP0. Inferred M5와 구분.
- 실제 conhost의 Python stdout. 원본 XDC/routed report의 변경 없는 발췌를 실제 콘솔로 표시. Vivado 결과 GUI 패널은 아니므로 보조 후보.
- 실제 conhost의 Python stdout. 원본 XDC/routed report의 변경 없는 발췌를 실제 콘솔로 표시. Vivado 결과 GUI 패널은 아니므로 보조 후보.
- 실제 Vim 편집기의 read-only 모드에서 routed_utilization.rpt line 30를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. Vivado 전용 결과 패널과 구분되는 실제 파일 편집기 화면.

**추가 수정·캡처**

- 기존 그림은 실제 report 기반 요약표로 Vivado GUI 캡처가 아니다. 원본 report와 별도로 보존하며 최종 GUI 화면을 대체한 것으로 완료 처리하지 않음.
- 최종 flow는 non-project OOC여서 완료된 Design Runs 행 없음. final BMEM routed_utilization.rpt의 실제 편집기 화면을 대체 후보로 준비. 신규 합성/배치배선 미실행.

**원본·근거**

- 00_docs/final_project/evidence/04_implementation/resources/resource_comparison.png
- 00_docs/final_project/evidence/04_implementation/bmem/routed_utilization.rpt
- 00_docs/final_project/figure_preparation_20261207/terminal_text/4-B-2_utilization_logic.txt
- 00_docs/final_project/figure_preparation_20261207/terminal_text/4-B-2_utilization_memory.txt
- 00_docs/final_project/figure_preparation_20261207/source_reports/routed_utilization.rpt

## Figure 4-B-3a

XDC의 Clock 설정.

상태: **준비** · 유형: 실제 신규 Terminal 캡처 (기존 로그는 재표시), 실제 신규 파일 편집기 캡처 (Vim)

- 4-B-3a_xdc_terminal.png

4-B-3a 4-B-3a_xdc_terminal.png

- 4-B-3a_xdc_vim_editor.png

4-B-3a 4-B-3a_xdc_vim_editor.png


**기술 확인**

- 실제 XDC: accelerator_clk period10.000ns =100MHz. 예외/완화 제약 없음.
- 실제 conhost의 Python stdout. 원본 XDC/routed report의 변경 없는 발췌를 실제 콘솔로 표시. Vivado 결과 GUI 패널은 아니므로 보조 후보.
- 실제 Vim 편집기의 read-only 모드에서 accelerator_top_ooc.xdc line 2를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. Vivado 전용 결과 패널과 구분되는 실제 파일 편집기 화면.

**추가 수정·캡처**

- XDC 원본 파일·실제 파일 편집기/Terminal 표시 확보. 가이드 예시의 Vivado XDC 편집기와 앱이 다름.

**원본·근거**

- [06_fpga/constraints/accelerator_top_ooc.xdc](<../../06_fpga/constraints/accelerator_top_ooc.xdc>)
- 00_docs/final_project/figure_preparation_20261207/terminal_text/4-B-3a_xdc.txt
- 00_docs/final_project/figure_preparation_20261207/source_reports/accelerator_top_ooc.xdc

## Figure 4-B-3b

Design Timing Summary.

상태: **부분 확보** · 유형: 기존 요약 그림 재사용 (GUI 아님), 실제 신규 Terminal 캡처 (기존 로그는 재표시), 실제 신규 파일 편집기 캡처 (Vim)

- 4-B-3b_timing_terminal.png

4-B-3b 4-B-3b_timing_terminal.png

- 4-B-3b_timing_vim_editor.png

4-B-3b 4-B-3b_timing_vim_editor.png

- Fig_4-B-3b_existing_table.png

4-B-3b Fig_4-B-3b_existing_table.png


**기술 확인**

- Routed Design Timing Summary WNS+0.470ns/WHS+0.161ns, TNS/THS0. OOC 내부 경로 기준. board I/O delay 미지정.
- 실제 conhost의 Python stdout. 원본 XDC/routed report의 변경 없는 발췌를 실제 콘솔로 표시. Vivado 결과 GUI 패널은 아니므로 보조 후보.
- 실제 Vim 편집기의 read-only 모드에서 routed_timing_summary.rpt line 428를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. Vivado 전용 결과 패널과 구분되는 실제 파일 편집기 화면.

**추가 수정·캡처**

- 기존 그림은 실제 report 기반 요약표로 Vivado GUI 캡처가 아니다. 원본 report와 별도로 보존하며 최종 GUI 화면을 대체한 것으로 완료 처리하지 않음.
- 실제 routed report 편집기/Terminal 화면은 확보. DCP 복구 후 Vivado Design Timing Summary 패널을 추가 캡처해야 한다.

**원본·근거**

- 00_docs/final_project/evidence/04_implementation/timing/timing_summary.png
- 00_docs/final_project/evidence/04_implementation/bmem/routed_timing_summary.rpt
- 00_docs/final_project/figure_preparation_20261207/terminal_text/4-B-3b_timing.txt
- 00_docs/final_project/figure_preparation_20261207/source_reports/routed_timing_summary.rpt

## Figure 4-B-4a

Power Summary.

상태: **부분 확보** · 유형: 기존 요약 그림 재사용 (GUI 아님), 실제 신규 Terminal 캡처 (기존 로그는 재표시), 실제 신규 파일 편집기 캡처 (Vim)

- 4-B-4a_power_summary_terminal.png

4-B-4a 4-B-4a_power_summary_terminal.png

- 4-B-4a_power_summary_vim_editor.png

4-B-4a 4-B-4a_power_summary_vim_editor.png

- Fig_4-B-4a_existing_table.png

4-B-4a Fig_4-B-4a_existing_table.png


**기술 확인**

- Routed vectorless/default activity 0.127W=dynamic0.038+static0.089W, confidence Medium. 실측 아님.
- 실제 conhost의 Python stdout. 원본 XDC/routed report의 변경 없는 발췌를 실제 콘솔로 표시. Vivado 결과 GUI 패널은 아니므로 보조 후보.
- 실제 Vim 편집기의 read-only 모드에서 routed_power.rpt line 34를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. Vivado 전용 결과 패널과 구분되는 실제 파일 편집기 화면.

**추가 수정·캡처**

- 기존 그림은 실제 report 기반 요약표로 Vivado GUI 캡처가 아니다. 원본 report와 별도로 보존하며 최종 GUI 화면을 대체한 것으로 완료 처리하지 않음.
- 실제 routed report 편집기/Terminal 화면은 확보. DCP 복구 후 Vivado Power Summary / On-Chip Components 패널을 추가 캡처해야 한다.

**원본·근거**

- 00_docs/final_project/evidence/04_implementation/power/power_summary.png
- 00_docs/final_project/evidence/04_implementation/bmem/routed_power.rpt
- 00_docs/final_project/figure_preparation_20261207/terminal_text/4-B-4a_power_summary.txt
- 00_docs/final_project/figure_preparation_20261207/source_reports/routed_power.rpt

## Figure 4-B-4b

On-Chip Components별 Power 분석.

상태: **부분 확보** · 유형: 기존 요약 그림 재사용 (GUI 아님), 실제 신규 Terminal 캡처 (기존 로그는 재표시), 실제 신규 파일 편집기 캡처 (Vim)

- 4-B-4b_power_breakdown_terminal.png

4-B-4b 4-B-4b_power_breakdown_terminal.png

- 4-B-4b_power_breakdown_vim_editor.png

4-B-4b 4-B-4b_power_breakdown_vim_editor.png

- Fig_4-B-4b_existing_table.png

4-B-4b Fig_4-B-4b_existing_table.png


**기술 확인**

- Clocks0.009/Logic0.009/Signals0.013/BRAM0.007/Static0.089W. 원본 On-Chip Components 확인.
- 실제 conhost의 Python stdout. 원본 XDC/routed report의 변경 없는 발췌를 실제 콘솔로 표시. Vivado 결과 GUI 패널은 아니므로 보조 후보.
- 실제 Vim 편집기의 read-only 모드에서 routed_power.rpt line 58를 열어 캡처. 원본 파일 내용과 실제 줄 번호를 표시. Vivado 전용 결과 패널과 구분되는 실제 파일 편집기 화면.

**추가 수정·캡처**

- 기존 그림은 실제 report 기반 요약표로 Vivado GUI 캡처가 아니다. 원본 report와 별도로 보존하며 최종 GUI 화면을 대체한 것으로 완료 처리하지 않음.
- 실제 routed report 편집기/Terminal 화면은 확보. DCP 복구 후 Vivado Power Summary / On-Chip Components 패널을 추가 캡처해야 한다.

**원본·근거**

- 00_docs/final_project/evidence/04_implementation/power/power_breakdown.png
- 00_docs/final_project/evidence/04_implementation/bmem/routed_power.rpt
- 00_docs/final_project/figure_preparation_20261207/terminal_text/4-B-4b_power_breakdown.txt
- 00_docs/final_project/figure_preparation_20261207/source_reports/routed_power.rpt

## Figure 5-A-2

PE·누산 경로의 Input, Weight 및 Output/PSUM 재사용 관계.

상태: **초안 준비** · 유형: 신규 기술 초안

- [Fig_5-A-2_draft.png](<../assets/diagrams/png/Fig_5-A-2_draft_candidate.png>)

![5-A-2 Fig_5-A-2_draft.png](<../assets/diagrams/png/Fig_5-A-2_draft_candidate.png>)

- [Fig_5-A-2_draft.svg](<../assets/diagrams/svg/Fig_5-A-2_draft_candidate.svg>)

**기술 확인**

- 강의 reuse_01의 Output S-Reuse=동시 reduction iCh 수 정의 대조: 현재4, Temporal K/4. 32-bit PSUM과 8-bit Output 구분.

**추가 수정·캡처**

- 없음

**원본·근거**

- 00_docs/final_project/AISSD_report_codex/references/reuse_01.png
- [04_rtl/mac_array/mac_array.sv](<../../04_rtl/mac_array/mac_array.sv>)

## Figure 5-A-5

내부 Input/Weight 경로의 Roofline과 측정 기반 처리량.

상태: **초안 준비** · 유형: 신규 기술 초안

- [Fig_5-A-5_draft.png](<../assets/diagrams/png/Fig_5-A-5_draft_candidate.png>)

![5-A-5 Fig_5-A-5_draft.png](<../assets/diagrams/png/Fig_5-A-5_draft_candidate.png>)

- [Fig_5-A-5_draft.svg](<../assets/diagrams/svg/Fig_5-A-5_draft_candidate.svg>)

**기술 확인**

- 기존 합의값: peak16, BW20Bytes/cycle, ridge0.8, AI468224/585600, throughput468224/29461. 외부 DMA Roofline이 아님.

**추가 수정·캡처**

- 없음

**원본·근거**

- [00_docs/final_project/FINAL_REPORT.md](<FINAL_REPORT.md>)
- 00_docs/final_project/evidence/05_analysis/bmem_layerwise/measurements.json

## Figure 5-C

Weight Bank를 공유하고 연산 경로를 복제하는 Batch 병렬 처리 개선안.

상태: **초안 준비** · 유형: 신규 기술 초안

- [Fig_5-C_draft.png](<../assets/diagrams/png/Fig_5-C_draft_candidate.png>)

![5-C Fig_5-C_draft.png](<../assets/diagrams/png/Fig_5-C_draft_candidate.png>)

- [Fig_5-C_draft.svg](<../assets/diagrams/svg/Fig_5-C_draft_candidate.svg>)

**기술 확인**

- Weight 공유 및 Batch별 MAC/Accumulator/Activation 복제. 현 구조를 유지하는 미구현 제안, 성능 수치 신규 분석 없음.

**추가 수정·캡처**

- 없음

**원본·근거**

- [00_docs/final_project/AISSD_report_codex/REPORT_CONTENT_PLAN.md](<REPORT_CONTENT_PLAN.md>)
