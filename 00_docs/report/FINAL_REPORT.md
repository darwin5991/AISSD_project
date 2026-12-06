# AI Semiconductor and System Design

# Final Project Report

팀 번호: 3 조

| | 학번 | 이름 |
|---|---|---|
| 팀원1 | 20214290 | 홍동의 |
| 팀원2 | 20203974 | 권준형 |
| 팀원3 | 20226057 | 서동민 |
| 팀원4 | 20222410 | 최우은 |

## 1. 설계한 AI 가속기 구조

### 1-A. AI 가속기 전체 구조 (Block Diagram)

*Figure: Block Diagram of AI Accelerator*

[![1-A](<../assets/diagrams/png/D01_Accelerator.png>)](<../assets/diagrams/png/D01_Accelerator.png>)

본 AI 가속기는 MNIST 손글씨 분류용 MLP의 FC Layer 연산을 수행하는 GEMV(General Matrix-Vector Multiplication) 기반 구조로 설계하였다. 연산 크기, 시작 주소, 후처리 설정을 외부에서 지정해 같은 하드웨어로 모든 FC Layer를 처리할 수 있으며, Datapath와 Control Logic을 분리해 연산 모듈이 입력 데이터와 제어 신호에 따라 동작하도록 구성하였다.

가속기는 Memory Wrapper, MAC Array, Accumulator & Postprocess, GEMM Controller, DMA, ARGMAX로 구성된다. DMA로 Input, Weight, Bias를 내부 SRAM에 적재하면 GEMM Controller 제어에 따라 Memory Wrapper가 피연산자를 공급하고, MAC Array와 Accumulator & Postprocess에서 연산과 누산, 후처리를 거쳐 결과를 내부 Activation Buffer에 저장한다. 모델의 전체 Weight와 Bias를 내부 SRAM에 올릴 수 있고, A/B Activation Buffer를 번갈아 사용해 중간 Activation을 외부로 내보내지 않고 FC1~FC3과 ARGMAX까지 End-to-End 추론을 수행한다.

연산에는 4×4 PE(최대 16 MACs/cycle)를 사용하며 Input, Weight, Bias, Output은 Signed 8-bit FXP(Fixed-point), Partial Sum과 누산값은 32-bit로 처리한다. 내부 메모리는 7개 SRAM Bank(총 약 459.4 KiB)로 구성하였다. 출력이 10개인 FC3는 4의 배수에 맞추기 위해 Weight와 Bias에 2개 Channel의 Zero Padding을 적용해 같은 방식으로 연산하고, ARGMAX에서 유효한 10개만 비교한다. FPGA는 Artix-7(`xc7a100tcsg324-1`)를 사용했으며, 목표 주파수 100 MHz로 진행하였다.

### 1-B. 주요 블록별 (학생별) 구조 (Block Diagram)

#### 1-B-1) 홍동의 학생 담당 블록: Control Unit (GEMM Controller 및 Top)

*Figure: Block Diagram of Essential Blocks (Student 1)*

[![1-B-1](<../assets/diagrams/png/D09_GEMM_Controller.png>)](<../assets/diagrams/png/D09_GEMM_Controller.png>)

GEMM Controller는 연산 시작 시 Input과 Output Channel 수(K, N), 각 데이터의 시작 주소, Activation Buffer 선택, Bias Shift, Output Shift, ReLU 설정을 입력받아 하나의 FC Layer 연산을 제어한다. 연산은 연속된 4개 Output Channel 단위로 진행하며, Counter로 Input 방향 누산 횟수와 Output 방향 반복 횟수를 관리한다.

매 cycle Input 4개와 Weight 16개를 읽도록 주소를 생성한다. Input 주소는 순차 증가한 뒤 다음 4개 Output Channel로 넘어갈 때 시작 주소로 복귀하고, Weight 주소는 전체 연산 동안 순차 증가하며 4개 Weight Bank에 동일하게 전달된다. Bias 읽기 주소와 Output 쓰기 주소는 4개 Output Channel마다 1 Word씩 증가한다.

각 모듈의 고정 지연에 맞춰 SRAM 읽기와 쓰기, MAC Valid, Bias 초기화, Result Register 저장 신호를 생성한다. SRAM 읽기 요청 후 1 cycle 뒤 MAC으로 피연산자가 입력되며, 4개 Output Channel의 마지막 읽기 요청 기준으로 5 cycles 뒤 최종 누산값을 Result Register에 저장하고 6 cycles 뒤 후처리 결과를 SRAM에 기록한다. 다음 4개 Output Channel로 전환할 때는 1 cycle의 읽기 공백이 생기며, 이전 출력의 후처리 및 저장과 다음 출력의 Bias 초기화 및 누산을 중첩해 지연을 줄였다. Top 모듈은 내부 블록을 연결해 외부 설정과 제어 신호에 따라 DMA, GEMM, ARGMAX를 순차 실행한다.

