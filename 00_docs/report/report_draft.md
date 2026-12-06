# AI Semiconductor and System Design

# Final Project Report

팀 번호: ___ 조

| | 학번 | 이름 |
|---|---|---|
| 팀원1 | | 권준형 |
| 팀원2 | | 서동민 |
| 팀원3 | | 최우은 |
| 팀원4 | | 홍동의 |

## 1. 설계한 AI 가속기 구조

### 1-A. AI 가속기 전체 구조 (Block Diagram)

*Figure: Block Diagram of AI Accelerator*

- MNIST MLP의 FC Layer 가속을 위한 GEMV 기반 설계. 연산 크기, 데이터 시작 주소 및 후처리 설정을 변경하여 동일한 하드웨어 재사용.
- 주요 구성: Memory Wrapper, MAC Array, Accumulator & Postprocess, GEMM Controller, DMA, ARGMAX.
- DMA를 통해 Input, Weight 및 Bias를 내부 SRAM에 적재. GEMM Controller의 제어에 따라 Memory Wrapper에서 피연산자를 공급하고, MAC Array에서 Partial Sum을 생성하여 Accumulator & Postprocess에서 누산 및 후처리. 연산 결과는 내부 SRAM에 저장하며 마지막 FC Layer 이후 ARGMAX 수행.
- Datapath와 Control Logic 분리. 각 연산 모듈은 입력 데이터 및 제어 신호를 기준으로 동작하며 모델 구조나 현재 레이어 정보를 별도로 관리하지 않음.
- 설계 및 검증 환경: Artix-7(xc7a100tcsg324-1), Vivado 2025.2, XSim RTL Simulation, BMG 기반 합성 및 배치배선, 목표 주파수 100 MHz.
- 주요 설계 사양: 4×4 PE, 최대 16 MACs/cycle, Input·Weight·Bias·Output은 Signed 8-bit FXP, Partial Sum 및 Accumulator는 32-bit. 7개의 내부 SRAM Bank, 총 논리 용량 약 459.4 KiB. 피연산자 공급량 160 bits/cycle, DMA 연속 전송량 32 bits/cycle.
- 4개의 Output Channel을 동시에 연산하는 구조에 맞추어 32-bit Word 단위의 Packing과 Weight Banking 적용. Input과 Output의 저장 형식을 일치시켜 별도의 데이터 재배치 없이 다음 레이어에서 사용.
- 목표 모델의 전체 Weight 및 Bias를 내부 SRAM에 적재 가능. A/B Activation Buffer를 이용하여 중간 Activation의 외부 전송 없이 목표 모델의 End-to-End 추론 수행 가능.
- FC3의 Output Channel 10개는 4개 단위로 나누어지지 않으므로 Weight 및 Bias에 2개 Output Channel의 Zero Padding 적용. 별도의 예외 연산 회로 없이 동일한 구조로 연산하고 ARGMAX에서는 유효한 10개만 비교.

### 1-B. 주요 블록별 (학생별) 구조 (Block Diagram)

#### 1-B-1) 권준형 학생 담당 블록: Memory Wrapper

*Figure: Block Diagram of Essential Blocks (Student 1)*

