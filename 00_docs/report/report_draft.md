# AI Semiconductor and System Design — Final Project Report 초안

- 작성 기준: 2026-12-03; 과제 DOCX 번호/제목 유지; 한국어 개괄식 초안
- 팀 번호: ______ / 이름·학번: 최종 확인 필요
- RTL logic 확정: `52edf1a`; 실제 source bytes: manifest
- 필수 결과: MNIST test ID0 1장 기능 검증, BMEM 최종 OOC 구현
- 제출본 DOCX/PDF 및 실제 PPT 제작: 별도 작업
- 증빙 인덱스 / 수동 캡처 가이드

## 1. 설계한 AI 가속기 구조

### 1-A. AI 가속기 전체 구조 (Block Diagram)

전체 구조

- 4×4 INT8 GEMV; 16 multiplier, Input broadcast, Output stationary
- 합성 core: DMA / GEMM Controller / ARGMAX / Memory Wrapper / MAC / Accumulator & Postprocess
- 외부 Tester: IC·ISA·CSR·GPR·timer·IMEM/DMEM 모델; 합성 제외
- 7 SRAM banks / BMEM; fixed synchronous 32-bit interface; sequential owner 방식
- 데이터: Input4×8b + Weight16×8b → Psum4×32b → Output4×8b

### 1-B. 주요 블록별 (학생별) 구조 (Block Diagram)

#### 1-B-1) ______ 학생 담당 블록: MAC Array

MAC

- 입력 4개 broadcast / output lane4개 / 16 signed multiplier
- 입력 register → product register → adder tree/sum register
- Single lane 상세

#### 1-B-2) ______ 학생 담당 블록: Accumulator & Postprocess

Accumulator

- 4×INT32 accumulator / bias alignment / result register
- ReLU → arithmetic shift → signed saturation [−128,127] → little-endian pack
- Lane 상세

#### 1-B-3) ______ 학생 담당 블록: Memory Wrapper

Memory

| Bank | width × depth | bytes |
|---|---:|---:|
| A / B | 32×196 / 32×128 | 784 / 512 |
| W0–W3 (각각) | 32×29280 | 117120 |
| Bias | 32×163 | 652 |
| 합계 | 7 banks | 470428 |

- A/B ping-pong, W lane별 분산, owner bank MUX
- 위 원본 구조 유지; 최종 storage만 Block Memory Generator 전환

#### 1-B-4) ______ 학생 담당 블록: GEMM / DMA / ARGMAX / Top 및 Tester

- GEMM / DMA / ARGMAX
- GEMM IDLE/PREP/RUN/DRAIN; read schedule / R+1/5/6 제어
- DMA 32b/clk pipeline / ARGMAX signed first maximum
- 전체 통합 / ISA Tester / Python quantization·assembly·verification / FPGA 구현
- 팀원 이름과 담당 모듈 매칭: 확인 후 기입, 추정 없음

## 2. Target AI 모델 설명 및 검증용 데이터 추출 방법 및 결과

### 2-A. Target AI 모델 개요

- MNIST 28×28 → FC1 512 → ReLU → FC2 128 → ReLU → FC3 10 → ARGMAX
- 추론 Dropout/Softmax 제외; original checkpoint 유지
- fixed-point Qm.n: m은 부호 포함 정수부, n은 fractional bits

| 설정 | FC1 | FC2 | FC3 |
|---|---|---|---|
| Input | signed INT8 F5 | signed INT8 F2 | signed INT8 F2 |
| Weight / Bias | F7 / F9 | F7 / F8 | F7 / F7 |
| Product·Accumulator fractional | F12 | F9 | F9 |
| Bias shift / Output shift | +3 / 10 | +1 / 7 | +2 / 7 |
| Output / activation | INT8 F2 / ReLU | INT8 F2 / ReLU | INT8 F2 / none |