#### 1-B-2) 권준형 학생 담당 블록: Memory Wrapper

*Figure: Block Diagram of Essential Blocks (Student 2)*

[![1-B-2](<../assets/diagrams/png/D02_Memory_Wrapper.png>)](<../assets/diagrams/png/D02_Memory_Wrapper.png>)

Memory Wrapper는 Weight, Bias 및 Activation을 저장하고 각 연산 모듈과 DMA에 데이터를 공급한다. Activation Buffer 2개(A, B), Weight Bank 4개(W0~W3), Bias Bank 1개의 독립적인 7개 SRAM Bank로 구성되며, 연속된 8-bit 데이터 4개를 1개의 32-bit Word로 Packing한다(첫 데이터가 하위 8-bit). Partial Sum은 Accumulator Register에 유지하므로 별도 SRAM을 두지 않는다.

Weight는 한 Output Channel의 연속된 4개 값을 1 Word로 묶고, 연속된 4개 Output Channel의 행을 W0~W3에 분배한다. 4개 Weight Bank에 같은 주소를 전달하면 매 cycle Weight 16개(128-bit)를 동시에 읽을 수 있고, Input 1 Word(32-bit)를 4개 Lane이 공유해 총 160 bits/cycle을 공급한다. Bias도 연속된 4개 Output Channel 값을 1 Word로 저장한다.

Single-port SRAM에서 읽기와 쓰기가 충돌하지 않도록 Activation Buffer A와 B를 Ping-pong 방식으로 운용한다. FC1은 A→B, FC2는 B→A, FC3는 A→B 순으로 역할을 전환하며, 입출력 Packing 형식을 통일해 데이터 재배치나 복사 없이 이전 레이어 출력을 다음 레이어 입력으로 바로 사용한다.

각 SRAM 용량은 목표 모델 파라미터와 최대 Activation 크기에 맞춰 Buffer A 196 Words(784 B), Buffer B 128 Words(512 B), Weight Bank 4개 각 29,280 Words(합 457.5 KiB), Bias Bank 163 Words(652 B)로 결정하였다(FC3 Padding 포함 총 470,428 B, 약 459.4 KiB). 모든 Bank는 BMG IP 기반 1-cycle 읽기 지연 Single-port SRAM으로 구현하였고, 외부 접근 선택 신호에 따라 Multiplexer로 DMA, GEMM, ARGMAX의 메모리 경로를 연결한다.

#### 1-B-3) 서동민 학생 담당 블록: Accumulator & Postprocess, ARGMAX

*Figure: Block Diagram of Essential Blocks (Student 3)*

[![1-B-3](<../assets/diagrams/png/D03_Accumulator_Parallel.png>)](<../assets/diagrams/png/D03_Accumulator_Parallel.png>)

[![1-B-3](<../assets/diagrams/png/D04_Accumulator_Lane.png>)](<../assets/diagrams/png/D04_Accumulator_Lane.png>)

[![1-B-3](<../assets/diagrams/png/D05_ARGMAX.png>)](<../assets/diagrams/png/D05_ARGMAX.png>)

Accumulator & Postprocess는 4개의 독립 병렬 Lane으로 구성되며, 각 Lane은 32-bit Accumulator Register, Result Register 및 후처리 회로를 포함한다. MAC Array에서 전달된 32-bit Partial Sum 4개를 입력받아 최종 8-bit Output 4개를 생성한다.

Bias 초기화 신호가 들어오면 8-bit Bias를 32-bit로 Sign Extension하고 Fractional Bits 차이만큼 Shift해 Accumulator 초기값으로 적재한다. 이후 유효한 Partial Sum을 누산한 뒤 결과 저장 신호에 맞춰 최종 누산값을 Result Register로 옮긴다. Result Register를 분리해 이전 출력의 후처리 및 저장과 다음 출력의 Bias 초기화 및 누산을 중첩할 수 있다. Signed 8-bit 전체 범위와 Bias 정렬 조건을 고려한 최소 누산 비트폭은 FC1 25-bit, FC2 25-bit, FC3 23-bit이며, 32-bit Accumulator로 이를 여유 있게 수용한다.

