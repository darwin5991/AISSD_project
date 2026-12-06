# 보고서 초안 검토 및 후속 자료

이 파일은 보고서 본문이 아니다. `FINAL_REPORT_DRAFT.md`에 합의된 기술 내용과 원본 DOCX의 제목·캡션만 남기고, 이미지 준비 정보와 미확정 사항을 여기로 분리했다. 기존 초안의 근거 경로는 저장소 내 기존 보고서 디렉터리를 기준으로 한다. 이번 작업에서 원시 RTL·실험 파일을 다시 실행하거나 캡처를 제작하지 않았다.

## 1. 반드시 확인할 사항

- **[확인 필요 — 표지]** 팀 번호 및 학번. 이름과 학생별 담당 블록은 대화에서 최종 확정한 순서를 적용했다. 최초 양식의 빈 표지 정보는 임의로 확정하지 않았다.
- **[확인 필요 — 2-A]** 전체 Fractional Bits 선정 과정 및 실제 양자화 비교 결과. 기존 초안에는 Bias F9/F8/F7을 관측 분포의 비포화 표현 범위 기준으로 선택했다고 기록되어 있다. 다른 설정값의 탐색 방법과 최종 선택 이유를 확인한 후 본문에 짧게 보완. 정확도 결과는 3-D Figure에만 반영.
- **[확인 필요 — 1-B]** 4×4 선정 당시 비교 대안, 32-bit 데이터 경로 선정 당시의 근거. 본문은 확인된 구조 및 최소 Bit Width 계산에 따른 효과만 서술하며 설계 당시 대안 비교를 수행했다고 주장하지 않는다. 곱셈 16-bit, 4개 곱의 합 18-bit, FC1/FC2/FC3 누산 25/25/23-bit는 기존 초안의 worst-case 분석값이다. `ARGMAX`는 별도의 내부 Word Register가 아니라 SRAM read-data가 유지되는 구조로 수정했다.
- **[확인 필요 — 5-A]** Output/PSUM Spatial Reuse=4는 4개 곱셈 결과가 하나의 Partial Sum에 기여하는 reduction 기준이다. 강의의 정의와 일치하는지 최종 확인. Temporal Reuse K/4는 누산 경로 기준. Output B/W는 최종 8-bit Output의 평균 쓰기량이며 PSUM의 내부 비트 폭과 구분한다.
- **[확인 필요 — 5-A/5-B]** K/N의 실제 지원 범위, 4개 단위 정렬 조건, A/B 및 Weight/Bias 용량 제약. 더 큰 모델, Matrix Multiplication, Convolution, Batch 및 분할 연산은 실제 검증 범위와 구분. Input Channel 분할 시 중간 8-bit Output을 Bias로 재사용하는 방안은 정밀도 손실·Saturation 가능성을 허용하는 경우에만 검토. 구체적인 구현 사례는 본문에 추가하지 않음.
- **[확인 필요 — Figure/원본]** 기존 초안에 기록된 실제 NPZ/HEX/WDB/DCP 접근 불가 상태는 이번 작업에서 재검증하지 않았다. 원본 확보 후 Figure 제작. 임의 배열값, 시뮬레이션 화면, 합성 결과 및 Accuracy 수치를 생성하여 증빙으로 사용하지 않는다.
- **[사용자 결정 필요 — 4-B-2]** 기존 non-project OOC 결과에는 완료된 Design Runs 행이 없다고 기존 초안에 기록되어 있다. 실제 Design Runs 캡처 확보 여부 또는 실제 utilization report로 대체할지 이미지 검토 단계에서 확인.
- **[보류 — 3-D]** MNIST 10,000장 검증 및 이에 필요한 TB 변경은 최종 단계에서만 수행. 현재 수치 미기입.

## 2. 원본 양식 적용 원칙