- Weight, Bias, Input 및 Output Activation 저장과 각 연산 모듈로의 데이터 공급. DMA를 통한 외부 메모리와의 데이터 전송. Partial Sum은 Accumulator Register에 유지하므로 별도의 Partial Sum SRAM 불필요.
- Activation Buffer 2개, Weight Bank 4개, Bias Bank 1개의 독립적인 32-bit SRAM 구성. 모든 데이터는 연속된 8-bit 값 4개를 하나의 Word로 Packing하며 첫 번째 값은 하위 8-bit에 저장.
- Weight 행렬에서 하나의 Output Channel에 대응하는 연속된 Weight 4개를 하나의 Word에 저장. 연속된 4개 Output Channel에 대응하는 Weight 행을 각각 W0~W3에 분배. 네 Bank에 동일한 주소를 전달하여 Weight 16개를 동시에 읽고, Input Word 하나를 네 Output Lane에서 공유. 매 cycle Input 32-bit 및 Weight 128-bit 공급 가능. Bias는 연속된 Output Channel 4개의 값을 하나의 Word에 저장.
- A/B Activation Buffer의 Ping-pong 구조. Single-port SRAM의 Input 읽기 및 Output 쓰기 충돌 방지. FC1(A→B), FC2(B→A), FC3(A→B) 순으로 Buffer 역할을 전환하여 별도의 복사 및 재배치 없이 중간 Activation 재사용.
- 목표 모델의 전체 파라미터 및 각 Buffer의 최대 Activation 크기에 맞춰 용량 결정. Buffer A 196 Words(784 B), Buffer B 128 Words(512 B), Weight Bank 각각 29,280 Words(4개 합계 457.5 KiB), Bias Bank 163 Words(652 B). 총 470,428 B(약 459.4 KiB), FC3의 Padding 포함.
- Block Memory Generator(BMG) IP를 사용한 Single-port SRAM, 1-cycle Read Latency. 외부에서 입력된 접근 선택 신호에 따라 Multiplexer로 DMA, GEMM 및 ARGMAX의 메모리 접근 경로 선택. DMA는 주소에 따라 7개 Bank 모두 읽기 및 쓰기 가능.

#### 1-B-2) 서동민 학생 담당 블록: Accumulator & Postprocess, ARGMAX

*Figure: Block Diagram of Essential Blocks (Student 2)*

**Accumulator & Postprocess**

- 4개의 독립적인 병렬 연산 Lane. 각 Lane에 32-bit Accumulator Register, Result Register 및 후처리 회로 구성. 32-bit Partial Sum 4개 입력, 8-bit Output 4개 출력.
- Bias 초기화 신호에 따라 8-bit Bias를 32-bit로 Sign Extension하고 Fractional Bits 차이만큼 Shift하여 Accumulator 초기값으로 저장. 유효한 Partial Sum이 입력될 때마다 누산하며 결과 저장 신호에 따라 최종 누산값을 Result Register에 저장. 모듈 자체에서 필요한 누산 횟수를 관리하지 않음.
- Result Register를 분리하여 이전 출력의 후처리 및 저장과 다음 출력의 Bias 초기화 및 누산을 중첩하여 수행 가능.
- Signed 8-bit 피연산자의 전체 표현 범위 및 현재 Bias 정렬 조건을 고려한 최소 누산 Bit Width: FC1 25-bit, FC2 25-bit, FC3 23-bit. 32-bit Accumulator로 목표 모델의 누산 범위 수용 및 여유 확보.
- 후처리 회로에서 외부 설정 신호에 따라 ReLU 적용 여부 선택. FC1·FC2는 ReLU 적용, FC3는 미적용. Arithmetic Right Shift로 출력 Fractional Bits에 맞게 변환한 뒤 Saturation으로 Signed 8-bit 표현 범위(−128~127) 제한.
- 8-bit 결과 4개를 32-bit Word로 Packing하여 Memory Wrapper에 전달. 출력 주소 및 Write Enable은 GEMM Controller에서 생성. 현재 레이어 정보를 직접 관리하지 않고 외부 신호 및 설정값에 따라 동작.

**ARGMAX**

- 지정된 시작 주소에서 SRAM의 32-bit Word를 읽고 유지된 읽기 데이터의 8-bit Signed 값 4개를 한 cycle에 하나씩 순차 비교. 더 큰 값이 입력되면 최댓값과 Index 갱신. 해당 Word의 비교를 마치면 다음 Word 읽기.
- 외부에서 설정한 비교 개수만큼 연산한 후 최댓값의 Index 출력. 연산량이 작으므로 하나의 Comparator를 반복 사용하는 구조로 자원 사용 절약. FC3의 유효 출력 10개는 3 Word 읽기 및 10개 비교를 통해 총 13 cycles에 처리하며 Padding 2개는 제외.

#### 1-B-3) 최우은 학생 담당 블록: MAC Array, DMA