후처리 단계에서는 설정 신호에 따라 ReLU 적용 여부를 선택한다(FC1과 FC2 적용, FC3 미적용). 이어 Arithmetic Right Shift로 출력 Fractional Bits에 맞추고 Signed 8-bit 범위(−128~127)로 Saturation한 뒤, 4개 결과를 32-bit Word로 Packing해 Memory Wrapper에 전달한다.

ARGMAX는 지정된 시작 주소에서 SRAM의 32-bit Word를 읽고, 유지되는 출력 Word에서 Signed 8-bit 값을 매 cycle 하나씩 선택해 순차 비교한다. 현재 최댓값보다 큰 값이 입력되면 최댓값과 Index를 갱신하고, 한 Word 비교를 마치면 다음 Word를 읽는다. 비교 대상이 작아 단일 Comparator를 반복 사용하였으며, FC3의 유효 출력 10개(Padding 2개 제외)는 3회 Word 읽기와 10회 비교로 총 13 cycles에 완료한다.

#### 1-B-4) 최우은 학생 담당 블록: MAC Array, DMA

*Figure: Block Diagram of Essential Blocks (Student 4)*

[![1-B-4](<../assets/diagrams/png/D06_MAC_Parallel.png>)](<../assets/diagrams/png/D06_MAC_Parallel.png>)

[![1-B-4](<../assets/diagrams/png/D07_MAC_Lane.png>)](<../assets/diagrams/png/D07_MAC_Lane.png>)

[![1-B-4](<../assets/diagrams/png/D08_DMA.png>)](<../assets/diagrams/png/D08_DMA.png>)

MAC Array는 Signed 8-bit Input 4개와 Weight 16개를 입력받아 4개 Output Channel의 Partial Sum을 병렬 생성한다. 4×4 PE 구조로 16개 병렬 곱셈기와 4개 Output Lane을 두며, 각 Lane의 곱셈 결과 4개를 Adder Tree로 합산해 32-bit Partial Sum을 출력한다. 동일한 Input 4개를 4개 Lane에서 공유함으로써 Input Spatial Reuse를 활용하고 SRAM 접근량을 줄였다.

Input과 Weight를 먼저 입력 Register에 저장한 뒤, 8×8-bit 곱셈의 16-bit 결과를 32-bit로 Sign Extension해 Product Register에 저장하고 Adder Tree 합산 결과를 Partial Sum Register에 저장한다. 4개 곱의 합에 필요한 최소 비트폭은 18-bit이나 32-bit 데이터 경로로 통일하였다. 3단 파이프라인과 이에 맞춘 Valid 지연 경로를 통해 매 cycle 새 피연산자를 받아 최대 16 MACs/cycle로 연속 연산한다.

DMA는 외부 DMEM과 내부 SRAM 사이에서 32-bit Word 단위로 데이터를 전송한다(LOAD: DMEM→SRAM, STORE: SRAM→DMEM). 방향, Source와 Destination Address, Length를 입력받으면 Source 데이터를 읽고 데이터와 목적지 주소를 임시 저장한 뒤 목적지에 기록하며, 매 Word마다 주소를 4 Bytes씩 증가시킨다. 읽기와 쓰기를 중첩해 연속 구간에서 매 cycle 1 Word를 전송하므로 N Words 전송에는 N+2 cycles가 소요된다.

## 2. Target AI 모델 설명 및 검증용 데이터 추출 방법 및 결과

### 2-A. Target AI 모델 개요

*Figure: AI Model Overview*

[![2-A](<../assets/diagrams/png/D10_MNIST_MLP.png>)](<../assets/diagrams/png/D10_MNIST_MLP.png>)

가속 대상 모델은 MNIST 손글씨 숫자 분류를 위한 MLP이다. 28×28 크기의 이미지를 784개의 Input Channel로 변환하여 FC1(784→512), FC2(512→128) 및 FC3(128→10)을 순차 수행한다. FC1과 FC2 이후에는 ReLU를 적용하며, FC3 출력에 대해 ARGMAX를 수행하여 최종 분류 결과를 산출한다.

모델의 Weight, Bias 및 Activation에는 Signed 8-bit FXP 기반 Per-tensor Quantization을 적용하였다. 연산 과정에서 곱셈 결과와 Bias를 32-bit로 Sign Extension하고 Fractional Bits를 일치시켜 32-bit 누산을 수행한 뒤, 설정된 Output Fractional Bits에 맞추어 Requantization한다. 각 레이어의 Fractional Bits는 다음과 같다.