- DOCX 원본의 제목, 학생별 구분, Figure 캡션 및 텍스트 칸 순서 유지. 1-A, 1-B 각 학생, 2-A, 2-B 각 소항목, 2-C는 Figure 칸 다음 텍스트 칸. 3-A/B/C는 각각 4개 Figure 칸, 3-D는 1개 Figure 칸. 4-A는 5개, 4-B는 5개 Figure 칸(4-B-3에 2개). 4-B-3의 텍스트 칸은 Negative Slack이 있을 때만 사용. 5-A/B/C는 텍스트 칸만 존재. 6번 역할 표 유지.
- 여러 패널이 필요해도 원본의 해당 Figure 칸 내부에 배치. 추가 Figure 칸, 독립적인 표, 분석 절, 캡션을 생성하지 않는다. 5-A Reuse/Roofline 및 5-C 개선 구조는 본문 텍스트로 설명하고 Figure는 추가하지 않는다.
- 최종 문장형 변환에서도 원본의 본문 칸 밖에 텍스트를 넣지 않는다. Arial/맑은 고딕, 제목 12 pt, 본문 10 pt. Verilog/TB 코드 상세 설명 및 코드 캡처는 별도 제출 파일에 두며 보고서 본문에는 회로의 동작과 검증 방법만 설명.
- 공통 설계 및 검증 환경은 원본 4-B-3의 XDC 캡처에서 주파수를 명시하고, 다른 항목에서 주파수 환산 성능을 반복하지 않음. FPGA/Vivado 환경을 본문에 한 번 넣어야 한다면 1-A 기존 텍스트 칸에 짧게 포함할 수 있음. 기존 기록: Vivado 2025.2 Build 6299465, XSim RTL simulation, Artix-7 `xc7a100tcsg324-1`, BMEM 기반 `accelerator_top` non-project OOC 합성·배치배선, 10 ns(100 MHz). Tester/외부 Instruction Controller는 합성 대상 외부. 기존 OOC의 내부 타이밍 범위와 보드 I/O 검증을 구분.

## 3. Figure 준비 내용

### 1. AI 가속기 구조

- 1-A: 전체 Top 내부의 6개 주요 블록 및 데이터/제어 연결. 학생별 담당 부분 명확하게 구분. 외부 Tester/Instruction Controller 상세 그림 제외.
- 1-B-1: SRAM Bank 구성, 용량, Weight Packing 및 Banking, A/B Buffer와 접근 MUX.
- 1-B-2: Accumulator 4 Lane 및 Single Lane, Bias Alignment·누산·Result Register·후처리, ARGMAX의 SRAM read-data 유지·Byte 선택·Comparator·Max/Index.
- 1-B-3: 4×4 MAC Array 및 Single Lane의 Register 배치, DMA의 읽기/쓰기 및 데이터·주소 보존 경로.
- 1-B-4: 연산 설정, Counter 반복, 주소 생성 및 제어 신호 생성/지연. 세부 FSM 및 신호명 나열 제외.
- 기존 후보: `evidence/01_architecture/architecture.png`, `memory_detail.png`, `accumulator_parallel.png`, `accumulator_lane.png`, `argmax_detail.png`, `mac_parallel.png`, `mac_lane.png`, `dma_detail.png`, `gemm_detail.png`. 기존 이미지도 실제 구현과 최신 역할 분담에 맞는지 2차 검토. Register 위주로 제한적 색상 사용, 3차에서 디자인 통일.

### 2-A. 모델

- 모델 구조 784→512→128→10, FC1 및 FC2 뒤 ReLU, FC3 뒤 ARGMAX. 별도 양자화 설명용 이미지 추가하지 않음.

### 2-B. 데이터 추출 (각 소항목의 기존 Figure 칸 하나 안에 배치)