*Figure: Block Diagram of Essential Blocks (Student 3)*

**MAC Array**

- Signed 8-bit Input 4개 및 Weight 16개 입력. 4×4 PE 구조, 16개의 병렬 곱셈기 및 4개의 Output Lane. 각 Lane의 곱셈 결과 4개를 Adder Tree에서 합산하여 32-bit Partial Sum 4개 생성.
- 동일한 Input 4개를 공유하여 4개의 Output Channel을 병렬 연산. Input Spatial Reuse를 통한 SRAM 접근량 감소. 4개의 Weight Bank 및 Activation Buffer로 필요한 피연산자를 공급.
- Input 및 Weight를 입력 Register에 저장. 8×8-bit 곱셈으로 생성된 16-bit 결과를 32-bit로 Sign Extension하여 Product Register에 저장한 후 Adder Tree를 통해 합산하여 Partial Sum Register에 저장. 네 곱셈 결과 합산에 필요한 최소 Bit Width는 18-bit이며, 32-bit 데이터 경로를 사용.
- 매 cycle 새로운 Input 및 Weight를 입력받아 연속적으로 Partial Sum 생성 가능. 최대 16 MACs/cycle.
- 입력 데이터에 대응하는 유효한 Partial Sum의 출력 시점을 표시하기 위해 Valid 신호 지연. 레이어 정보나 전체 연산 크기와 관계없이 입력된 데이터의 연산 수행.

**DMA**

- 외부 DMEM과 내부 SRAM 간 32-bit Word 단위 데이터 전송. LOAD는 DMEM→SRAM, STORE는 SRAM→DMEM 방향.
- 전송 방향, Source Address, Destination Address 및 Length를 입력받아 동작. 읽기 요청 → 읽은 데이터와 목적지 주소 저장 → 목적지에 데이터 쓰기. Source 및 Destination Address는 Word마다 4 Bytes씩 증가.
- 읽기 및 쓰기 과정의 중첩을 통해 연속 전송 구간에서 매 cycle 1 Word 전송. N Words 전송 시 N+2 cycles 소요. 마지막 Word 쓰기 완료 후 완료 신호 출력.
- 데이터 종류 및 레이어 정보와 관계없이 전달된 전송 설정을 기준으로 주소 생성 및 메모리 접근 제어.

#### 1-B-4) 홍동의 학생 담당 블록: Control Unit (GEMM Controller 및 Top)

*Figure: Block Diagram of Essential Blocks (Student 4)*

- 각 연산 모듈의 동작 및 메모리 접근 제어. 연산 시작 시 Input/Output Channel 수(K, N), Input·Weight·Bias·Output 시작 주소, Activation Buffer 선택 및 Bias Shift·Output Shift·ReLU 설정을 입력받아 하나의 FC Layer 연산 수행.
- 연속된 4개 Output Channel을 동시에 계산. 매 cycle Input 4개와 Weight 16개를 읽어 반복 연산 및 누산. Counter로 Input Channel 수에 따른 누산 횟수와 Output Channel 수에 따른 전체 반복 횟수 관리. 4개 출력의 연산이 끝나면 다음 4개에 대해 반복.
- 메모리 주소 생성: Input은 순차 증가 후 다음 4개 출력 연산 시 시작 주소로 복귀. Weight는 전체 연산 동안 순차 증가하며 4개 Bank에 동일한 주소 전달. Bias 및 Output은 Output Channel 4개마다 한 Word씩 이동.
- SRAM 읽기 및 쓰기 신호, MAC 입력 Valid, Bias 초기화, Result Register 저장 신호 등을 각 모듈의 고정된 처리 지연에 맞추어 생성. SRAM 읽기 요청 이후 1 cycle에 MAC 입력, 마지막 피연산자 읽기 요청 이후 5 cycles에 Result Register 저장, 6 cycles에 SRAM 결과 저장. 마지막 출력 저장 완료 후 연산 완료 신호 출력.
- 매 cycle 새로운 피연산자 읽기 요청을 생성하여 연속 연산. 다음 4개 출력 연산으로 전환할 때 1 cycle의 읽기 공백 발생. 이전 결과 저장 및 후처리와 다음 출력의 Bias 초기화 및 누산 중첩.
- Top 모듈에서 Memory Wrapper, 연산 모듈 및 DMA 연결. 외부에서 전달된 설정값 및 제어 신호에 따라 데이터 전송, FC Layer 연산 및 ARGMAX 수행.