| Fractional Bits | FC1 | FC2 | FC3 |
|---|---:|---:|---:|
| Input Activation | 5 | 2 | 2 |
| Weight | 7 | 7 | 7 |
| Bias | 9 | 8 | 7 |
| Output Activation | 2 | 2 | 2 |

이전 레이어의 Output Activation이 다음 레이어의 Input Activation이 되므로 두 값에는 동일한 Fractional Bits를 적용하였다. Bias는 관측된 분포에서 Saturation 없이 표현할 수 있도록 설정하였으며, FC1 Bias처럼 값의 크기가 작은 경우 정밀도를 높이기 위해 전체 비트폭(8-bit)보다 큰 9-bit로 Fractional Bits를 두었다.

### 2-B. AI 모델 데이터 추출 방법 및 결과

#### 2-B-1) AI 모델 가중치

*Figure: Python 상에서 본 AI 모델 가중치 및 Verilog 로 넣어줄 hex 파일 비교 + hex 파일 리스트*

![2-B-1](<../assets/report_figures/notebook_layers.png>)

![2-B-1](<../assets/report_figures/notebook_weight-fp32.png>)

![2-B-1](<../assets/report_figures/notebook_weight-fxp.png>)

![2-B-1](<../assets/report_figures/notebook_weight-packing.png>)

![2-B-1](<../assets/report_figures/notebook_bias.png>)

![2-B-1](<../assets/report/rework_20261207/crop/hex_weight_v2.png>)

![2-B-1](<../assets/report/rework_20261207/crop/hex_bias_v2.png>)

![2-B-1](<../assets/report_figures/2-B_files_explorer.png>)


학습된 PyTorch 모델에서 각 FC Layer의 Weight와 Bias를 추출하고 2-A의 Fractional Bits에 따라 Signed 8-bit FXP로 양자화하였다. Weight 행렬은 내부 SRAM의 Banking 구조에 맞춰 Output Channel별로 분배한 뒤 연속된 8-bit 데이터 4개를 1개의 32-bit Word로 Packing하였으며, FC3의 Weight와 Bias에는 2개 Channel의 Zero Padding을 적용하였다. 각 Bank별 Weight와 Bias를 레이어 순서대로 배치해 외부 DMEM 초기화용 `dmem.hex` 파일을 생성하였다.

데이터가 저장되는 DMEM Address는 Bank Base Address + Layer Offset + Data Offset(Byte 단위)으로 결정한다. HEX 파일의 한 줄은 32-bit Word 하나에 해당하므로 줄 번호는 (DMEM Address − DMEM Base Address) / 4 + 1로 계산한다.

#### 2-B-2) Input Activation (Input Neuron)

*Figure: Python 상에서 본 AI 모델 Input 및 Verilog 로 넣어줄 hex 파일 비교 + hex 파일 리스트*

![2-B-2](<../assets/report_figures/notebook_input.png>)

![2-B-2](<../assets/report/rework_20261207/crop/hex_input_v2.png>)

![2-B-2](<../assets/report_figures/2-B_files_explorer.png>)


MNIST 입력 이미지의 픽셀값을 (pixel/255 − 0.1307) / 0.3081로 정규화해 784개 Input Channel로 변환하고, Fractional Bits가 5인 Signed 8-bit FXP로 양자화하였다. 연속된 Activation 4개를 1개의 32-bit Word로 Packing한 196 Words를 `dmem.hex`의 Input 영역에 저장하며, Input Base Address와 Data Offset으로 접근 주소를 결정한다.

FC2와 FC3의 Input Activation은 이전 FC Layer의 Output Activation을 내부 Buffer에서 그대로 사용하므로, 실제 추론 과정에서는 외부 메모리에서 다시 적재하지 않는다.

#### 2-B-3) 올바른 연산 검증을 위해 추출한 Output Activation (Output Neuron)

*Figure: Python 상에서 본 AI 모델 레이어별 Output 및 Verilog 에서 출력을 비교할 hex 파일 비교 + hex 파일 리스트*

![2-B-3](<../assets/report_figures/notebook_golden.png>)

![2-B-3](<../assets/report/rework_20261207/crop/hex_golden_fc1_v2.png>)

![2-B-3](<../assets/report/rework_20261207/crop/hex_golden_fc3_v2.png>)

![2-B-3](<../assets/report_figures/2-B_files_explorer.png>)