- **2-B-1**: Python Terminal에서 FC2 Weight Shape(128,512), F7, Weight[0:8,0:8]의 실제 Original FP32 및 Quantized FXP 8×8 행렬을 출력. 양자화 실수값과 해당 8-bit HEX를 같은 위치에 표시(예: 실수값 뒤에 `(0C)` 형식). 바로 아래 4개 Weight Bank별 32-bit Packed HEX를 실제 저장 순서대로 한 Word씩 한 줄에 표시하고, 해당 레이어 시작 기준 Word Offset 및 Weight Index를 병기. 각 Bank는 Row b 및 Row b+4, 열 0:4/4:8의 데이터를 보여주고 그 사이 실제 128 Words 중 나머지는 생략 표시. Bias는 작은 벡터에 동일한 실수값/HEX 비교. 실제 `dmem.hex` 편집기에서 해당 줄 번호와 값을 별도로 캡처. 파일 목록은 원본 양식 요구에 따라 작은 캡처로 함께 표시하되 존재하지 않는 분리 파일을 만들어 목록에 넣지 않음. 주소 계산은 본문의 식으로 설명하며 별도 주소 계산 Terminal 이미지 제외.
- **2-B-2**: Python Terminal에서 실제 MNIST 이미지의 최초 일부 픽셀, 정규화 FP32, Quantized FXP(F5) 실수값+HEX, 32-bit Packed Word/Index 출력. 원본 이미지 자체는 선택. `dmem.hex`의 Input 위치와 실제 줄 번호 캡처. FC2/3 Input은 Python Golden Output을 재사용하는 관계로 설명하며, 해당 검증용 HEX를 가속기의 실제 입력으로 재적재했다고 표시하지 않음. 파일 목록 캡처도 해당 칸 내에 배치.
- **2-B-3**: Python Terminal에서 FXP Golden Output의 실수값+8-bit HEX, 32-bit Packed Word 및 Output Index 출력. FC1/2는 일부, FC3는 전체 10개 및 ARGMAX. 실제 `golden.hex` 파일 줄 번호와 값 캡처. 파일 목록도 해당 칸 내에 배치. FP32 출력과의 별도 비교 및 실제 RTL 출력 비교는 이 Figure에 추가하지 않음.
- **주소 및 저장 근거**: 기존 1장 검증 환경 기준. DMEM Base `0x10000000`; 외부 Weight W0/W1/W2/W3 Base `0x10000000 / 0x1001C980 / 0x10039300 / 0x10055C80`; Bias `0x10072600`, Input `0x1007288C`, Result `0x10072B9C`. 레이어별 Weight Offset `0 / 0x18800 / 0x1C800`, Bias Offset `0 / 0x200 / 0x280`(Byte). FC2 W1의 첫 Word 주소 `0x1001C980 + 0x18800 = 0x10035180`, HEX Line 54,369. FC1 Input 첫 Word line 117,284. Golden HEX는 FC1 1~128, FC2 129~160, FC3 161~163, ARGMAX 164. 실제 원본 줄 직접 확인 후 캡처.
- 기존 근거 후보: `evidence/02_data_extraction/packing_examples.csv`, `files.json`, `results/VERIFICATION_REPORT.md`, 원본 `extracted/original_fp32.npz`, `quantized.npz`, `input/dmem.hex`, `golden.hex`. 기존 CSV 및 로그의 일부 값만으로 전체 행렬을 생성하지 않음.

### 2-C. 메모리 접근

- 하나의 Figure 칸에 외부 DMEM 및 내부 SRAM Memory Map과 DMA 접근 구조 배치. `dmem.hex`→External DMEM↔Top 내부 DMA↔Memory Wrapper(7 Banks), 외부 Src/Dst/Length/Direction 제어 경로, LOAD/STORE 양방향 표시. DMA는 A/B 및 W0~W3, Bias 모두 양방향 접근 가능. 특정 Buffer 전용 LOAD/STORE처럼 그리지 않음.
- 내부 SRAM Base: A `0x80000000`, B `0x80020000`, W0 `0x80040000`, W1 `0x80060000`, W2 `0x80080000`, W3 `0x800A0000`, Bias `0x800C0000`. 외부 주소와 레이어 Offset은 2-B 기록 참고. Result 영역의 FC1/FC2/FC3/ARGMAX Offset은 0/512/640/652 Bytes. 실제 메모리 용량에 비례하는 그림이 아니라 주소 공간 배분을 표시.
- ISA, JSON 및 Instruction 생성 과정, Resident/Layer-wise 비교는 제외.