## 2. Target AI 모델 설명 및 검증용 데이터 추출 방법 및 결과

### 2-A. Target AI 모델 개요

*Figure: AI Model Overview*

- MNIST 손글씨 숫자 분류 MLP(Multi-Layer Perceptron). 28×28 이미지, Input Channel 784개. FC1(784→512) → ReLU → FC2(512→128) → ReLU → FC3(128→10) → ARGMAX.
- FC: Fully Connected Layer, GEMV: General Matrix-Vector Multiplication, PE: Processing Element, MAC: Multiply-Accumulate, FXP: Fixed-point, PSUM: Partial Sum, DMA: Direct Memory Access, SRAM: Static Random-Access Memory, DMEM: Data Memory, TB: Testbench.
- Signed 8-bit FXP 기반 Per-tensor Quantization. Weight, Bias 및 Activation을 양자화하고 곱셈 결과 및 Bias를 32-bit로 Sign Extension. Fractional Bits를 일치시켜 32-bit 누산 후 설정된 Output Bit Width 및 Fractional Bits에 맞춰 Requantization.

| Fractional Bits | FC1 | FC2 | FC3 |
|---|---:|---:|---:|
| Input Activation | 5 | 2 | 2 |
| Weight | 7 | 7 | 7 |
| Bias | 9 | 8 | 7 |
| Output Activation | 2 | 2 | 2 |

- 이전 레이어의 Output Activation이 다음 레이어의 Input Activation이므로 동일한 Fractional Bits 적용. Fractional Bits는 전체 Bit Width보다 크게 설정 가능(FC1 Bias의 F9).
- Bias의 Fractional Bits는 관측된 값의 분포와 비포화 표현 범위를 고려하여 설정.

### 2-B. AI 모델 데이터 추출 방법 및 결과

#### 2-B-1) AI 모델 가중치

*Figure: Python 상에서 본 AI 모델 가중치 및 Verilog 로 넣어줄 hex 파일 비교 + hex 파일 리스트*

- 학습된 PyTorch 모델에서 FC Layer별 Weight 및 Bias 추출. 2-A의 Fractional Bits에 따라 Signed 8-bit FXP로 양자화.
- SRAM Banking 구조에 맞추어 Weight 행 분배. 연속된 8-bit 데이터 4개를 하나의 32-bit Word로 Packing. FC3의 Weight 및 Bias에 Zero Padding 적용.
- 각 Weight Bank 및 Bias 데이터를 레이어 순서대로 배치하여 DMEM 초기화용 `dmem.hex` 파일 생성.
- DMEM Address = Bank Base Address + Layer Offset + Data Offset(Byte 단위). HEX 파일은 한 줄에 32-bit Word 하나를 저장하므로 HEX Line = (DMEM Address − DMEM Base Address) / 4 + 1.

#### 2-B-2) Input Activation (Input Neuron)

*Figure: Python 상에서 본 AI 모델 Input 및 Verilog 로 넣어줄 hex 파일 비교 + hex 파일 리스트*

- MNIST 이미지의 픽셀값을 (pixel/255 − 0.1307) / 0.3081로 정규화하고 784개 Input Channel로 변환.
- Signed 8-bit FXP(F5)로 양자화 후 연속된 Activation 4개를 32-bit Word로 Packing. 196 Words를 `dmem.hex`의 Input 영역에 저장. Input Base Address와 Data Offset을 이용하여 접근 주소 결정.
- FC2 및 FC3의 Input은 각각 이전 FC Layer의 Output Activation을 사용. 별도로 추출한 Input HEX는 검증용이며 실제 연산 중 외부에서 다시 적재하지 않음.