Python에서 양자화된 Weight, Bias, Input Activation에 가속기와 동일한 Fixed-point 연산 및 Requantization 규칙을 적용해 각 레이어의 Golden Output을 계산하였다.

연속된 Output Activation 4개를 32-bit Word로 Packing해 FC1 128 Words, FC2 32 Words, FC3 3 Words(Padding 포함) 및 ARGMAX 1 Word 순서로 `golden.hex`에 저장하였다. Testbench는 이 파일을 읽어 저장한 Golden 데이터와 가속기의 실제 연산 결과를 비교하여 레이어별 연산 정확성을 검증한다.

### 2-C. AI 모델 연산을 위해 Input Activation, Weight, Output Activation 을 AI 가속기 내부에 저장, 가속기 연산 결과를 읽는 방법

*Figure: AI 연산용 메모리 접근 방법 및 과정*

[![2-C](<../assets/diagrams/png/D11_Memory_Map.png>)](<../assets/diagrams/png/D11_Memory_Map.png>)

[![2-C](<../assets/diagrams/png/D12_Memory_Access.png>)](<../assets/diagrams/png/D12_Memory_Access.png>)

Python에서 생성한 `dmem.hex`로 외부 DMEM을 초기화한다. 외부 DMEM은 Weight Bank별 영역, Bias, Input, Result 영역으로 나누어 배치하고, 내부 SRAM은 Buffer A/B, Weight Bank 0~3 및 Bias Bank 주소 공간으로 구분한다. 각 데이터의 접근 주소는 영역별 Base Address와 레이어별 Offset으로 계산한다.

가속기 외부에서 DMA에 Byte 단위의 Source Address, Destination Address, Length 및 전송 방향을 전달하면 4 Byte(1 Word) 단위로 데이터가 전송된다. DMA LOAD로 외부 DMEM의 Input, Weight, Bias를 내부 SRAM에 적재하며, Memory Wrapper는 전달된 주소로 대상 Bank와 Word 위치를 선택한다.

연산이 완료되면 DMA STORE로 내부 SRAM의 Output Activation을 외부 DMEM의 Result 영역에 기록한다. Testbench는 Result 영역에 저장된 값과 Golden Memory의 기대 출력을 비교하며, 결과를 파일로도 저장해 추가 검증에 활용할 수 있도록 하였다.

## 3. AI 가속기를 통한 모델 연산 검증 (GPU 연산과의 비교 결과)

### 3-A. FC1 연산 결과 (Output Activation, Output Neuron) 비교

*FC1 연산에 필요한 Input data 전송 Waveform*

![3-A-1](<../assets/report/rework_20261207/crop/3-A-1_input_read_v2.png>)

![3-A-1](<../assets/report_figures/3-A-1_input_write.png>)


*FC1 연산에 필요한 Weight data 전송 Waveform*

![3-A-2](<../assets/report/rework_20261207/crop/3-A-2_weight_read_v2.png>)

![3-A-2](<../assets/report_figures/3-A-2_weight_write.png>)


*Figure: AI FC1 layer 연산과정을 보여주는 Waveform*

![3-A-3](<../assets/report_figures/3-A-3_compute_start_clean_fixed.png>)

![3-A-3](<../assets/report_figures/3-A-3_compute_end_clean.png>)


*Figure: AI FC1 layer 실제 출력과 연산 결과 비교 (연산 출력 결과를 비교하는 terminal 창 함께 첨부)*

![3-A-4](<../assets/report_figures/tb_fc1_ready.png>)


### 3-B. FC2 연산 결과 (Output Activation, Output Neuron) 비교

*FC2 연산에 필요한 Input data 전송 Waveform*

![3-B-1](<../assets/report/rework_20261207/crop/3-B-1_input_previous_write_v2.png>)

![3-B-1](<../assets/report_figures/3-B-1_input_read.png>)


*FC2 연산에 필요한 Weight data 전송 Waveform*

![3-B-2](<../assets/report/rework_20261207/crop/3-B-2_weight_read_v2.png>)

![3-B-2](<../assets/report_figures/3-B-2_weight_write.png>)


*Figure: AI FC2 layer 연산과정을 보여주는 Waveform*

![3-B-3](<../assets/report_figures/3-B-3_compute_start_clean.png>)

![3-B-3](<../assets/report_figures/3-B-3_compute_end_clean.png>)


*Figure: AI FC2 layer 실제 출력과 연산 결과 비교 (연산 출력 결과를 비교하는 terminal 창 함께 첨부)*