### 3-A~3-C. 검증 결과 Figure

- 각 레이어의 원래 4칸만 사용: Input 전송, Weight 전송, Computing Waveform, 실제/기대 출력 비교 Terminal. Computing Start와 End는 같은 Computing 칸 내의 두 확대 패널로 표시. FC1의 Output Group 전환은 필요 시 동일한 칸 내부의 추가 패널로만 배치하고 가독성이 부족하면 생략.
- 과제 공지 PDF 19~20페이지의 예시처럼 실제 데이터 읽기와 쓰기, 연산 시작과 종료를 확대하여 확인. Clock, Address, Data, Enable, 관련 Start/Done과 필요한 Valid·Bias 초기화·누산·결과 저장 표시. 관련 없는 신호는 제외. 같은 Word의 읽기/쓰기를 표시선으로 연결.
- FC1 Input: DMEM→A LOAD, 196 Words/198 cycles. FC2 Input: FC1의 B write와 FC2의 B read. FC3 Input: FC2의 A write와 FC3의 A read. 후속 레이어 Input은 외부 재LOAD 아님.
- Weight LOAD는 대표 W0를 캡처: FC1 Bank당 25,088 Words/25,090 cycles, FC2 4,096/4,098, FC3 96/98. 네 Bank 합 100,360/16,392/392 cycles. Bias LOAD 130/34/5, Output STORE 130/34/5 cycles. 필요한 cycle 수는 실제 Figure 내부에서 간단한 표식으로만 표시하고 3번에 새로운 본문 칸을 만들지 않음.
- GEMM cycles 25,222/4,134/105. FC1/2/3의 실제 비교 결과 512/512, 128/128, 10/10 및 Padding 2/2, mismatch 0. ARGMAX 7 일치, 13 cycles. 이는 기존 MNIST test ID0 1장 검증 결과이며 데이터셋 전체 Accuracy가 아님. 기존 비교 기준 Python CPU integer FXP Golden과 GPU FP32를 구분.
- Terminal 비교: 실제 TB의 Golden Memory 비교를 이용. Index·RTL Output·Golden Output·일치 여부, 전체 일치/불일치 개수 표시. FC1/2는 일부 값만, FC3는 유효값 전체 10개와 ARGMAX. 기존 TB의 직접 비교 기능을 재사용하며 출력 형식 개선은 후속 검토.
- 후보: `evidence/gui/fc{1,2,3}_weight_start.png`, `_weight_end.png`, `_compute_start.png`, `_compute_end.png`; FC1 `fc1_input_start.png`, `fc1_input_end.png`, `fc1_group_zoom.png`; FC2/3 `fc2_input_previous_write.png`, `fc3_input_previous_write.png`. 같은 주소의 이전 write/다음 read를 실제 파형으로 확인. `evidence/03_verification/xsim.log` 및 `results/VERIFICATION_REPORT.md` 근거. 실제 캡처와 일치하는 수치만 표시.

### 3-D. Accuracy (최종 단계)