- offline round-to-nearest ties-to-even + clip INT8
- RTL INT32 wrap / arithmetic shift / saturation; independent Python reference 동일 계약
- preprocessing `(pixel/255−0.1307)/0.3081`

### 2-B. AI 모델 데이터 추출 방법 및 결과

#### 2-B-1) AI 모델 가중치

![Python 값과 실제 HEX](<../assets/report_figures/packing_examples.png>)

- FP32 원본/양자화 Weight·Bias, Input/Output: 최종 run의 `extracted/original_fp32.npz`, `quantized.npz`, `reference.npz`
- HEX 파일 목록·크기·SHA / 원시 예제 CSV
- bank j = output row `4g+j`; word i = input columns `4i..4i+3`
- FC3 output rows10/11 Weight·Bias zero padding

#### 2-B-2) Input Activation (Input Neuron)

| Layer | 설명용 Input HEX | 실제 RTL 입력 |
|---|---|---|
| FC1 | fc1_input.hex / 196 words | 최초 image DMA LOAD → A |
| FC2 | fc2_input.hex / 128 words | 실제 FC1 B output 유지 |
| FC3 | fc3_input.hex / 32 words | 실제 FC2 A output 유지 |

- FC2/3 설명용 Golden input 파일을 DUT에 주입하지 않음
- signed byte 예: FC1 input [−14,−14,−14,−14] → `f2f2f2f2`

#### 2-B-3) 올바른 연산 검증을 위해 추출한 Output Activation (Output Neuron)

- independent integer math → fc1_golden.hex(128word), fc2_golden.hex(32word), fc3_golden.hex(3word)
- 최종 결과 `input/golden.hex`: 164 words (FC1 128 + FC2 32 + FC3 3 + ARGMAX1)
- 예: FC3 [−62,−20,−6,−1] → `fffaecc2`; 실제 DUT output와 비교
- Golden 고정 / DUT 결과로 Reference 생성·마스크 수정 없음

### 2-C. AI 모델 연산을 위해 Input Activation, Weight, Output Activation을 AI 가속기 내부에 저장, 가속기 연산 결과를 읽는 방법

![적재 순서](<../assets/diagrams/png/layerwise_schedule.png>)

1. Input image 784B → A (최초 1회)
2. FC1 W0–W3/Bias LOAD → GEMM A→B → 외부 validation STORE
3. FC2 W0–W3/Bias LOAD → GEMM B→A → 외부 validation STORE
4. FC3 W0–W3/Bias LOAD → GEMM A→B → 외부 validation STORE
5. ARGMAX 첫10개 → index7 → 외부 DMEM SW

- 내부 W/Bias offset0 재사용; 외부 source만 레이어별 slice
- 기존 resident 모드 보존; 두 모드 모두 정상
- 추가 검토(선택): [Memory 상세 및 지원 범위](<../analysis/MEMORY_ANALYSIS.md>)

## 3. AI 가속기를 통한 모델 연산 검증 (GPU 연산과의 비교 결과)

- 실제 비교 기준: 기존 Python CPU integer Golden (GPU FP32 비교로 오인 금지)
- MNIST test ID0 / label7, 유일한 검증 이미지; 반복 실행은 기능·파형·성능 확인용
- 관측: ISA STORE/SW → 외부 DMEM → TB readmemh 및 Python 독립 비교

### 3-A. FC1 연산 결과 (Output Activation, Output Neuron) 비교

![FC1 input](<../assets/report_figures/fc1_input_transfer.png>)
![FC1 weight](<../assets/report_figures/fc1_weight_transfer.png>)
![FC1 compute](<../assets/report_figures/fc1_compute.png>)

- 512/512 match / mismatch0 / 25222 cycles / useful MAC utilization99.4687%

### 3-B. FC2 연산 결과 (Output Activation, Output Neuron) 비교

![FC2 input](<../assets/report_figures/fc2_input_transfer.png>)
![FC2 weight](<../assets/report_figures/fc2_weight_transfer.png>)
![FC2 compute](<../assets/report_figures/fc2_compute.png>)