![3-B-4](<../assets/report_figures/tb_fc2_console_verified.png>)


### 3-C. FC3 연산 결과 (Output Activation, Output Neuron) 비교

*FC3 연산에 필요한 Input data 전송 Waveform*

![3-C-1](<../assets/report/rework_20261207/crop/3-C-1_input_previous_write_v2.png>)

![3-C-1](<../assets/report_figures/3-C-1_input_read.png>)


*FC3 연산에 필요한 Weight data 전송 Waveform*

![3-C-2](<../assets/report/rework_20261207/crop/3-C-2_weight_read_v2.png>)

![3-C-2](<../assets/report_figures/3-C-2_weight_write.png>)


*Figure: AI FC3 layer 연산과정을 보여주는 Waveform*

![3-C-3](<../assets/report_figures/3-C-3_compute_start_clean.png>)

![3-C-3](<../assets/report_figures/3-C-3_compute_end_clean.png>)


*Figure: AI FC3 layer 실제 출력과 연산 결과 비교 (연산 출력 결과를 비교하는 terminal 창 함께 첨부)*

![3-C-4](<../assets/report_figures/tb_fc3_ready.png>)


### 3-D. FP32 기반 MNIST 수행 및 가속기의 MNIST 수행 Test Accuracy 비교

*Figure: GPU vs AI 가속기 Test Accuracy 비교 (Test Accuracy 를 증명할 수 있는 terminal 창 함께 첨부)*

## 4. AI 가속기 하드웨어 설계 주요 결과

### 4-A. Schematic

#### 4-A-1) 전체 AI 가속기 (프로세서) Schematic

*Figure: Schematic of Full Processor (Captured Image)*

![4-A-1](<../assets/report/project_mode_20261207/crop/4-A-1_top_same_full.png>)

![4-A-1](<../assets/report/project_mode_20261207/crop/4-A-1_top_datapath_detail_final.png>)

![4-A-1](<../assets/report/project_mode_20261207/crop/4-A-1_top_control_detail_final.png>)


#### 4-A-2) 홍동의 학생 담당 블록: Control Unit (GEMM Controller 및 Top) Schematic

*Figure: Schematic of Each Student’s IP Block (Student 1, Captured Image)*

![4-A-2](<../assets/report/project_mode_20261207/crop/4-A-5_gemm_stable_full.png>)

![4-A-2](<../assets/report/project_mode_20261207/crop/4-A-5_gemm_stable_zoom_counter_legible_detail.png>)

![4-A-2](<../assets/report/project_mode_20261207/crop/4-A-5_gemm_stable_zoom_control.png>)


#### 4-A-3) 권준형 학생 담당 블록: Memory Wrapper Schematic

*Figure: Schematic of Each Student’s IP Block (Student 2, Captured Image)*

![4-A-3](<../assets/report/project_mode_20261207/crop/4-A-2_memory_stable_full.png>)

![4-A-3](<../assets/report/project_mode_20261207/crop/4-A-2_memory_stable_zoom_bank_access.png>)


#### 4-A-4) 서동민 학생 담당 블록: Accumulator & Postprocess, ARGMAX Schematic

*Figure: Schematic of Each Student’s IP Block (Student 3, Captured Image)*

![4-A-4](<../assets/report/project_mode_20261207/crop/4-A-3_accumulator_stable_full.png>)

![4-A-4](<../assets/report/project_mode_20261207/crop/4-A-3_accum_feedback_final.png>)

![4-A-4](<../assets/report/project_mode_20261207/crop/4-A-3_accum_adder_final.png>)

![4-A-4](<../assets/report/project_mode_20261207/crop/4-A-3_accumulator_stable_zoom_postprocess.png>)

![4-A-4](<../assets/report/project_mode_20261207/crop/4-A-3_argmax_stable_full.png>)

![4-A-4](<../assets/report/project_mode_20261207/crop/4-A-3_argmax_stable_zoom_byte_compare.png>)


#### 4-A-5) 최우은 학생 담당 블록: MAC Array, DMA Schematic

*Figure: Schematic of Each Student’s IP Block (Student 4, Captured Image)*

![4-A-5](<../assets/report/project_mode_20261207/crop/4-A-4_mac_stable_full.png>)

![4-A-5](<../assets/report/project_mode_20261207/crop/4-A-4_mac_stable_zoom_products_legible_detail.png>)

![4-A-5](<../assets/report/project_mode_20261207/crop/4-A-4_mac_stable_zoom_adder_legible_detail.png>)