#### 2-B-3) 올바른 연산 검증을 위해 추출한 Output Activation (Output Neuron)

*Figure: Python 상에서 본 AI 모델 레이어별 Output 및 Verilog 에서 출력을 비교할 hex 파일 비교 + hex 파일 리스트*

- Python에서 양자화된 Weight, Bias 및 Input Activation을 이용하여 레이어별 Golden Output 계산. 가속기와 동일한 Fixed-point 연산 및 Requantization 규칙 적용.
- 연속된 Output Activation 4개를 32-bit Word로 Packing. FC1 128 Words, FC2 32 Words, FC3 3 Words(Padding 포함), ARGMAX 1 Word 순으로 검증용 `golden.hex` 파일에 저장.
- Testbench에서 별도로 읽은 Golden 데이터와 실제 가속기의 연산 결과를 비교하여 각 레이어의 연산 정확성 검증.

### 2-C. AI 모델 연산을 위해 Input Activation, Weight, Output Activation 을 AI 가속기 내부에 저장, 가속기 연산 결과를 읽는 방법

*Figure: AI 연산용 메모리 접근 방법 및 과정*

- Python에서 생성한 `dmem.hex`를 외부 DMEM에 적재. 외부 DMEM에 Weight Bank별 영역, Bias, Input 및 Result 영역을 할당하고 내부 SRAM은 Buffer A/B, Weight Bank 0~3 및 Bias Bank별 주소 공간으로 구분.
- 데이터 종류별 Base Address와 레이어별 Offset을 이용하여 접근 주소 계산. 가속기 외부에서 DMA에 Source Address, Destination Address, Length 및 LOAD/STORE 방향 전달. 주소와 전송 길이는 Byte 단위이며 4 Byte 단위로 접근.
- DMA LOAD를 이용하여 외부 DMEM의 Input, Weight 및 Bias를 지정된 내부 SRAM에 적재. Memory Wrapper에서 전달된 주소를 기준으로 접근할 Bank와 Word 위치 선택.
- 연산 후 Output Activation이 저장된 SRAM의 주소와 전송 길이를 지정하여 DMA STORE 수행. 레이어별 연산 결과를 외부 DMEM의 Result 영역에 저장하고, Testbench에서 Golden Memory와 비교. 실제 연산 결과는 파일로도 추출하여 추가 검증에 활용.

## 3. AI 가속기를 통한 모델 연산 검증 (GPU 연산과의 비교 결과)

### 3-A. FC1 연산 결과 (Output Activation, Output Neuron) 비교

*FC1 연산에 필요한 Input data 전송 Waveform*

*FC1 연산에 필요한 Weight data 전송 Waveform*

*Figure: AI FC1 layer 연산과정을 보여주는 Waveform*

*Figure: AI FC1 layer 실제 출력과 연산 결과 비교 (연산 출력 결과를 비교하는 terminal 창 함께 첨부)*

### 3-B. FC2 연산 결과 (Output Activation, Output Neuron) 비교

*FC2 연산에 필요한 Input data 전송 Waveform*

*FC2 연산에 필요한 Weight data 전송 Waveform*

*Figure: AI FC2 layer 연산과정을 보여주는 Waveform*

*Figure: AI FC2 layer 실제 출력과 연산 결과 비교 (연산 출력 결과를 비교하는 terminal 창 함께 첨부)*

### 3-C. FC3 연산 결과 (Output Activation, Output Neuron) 비교

*FC3 연산에 필요한 Input data 전송 Waveform*

*FC3 연산에 필요한 Weight data 전송 Waveform*

*Figure: AI FC3 layer 연산과정을 보여주는 Waveform*

*Figure: AI FC3 layer 실제 출력과 연산 결과 비교 (연산 출력 결과를 비교하는 terminal 창 함께 첨부)*

### 3-D. FP32 기반 MNIST 수행 및 가속기의 MNIST 수행 Test Accuracy 비교

*Figure: GPU vs AI 가속기 Test Accuracy 비교 (Test Accuracy 를 증명할 수 있는 terminal 창 함께 첨부)*