- 원본 Figure 칸 안에 Python GPU Terminal 및 Vivado TB Terminal 2개 배치. 둘 모두 MNIST test 10,000장, 동일 Checkpoint·전처리·이미지 순서 사용. Python FP32/FXP 모두 GPU 실행, FXP 정수 연산 결과가 RTL 규칙과 일치하는지 확인. GPU FXP 실행이 불가능하거나 달라지면 별도 보고하고 임의로 CPU 결과를 GPU라고 표기하지 않음.
- Python Terminal: 최종 결과만 출력. Device, Total Images, FP32/FXP Correct / 10,000, Accuracy, Accuracy Drop(%p). 중간 진행률 불필요.
- Vivado TB Terminal: `labels.hex`를 별도 Label Memory로 읽고 실제 ARGMAX 결과와 비교하여 정답 개수 누적. 개별 이미지의 값은 출력하지 않음. 1%마다 동일 줄 갱신 후 10%마다 확정하는 방식 우선, CR 덮어쓰기 미지원 시 10% 단위 `$display`로 대체. 각 진행률에 완료 이미지 수, 누적 Compute Cycles, 실제 경과 Runtime 표시. 마지막 정답 수, Accuracy, Total Compute Cycles, Avg. Cycles/Image, Simulation Runtime 표시.
- Compute Cycles = GEMM+ARGMAX 연산 구간 합계. DMA·외부 Controller 시간 제외. Runtime은 호스트 Wall-clock 실제 경과 시간으로 측정하며 `$time`을 사용하지 않음. Weight 사전 적재 기반의 compute-only 기준 유지. Counter 폭, 이미지 순서 및 중복·누락·X 값 확인.
- ARGMAX 결과를 외부 DMEM에 이미지 순서대로 저장하고 전체 완료 후 별도 HEX 파일로 추출. Python의 RTL 결과 자동 비교는 수행하지 않음. 추후 파일로 정확도 재계산, 불일치 분석 및 출력 재구성 가능하도록 원본 로그와 분리 보존.
- 보존: `labels.hex`, `rtl_predictions.hex`, `fp32_predictions.hex`, `fxp_predictions.hex`(각 이미지당 32-bit Word 1개, 동일한 순서), `rtl_metrics.json`(진행률별 누적 cycles/실제 Runtime 및 최종 측정), `xsim.log`, Python 로그, 모델/데이터/이미지 순서 확인 자료.

### 4. 실제 구현 결과 (이미지 확보 후 검토)

- 4-A: 공지 PDF 22~24페이지 기준 실제 구현 Schematic의 전체/확대 View를 원본 5칸에 각각 배치. Student 1 Memory Wrapper, Student 2 Accumulator & Postprocess/ARGMAX, Student 3 MAC Array/DMA, Student 4 GEMM Controller 및 Top 담당 부분.
- 4-B-1: Device View 실제 캡처(PDF 28페이지). 4-B-2: Design Runs Resource Usage 실제 캡처(PDF 30페이지). 4-B-3: XDC의 Clock 설정 및 Design Timing Summary 실제 캡처(PDF 32~37페이지), Negative Slack이 있으면 원인 회로를 기존 설명 칸에 기록. 4-B-4: Power Summary 및 Power Breakdown 실제 캡처(PDF 39페이지), vectorless estimate와 실제 측정 전력 구분.
- 기존 근거: `evidence/04_implementation/schematics/`, `evidence/gui/4A_*.png`, `evidence/04_implementation/bmem/routed_utilization.rpt`, `routed_timing_summary.rpt`, `routed_power.rpt`, `06_fpga/constraints/accelerator_top_ooc.xdc`. 이번 단계에서는 이미지 선정 및 추가 합성/실행 없음.

## 4. 진행 순서

1. 현재 개괄식 Draft 사용자 검토 및 미확정 사실 분리 확인.
2. 확정된 텍스트만 보고서용 문장형 MD로 변환하고 동일한 원본 항목 순서·Figure 위치 유지.
3. 실제 캡처·기존 이미지 첨부 및 2차 검토. 필요한 내용이 전달되는지 확인.
4. Figure 디자인 및 표현 통일 후 3차 검토. 원본의 Figure 칸을 추가하지 않음.
5. MNIST 10,000장 검증은 최종 단계에서만 수행하고 실제 결과를 기존 3-D 칸에 반영.

각 단계는 사용자 검토 후 진행하며 자동으로 다음 단계로 넘어가지 않는다.