- 128/128 match / mismatch0 / 4134 cycles / useful MAC utilization99.0808%
- Input 전송 그림: 이전 FC1 output write와 다음 FC2 read; 외부 재LOAD 없음

### 3-C. FC3 연산 결과 (Output Activation, Output Neuron) 비교

![FC3 input](<../assets/report_figures/fc3_input_transfer.png>)
![FC3 weight](<../assets/report_figures/fc3_weight_transfer.png>)
![FC3 compute](<../assets/report_figures/fc3_compute.png>)
![실제 결과 비교](<../assets/report_figures/comparison.png>)

- 유효10/10 + padding2/2 match / mismatch0 / ARGMAX expected7=actual7
- 105 cycles / useful MAC utilization76.1905%, physical issue91.4286%
- 위 event PNG와 별도 실제 GUI 파형29종 확보: 전체 목록·시간·신호

| 실제 GUI | 전체 연산 | 시작 / 입력 | 그룹 경계 | 마지막 read→write |
|---|---|---|---|---|
| FC1 | 25222cycles | Start | 1cycle gap | R+6 |
| FC2 | 4134cycles | B input | 1cycle gap | R+6 |
| FC3 | 105cycles | A input | [1cycle gap](<../assets/report_figures/fc3_group_zoom.png>) | R+6 |

- 원본 WDB/DCP 동일; 실제 Vivado 창 원본 PNG, 선별 신호·시간·커서 WCFG 개별 보존
- events.csv는 posedge 직전 control, GUI cursor는 같은 edge의 NBA 이후 값일 수 있음
- 실제 terminal log: xsim.log; 화면 캡처 자리: **수동 캡처 필요**
- 추가 검토(선택): [Cycle 분석](<../analysis/CYCLE_ANALYSIS.md>), bias load G vs group gap G−1 / residual0

### 3-D. FP32 기반 MNIST 수행 및 가속기의 MNIST 수행 Test Accuracy 비교

**미측정 — 최종 별도 작업**

| FP32 Test Accuracy | INT8 Test Accuracy | RTL Test Accuracy |
|---|---|---|
|  |  |  |

> Accuracy terminal 이미지 자리: ____________________

- 전체 dataset 검증 실행 없음; 과거 Accuracy 값 전용 없음
- sample0 기능 일치를 dataset Accuracy로 표현하지 않음

## 4. AI 가속기 하드웨어 설계 주요 결과

### 4-A. Schematic

| 양식 | 실제 최종 도구 export | 상태 |
|---|---|---|
| 4-A-1) 전체 AI 가속기 Schematic | [Full core](<../assets/schematics/exports/core_overview.pdf>) | 실제 routed DCP export |
| 4-A-2) ______: MAC | [Inside](<../assets/schematics/exports/mac_inside.pdf>), [Lane](<../assets/schematics/exports/mac_lane_detail.pdf>) | 전체/주요 회로 |
| 4-A-3) ______: Accumulator & Postprocess | [Inside](<../assets/schematics/exports/accumulator_inside.pdf>), [Lane](<../assets/schematics/exports/accumulator_lane_detail.pdf>) | 전체/주요 회로 |
| 4-A-4) ______: Memory Wrapper | [Inside](<../assets/schematics/exports/memory_inside.pdf>) | BMG bank/MUX; zoom 권장 |
| 4-A-5) ______: 통합 제어 | [GEMM](<../assets/schematics/exports/gemm_inside.pdf>), [DMA](<../assets/schematics/exports/dma_inside.pdf>), [ARGMAX](<../assets/schematics/exports/argmax_inside.pdf>) | 조밀한 full netlist / GUI 확대 권장 |

- Tester 합성 제외; schematic 가독성 목적의 RTL·합성 옵션 변경 없음
- 실제 GUI 확대: Core, MAC product/register, Postprocess, BMEM A/read_seen, ARGMAX
- 회로12종 목록·선택 Tcl; 전체 그림은 연결 개요, 작은 글씨는 부분 회로 병행