## 4. AI 가속기 하드웨어 설계 주요 결과

### 4-A. Schematic

#### 4-A-1) 전체 AI 가속기 (프로세서) Schematic

*Figure: Schematic of Full Processor (Captured Image)*

#### 4-A-2) 권준형 학생 담당 블록: Memory Wrapper Schematic

*Figure: Schematic of Each Student’s IP Block (Student 1, Captured Image)*

#### 4-A-3) 서동민 학생 담당 블록: Accumulator & Postprocess, ARGMAX Schematic

*Figure: Schematic of Each Student’s IP Block (Student 2, Captured Image)*

#### 4-A-4) 최우은 학생 담당 블록: MAC Array, DMA Schematic

*Figure: Schematic of Each Student’s IP Block (Student 3, Captured Image)*

#### 4-A-5) 홍동의 학생 담당 블록: Control Unit (GEMM Controller 및 Top) Schematic

*Figure: Schematic of Each Student’s IP Block (Student 4, Captured Image)*

### 4-B. 주요 성능 수치

#### 4-B-1) Device Utilization Diagram

*Figure: Device Utilization Diagram 화면 캡처*

#### 4-B-2) Resource Usage Report

*Figure: Resource Usage Report 화면 캡처 (Design Runs tab 화면 캡처 결과)*

#### 4-B-3) Timing Analysis Results (Timing Constraint Margin Check)

*Figure: xdc 파일 캡처 화면 (Clock frequency 세팅 환경을 명시해야함)*

*Figure: Design Timing Summary 화면 캡처 결과 (Negative slack을 해결하지 못한 경우, 어느 block에서 어떤 회로의 문제인지를 따로 설명할 것)*

#### 4-B-4) Power

*Figure: Power Summary 화면 캡처*

## 5. 자체 평가 및 결론

### 5-A. 설계한 프로세서의 강점

**목표 모델에 적합한 연산 및 메모리 구조**

- 8-bit FXP, 32-bit SRAM Word, 4개의 Weight Bank, 4개의 Output Lane 및 4×4 MAC Array의 연산·저장 단위를 일치시킨 설계.
- 네 Weight Bank에 동일한 주소 사용. Input 주소의 반복, Weight 주소의 순차 증가, 4개 Output Channel 단위의 Bias 및 Output 주소 이동을 통해 규칙적인 주소 생성. 데이터 공급과 제어 로직 단순화.
- Input 및 Output의 Packing 형식 통일, A/B Ping-pong 구조, 전체 Weight/Bias 상주를 통해 목표 모델의 중간 Activation 복사 및 외부 메모리 전송 제거.

**Dataflow 및 데이터 재사용**

- Input Spatial Reuse 4, Temporal Reuse 1. 동일한 Input 4개를 4개 Output Lane에서 공유하여 필요한 Input 공급량을 16 / 4 × 8 = 32 bits/cycle로 감소.
- Weight Spatial Reuse 1, Temporal Reuse 1. 필요한 Weight 공급량은 16 × 8 = 128 bits/cycle.
- Output Stationary: 한 Output에 대응하는 네 곱셈 결과를 합산하고 Partial Sum을 Accumulator Register에서 K/4회 연속 처리(Input Channel 수 K). Output/PSUM의 Spatial Reuse 4 및 Temporal Reuse K/4. 별도의 PSUM SRAM과 반복적인 SRAM 읽기·쓰기 불필요.
- 누산 완료 시 8-bit Output 4개를 하나의 Word로 저장. 이상적인 연산 구간의 평균 Output 쓰기량 = 32 / (K/4) bits/cycle. FC1 약 0.163, FC2 0.250, FC3 1.000 bits/cycle(Padding 포함). Input Channel 수가 큰 목표 모델에 적합한 Output Stationary 구조.

**이상적인 연산 cycles와 실제 연산 cycles 비교**