![4-A-5](<../assets/report/project_mode_20261207/crop/4-A-4_dma_stable_full.png>)

![4-A-5](<../assets/report/project_mode_20261207/crop/4-A-4_dma_stable_zoom_address_legible_detail.png>)

![4-A-5](<../assets/report/project_mode_20261207/crop/4-A-4_dma_stable_zoom_data.png>)


### 4-B. 주요 성능 수치

#### 4-B-1) Device Utilization Diagram

*Figure: Device Utilization Diagram 화면 캡처*

![4-B-1](<../assets/report/project_mode_20261207/crop/4-B-1_project.png>)


#### 4-B-2) Resource Usage Report

*Figure: Resource Usage Report 화면 캡처 (Design Runs tab 화면 캡처 결과)*

![4-B-2](<../assets/report/project_mode_20261207/crop/4-B-2_project.png>)



#### 4-B-3) Timing Analysis Results (Timing Constraint Margin Check)

*Figure: xdc 파일 캡처 화면 (Clock frequency 세팅 환경을 명시해야함)*

![4-B-3a](<../assets/report/project_mode_20261207/crop/4-B-3a_project.png>)


*Figure: Design Timing Summary 화면 캡처 결과 (Negative slack을 해결하지 못한 경우, 어느 block에서 어떤 회로의 문제인지를 따로 설명할 것)*

![4-B-3b](<../assets/report/project_mode_20261207/crop/4-B-3b_project.png>)


#### 4-B-4) Power

*Figure: Power Summary 화면 캡처*

![4-B-4](<../assets/report/project_mode_20261207/crop/4-B-4_project.png>)


## 5. 자체 평가 및 결론

### 5-A. 설계한 프로세서의 강점

본 가속기는 8-bit FXP, 32-bit SRAM Word, 4개 Weight Bank, 4개 Output Lane, 4×4 MAC Array의 저장 및 연산 단위를 일치시켜 설계하였다. 4개 Weight Bank가 같은 주소를 공유하고 Input, Bias, Output 주소도 규칙적으로 변해 데이터 공급과 제어 로직이 단순하다. 또한 입출력 Packing 형식을 통일하고 A/B Ping-pong 구조와 전체 Weight, Bias 상주 방식을 적용해 중간 Activation의 복사나 외부 메모리 왕복을 없앴다.

Input은 Spatial Reuse 4, Temporal Reuse 1로 필요한 공급량이 (16 / 4) × 8 = 32 bits/cycle이며, Weight는 Spatial Reuse와 Temporal Reuse가 각각 1로 128 bits/cycle이 필요하다. Output에는 Output Stationary Dataflow를 적용해 4개 곱셈 결과를 합산한 뒤 Accumulator Register에서 K/4회 연속 누산한다(Spatial Reuse 4, Temporal Reuse K/4). Partial Sum을 Register에 유지해 누산 중 반복적인 SRAM 접근을 줄였고, 누산이 끝나면 8-bit Output 4개만 1 Word로 저장한다. 이상적인 연산 구간에서 평균 Output 쓰기량은 32 / (K/4) bits/cycle로 FC1 0.163, FC2 0.250, FC3(Padding 포함) 1.000 bits/cycle 수준이다.

각 FC Layer의 이상적인 연산 cycles(유효 MAC 수 / 16)와 GEMM Start 수락 직후부터 마지막 Output 저장 완료까지 측정한 실제 cycles를 비교하면 다음과 같다.

| Layer | 유효 MAC 수 | 이상 Cycles | 실제 Cycles | 제어 및 지연 Cycles | 유효 MAC 활용률 |
|---|---:|---:|---:|---:|---:|
| FC1 (784→512) | 401,408 | 25,088 | 25,222 | 134 | 99.47% |
| FC2 (512→128) | 65,536 | 4,096 | 4,134 | 38 | 99.08% |
| FC3 (128→10) | 1,280 | 80 | 105 | 9 | 76.19% |

FC1과 FC2는 99% 이상의 유효 MAC 활용률로 16개 PE의 이론 상한에 근접하며, Weight와 Bias가 사전 적재된 상태에서 전체 연산 시간은 GEMM 29,461 cycles와 ARGMAX 13 cycles를 합한 29,474 cycles이다. 실제 cycles에는 최초 준비 1 cycle, 4개 Output Channel 그룹 전환 시 Bias 정렬을 위한 1 cycle 읽기 공백(그룹 수 G에 대해 G−1 cycles), 마지막 읽기부터 최종 저장까지 6 cycles가 더해진다. FC3는 여기에 2개 Channel Padding으로 마지막 그룹의 절반만 유효 연산에 쓰이면서(발행 96 cycles 중 유효 80 cycles) 최종 활용률이 76.19%로 낮아진다.