### 4-B. 주요 성능 수치

#### 4-B-1) Device Utilization Diagram

- 실제 Device View: **수동 캡처 필요**; 최종 routed.dcp 제공
- 물리 배치 화면은 자원 표로 대체 불가

#### 4-B-2) Resource Usage Report

자원

| 최종 BMEM | Used / Available | 비율 |
|---|---:|---:|
| LUT | 3502 / 63400 | 5.52% |
| FF | 1179 / 126800 | 0.93% |
| BRAM tile | 109.5 / 135 | 81.11% |
| RAMB36 / RAMB18 | 104 / 11 | — |
| DSP | 0 / 240 | 0% |

- 실제 routed raw report 기반; non-project OOC / source-review project
- Design Runs 완료 row: 현재 미확보 (non-project flow), 재현 안내 참조

#### 4-B-3) Timing Analysis Results (Timing Constraint Margin Check)

Timing

- 100MHz / period10.000ns / OOC internal register paths
- post-route WNS+0.470ns, TNS0, setup fail0 / WHS+0.161ns, THS0, hold fail0
- routed nets5494/5494, route errors0 / no_clock0 / unconstrained internal endpoints0
- 외부 command·DMEM·reset timing 미제약; board timing 검증 아님
- async reset / BRAM control DRC warnings 유지; false/multicycle 예외 및 clock 완화 없음
- XDC·Timing GUI 캡처: 수동 필요

#### 4-B-4) Power

Power
Breakdown

- routed vectorless estimate / activity file 없음 / confidence Medium
- total0.127W = dynamic0.038W + static0.089W
- clocks0.009 / slice logic0.009 / signals0.013 / BRAM0.007W
- 실제 측정 전력·MNIST waveform 기반 전력으로 표현하지 않음
- Power GUI 캡처: 수동 필요

## 5. 자체 평가 및 결론

### 5-A. 설계한 프로세서의 강점

- Input broadcast / output stationary / FC1·FC2 높은 useful MAC utilization
- 20 B/clk operand supply ↔ 16 MAC/clk; peak3.2GOPS @100MHz
- model residency / A/B intermediate 유지 / configurable base·dimension·fixed-point
- 기존 memory 성공 후 BMEM 전환; 기능·cycle·event byte-exact 동등성

### 5-B. 설계한 프로세서의 단점 (설계에서 아쉬운 점)

- Weight BRAM 지배 / 비대칭 activation capacity / K alignment·capacity 제약
- SRAM 내부 input·weight 재읽기 / FC3 padding / group transition gap
- DMA·compute 순차 / external400MB/s steady-state / model 상주 불가 시 load 지배
- OOC 검증 범위 / 외부 board I/O 미검증 / vectorless power 한계

### 5-C. 개선 가능성

- 추가 검토(선택): [별도 계획](<../analysis/FUTURE_EXPERIMENT_PLAN.md>)
- software layer-wise / N tiling / im2col·Toeplitz 매핑 가능성
- 향후 K tiling, batch·weight reuse, double buffer·DMA overlap, accumulator configurability
- **이번 작업에서 추가 operator / 다른 모델 / Convolution 실험 미실행**

## 6. 팀원 별 역할 설명

| 팀원 이름 / 학번 | 역할 (확인된 범위) |
|---|---|
| ______ / ______ | MAC Array |
| ______ / ______ | Accumulator & Postprocess |
| ______ / ______ | Memory Wrapper |
| ______ / ______ | 전체 구조, GEMM/DMA/ARGMAX/Top 통합, IC/Tester, 소프트웨어·검증·FPGA 구현 |

- 상세 이름·기여도 최종 확인 후 기입; 이름별 모듈 배정 추정 없음
- [실제 설계 이력](<../design/DESIGN_HISTORY.md>) / 검증 결과 / 구현 결과