- 이상적인 연산 cycles = 전체 유효 MAC 연산 수 / 16. 실제 연산 cycles의 측정 구간은 GEMM Start 수락 직후부터 마지막 Output의 SRAM 저장 완료까지. 유효 MAC 활용률 = 이상적인 cycles / 실제 cycles × 100.
- FC1: 784 × 512 = 401,408 MACs. 이상적인 25,088 cycles, 실제 25,222 cycles, 유효 MAC 활용률 99.47%.
- FC2: 512 × 128 = 65,536 MACs. 이상적인 4,096 cycles, 실제 4,134 cycles, 유효 MAC 활용률 99.08%.
- FC3: 128 × 10 = 1,280 MACs. 이상적인 80 cycles, 실제 105 cycles, 유효 MAC 활용률 76.19%.
- FC1·FC2에서 99% 이상의 유효 MAC 활용률 확보. 주어진 16개 PE의 이론적인 연산 성능 상한에 근접.
- 전체 추론의 Compute Cycles: Weight/Bias 사전 적재를 기준으로 FC1~FC3의 연산 합계 29,461 cycles, ARGMAX 13 cycles 포함 시 29,474 cycles.

**이론적인 cycles와 실제 cycles의 차이**

- 최초 연산 준비 1 cycle, 마지막 피연산자 읽기부터 최종 결과 저장까지 6 cycles. 4개 출력 연산이 끝나고 다음 4개 출력 연산으로 전환할 때 Bias 초기화 및 누산 시점 조율을 위한 1 cycle의 읽기 공백 발생. 첫 Bias 초기화는 초기 데이터 처리와 중첩.
- FC1: 출력 연산 그룹 128개, 전환 공백 127 cycles, 총 제어 및 처리 지연 1 + 127 + 6 = 134 cycles. FC2: 32개 그룹, 1 + 31 + 6 = 38 cycles. FC3: 3개 그룹, 1 + 2 + 6 = 9 cycles.
- FC3의 처음 8개 Output Channel은 16개 MAC 모두 유효하게 사용하여 128 × 8 / 16 = 64 cycles 필요. 마지막 2개 Output Channel은 Padding으로 인해 8개 MAC만 유효하게 사용하여 128 × 2 / 8 = 32 cycles 필요.
- FC3의 실제 연산 발행 cycles는 64 + 32 = 96. 발행 중 유효 MAC 비율 80 / 96 = 83.33%, 전체 연산 시간 중 발행 비율 96 / 105 = 91.43%. 제어 및 처리 지연과 Padding에 따른 활용률 감소를 구분하면 최종 유효 MAC 활용률은 76.19%.

**Roofline 분석**

- 내부 Input/Weight 공급 경로 기준 최대 연산 성능 16 MACs/cycle 및 최대 피연산자 공급량 20 Bytes/cycle. Ridge Point = 16 / 20 = 0.8 MACs/Byte.
- FC1~FC3 전체 유효 MAC 연산 수와 연산 발행 횟수에 따른 피연산자 읽기량을 기준으로 Arithmetic Intensity 약 0.7996 MACs/Byte. GEMM 실측 cycles 기준 유효 처리량 약 15.89 MACs/cycle. Bias 및 최종 Output 저장은 해당 피연산자 공급량 분석에서 제외.
- 목표 모델의 연산과 내부 데이터 공급 구조가 균형을 이루며, 자체 이론적인 성능 상한에 근접. 절대적인 연산 속도가 아닌 주어진 연산 자원의 활용 효율을 기준으로 평가.

**범용성 및 확장 가능성**

- 연산 크기, 데이터 시작 주소, Quantization 및 후처리 설정 변경 가능. 모델과 독립적인 연산 모듈 및 제어 구조.
- 하드웨어 변경 없이 소프트웨어에서 데이터 Packing, Encoding, 제어 설정 및 실행 순서를 변경하여 다양한 크기의 FC Layer에 적용 가능. 레이어별 적재 및 분할 연산을 통해 더 큰 모델로 확장 가능성.
- GEMV 반복 수행 및 데이터 재구성을 통한 Matrix Multiplication, Convolution 등의 적용 가능성. 목표 모델과 같은 기능·정확도·효율이 검증된 결과가 아니라 지원 범위와 정밀도 제약을 고려한 활용 방향.