내부 피연산자 공급 경로는 최대 연산량(16 MACs/cycle)에 맞춰 매 cycle Input 4 Bytes와 Weight 16 Bytes, 총 20 Bytes/cycle(Ridge Point 0.8 MACs/Byte)을 공급하도록 구성하였다. 실제 FC1~FC3 유효 처리량도 약 15.89 MACs/cycle에 도달해 연산기와 내부 SRAM 포트 폭이 균형을 이루며 효율적으로 동작한다. 또한 연산 크기, 시작 주소, 양자화 설정을 외부에서 바꿀 수 있어 하드웨어 수정 없이 다른 크기의 FC Layer에도 재사용할 수 있다.

### 5-B. 설계한 프로세서의 단점 (설계에서 아쉬운 점)

Output Stationary 구조 특성상 Input과 Weight는 연산 경로 내 Temporal Reuse가 없다. 4개 Output Channel을 계산할 때마다 같은 Input Vector를 SRAM에서 반복해 읽어야 하고, 단일 입력 벡터(Batch 1) 기준 구조여서 여러 이미지를 병렬 연산하며 Weight를 공유할 수 없다. 또한 4개 Output Lane이 고정되어 있어 FC3처럼 Output Channel 수가 4의 배수가 아니면 Padding과 그룹 전환 공백으로 유효 MAC 활용률이 떨어진다.

내부 SRAM과 A/B Buffer 용량을 목표 모델에 맞춰 정했기 때문에 더 큰 모델에서는 파라미터를 레이어별 또는 분할 단위로 재적재해야 한다. 이때 DMA 연속 전송량이 매 cycle 1 Word(32-bit)이고 GEMM 연산과 동시에 실행되지 않으므로, Weight 재적재가 잦아지면 외부 데이터 전송이 전체 성능의 병목이 된다.

현재 FPGA 구현에서는 DSP를 쓰지 않고 LUT 기반으로 곱셈기를 구현하였다. 추후 PE 수나 Batch 병렬도를 늘리면 LUT 자원 사용량 증가가 확장에 부담이 된다.

### 5-C. 개선 가능성

첫째, Batch 병렬 처리를 적용해 MAC Array, Accumulator & Postprocess, Activation Buffer를 늘리고 Weight Bank를 공유하는 구조로 확장할 수 있다. 같은 Weight를 여러 입력 벡터에 동시에 공급하면 Batch 간 Weight Spatial Reuse가 커져 처리량을 높일 수 있다. Input의 반복적인 SRAM 읽기를 줄이기 위해 입력 데이터를 유지하는 소규모 Buffer나 Register를 두는 방법도 함께 고려할 수 있다.

둘째, Accumulator에 32-bit Partial Sum을 저장했다가 다시 불러오는 경로를 두면 Input Channel을 분할 연산할 때도 중간 8-bit 변환 없이 누산을 이어갈 수 있어 정밀도 손실을 줄이면서 더 큰 행렬을 다룰 수 있다. Convolution 연산 지원이 필요할 때는 Input Feature Map에서 Window를 추출해 재배치하는 Adapter를 앞단에 붙여 기존 MAC Array와 Weight Banking 구조를 재사용할 수 있다.

셋째, Buffer를 추가하고 Bank별 중재 로직을 보강해 DMA 전송과 GEMM 연산을 중첩하면 현재 연산 중에 다음 데이터를 미리 적재해 전송 지연을 숨길 수 있다(Single-port SRAM 충돌 제어 필요). 이와 함께 곱셈기를 DSP로 매핑해 LUT 사용량을 줄이면 더 큰 PE 배열로 확장할 여유 자원을 확보할 수 있다.

## 6. 팀원 별 역할 설명

| 팀원 이름 | 역할 설명 |
|---|---|
| 홍동의 | GEMM Controller 및 Top 모듈 설계, 전체 모듈 통합, Tester 및 Testbench를 포함한 검증 환경 구축 |
| 권준형 | Memory Wrapper 설계, 발표 준비 |
| 서동민 | Accumulator & Postprocess 및 ARGMAX 설계, 보고서 제작 |
| 최우은 | MAC Array 및 DMA 설계, 발표자료(PPT) 제작 |