### 5-B. 설계한 프로세서의 단점 (설계에서 아쉬운 점)

- Output Stationary의 Trade-off: Input과 Weight의 연산 경로 내 Temporal Reuse 없음. 4개 Output Channel 연산마다 동일한 Input Vector를 SRAM에서 반복하여 읽고 Weight는 단일 입력 벡터 연산에서 한 번씩 사용.
- 단일 입력 벡터의 GEMV 중심 구조. 내부 SRAM에 Weight를 유지하고 여러 이미지를 순차 처리할 수 있으나, 서로 다른 Batch의 연산을 병렬 수행하면서 동일한 Weight를 공유하는 구조는 없음.
- 고정된 4개 Output Lane으로 인해 Output Channel 수가 4의 배수가 아닐 경우 일부 MAC이 유효한 연산에 사용되지 않음. FC3의 Padding 및 그룹 전환 공백에 따른 유효 MAC 활용률 감소(5-A).
- 목표 모델에 맞춰 결정된 SRAM 용량 및 A/B Buffer 크기로 인해 더 큰 모델의 전체 Weight 적재와 연산 크기에 제약. 레이어별 또는 분할 적재 필요.
- DMA는 연속 전송 구간에서 매 cycle 1 Word만 전송하며 GEMM 연산과 동시에 동작할 수 없음. 더 큰 모델에서 Weight 재적재가 잦아질 경우 외부 데이터 전송이 전체 처리 성능의 병목이 될 수 있음.
- 현재 FPGA 구현은 DSP를 사용하지 않는 LUT 기반 곱셈기. PE 및 Batch 처리 구조 확장 시 Logic Resource 부담 증가 가능.

### 5-C. 개선 가능성

- Batch 병렬 처리: 기존 MAC Array, Accumulator & Postprocess 및 Activation Buffer를 병렬로 확장하고 Weight Bank를 공유. 같은 Weight를 여러 입력 벡터에 동시 공급하여 Batch 간 Weight Spatial Reuse 및 처리량 확대 가능. 기존 Output Stationary 유지.
- Input/Weight 재사용 개선: 입력 데이터 보관용 Buffer 또는 Register를 추가하여 여러 Output Channel 연산에 동일 Input을 재사용하고 SRAM 반복 접근 감소. Batch 간 Weight 공급 경로를 공유하거나 데이터를 보관하여 재사용 확대. 기존 연산 순서에 필요한 보관 용량과 추가 제어 고려.
- Convolution 지원: Input Feature Map에서 Convolution Window를 추출·재배치하는 Adapter를 추가하여 기존 MAC Array, Accumulator 및 Weight Banking을 재사용하는 연산 구조로 확장 가능.
- Accumulator 확장: 32-bit Partial Sum을 보존하거나 재입력하여 분할된 Input Channel의 연산을 이어서 누산하고 마지막 분할에서만 Requantization. 중간 8-bit 변환에 따른 정밀도 손실 없이 더 큰 행렬 연산 지원 가능성.
- DMA/GEMM 동시 실행: 추가 Buffer와 Bank별 메모리 접근 제어로 다음 데이터의 전송과 현재 연산을 중첩. Single-port SRAM의 접근 충돌을 고려한 제어 필요.
- DSP 활용: 기존 곱셈기의 DSP Mapping을 검토하여 LUT 부담 완화 및 연산 모듈 확장 가능성 확보.

## 6. 팀원 별 역할 설명

| 팀원 이름 | 역할 설명 |
|---|---|
| 권준형 | Memory Wrapper 설계, 발표 준비 |
| 서동민 | Accumulator & Postprocess 및 ARGMAX 설계, 보고서 제작 |
| 최우은 | MAC Array 및 DMA 설계, 발표자료(PPT) 제작 |
| 홍동의 | GEMM Controller 및 Top 모듈 설계, 전체 모듈 통합, Tester 및 Testbench를 포함한 검증 환경 구축 |
