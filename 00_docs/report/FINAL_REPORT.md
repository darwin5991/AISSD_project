# AI Semiconductor and System Design — Final Project Report

## 1. 설계한 AI 가속기 구조

### 1-A. AI 가속기 전체 구조 (Block Diagram)

본 가속기는 MNIST MLP의 FC Layer를 처리하는 단일 Input Vector 기반 GEMV 구조이다. Input Channel 수 K와 Output Channel 수 N, 데이터 시작 주소 및 후처리 설정을 변경하여 동일한 하드웨어를 재사용한다. Datapath와 Control Logic을 분리하였으며, Top 내부의 연산·메모리·전송 모듈은 외부에서 전달한 설정과 제어에 따라 동작한다.

연산부는 동일한 Input을 공유하는 4×4 PE로 구성되어 최대 16 MACs/cycle을 처리한다. Input, Weight, Bias 및 Output은 signed 8-bit FXP로 저장하고, Partial Sum과 누산 경로는 signed 32-bit로 구성하였다. 내부 메모리는 총 459.4 KiB의 7개 SRAM Bank로 이루어진다.

Output Stationary 방식으로 Partial Sum을 누산 경로에 유지하고, A/B Ping-pong Buffer에서 레이어의 Output을 다음 Input으로 재사용한다. Input과 Output의 저장 형식을 통일하여 레이어 사이의 재배치와 중간 Activation의 외부 전송을 없앴다. 목표 모델의 전체 Weight와 Bias도 내부 SRAM에 유지할 수 있다. FC3는 Output 10개에 두 채널을 Zero Padding하여 동일한 그룹 제어로 처리하고, ARGMAX는 실제 10개만 비교한다.

**Figure 1-A. AI 가속기의 전체 구조와 팀원별 설계 영역.**

### 1-B. 주요 블록별 (학생별) 구조 (Block Diagram)

#### 1-B-1) 권준형 학생 담당 블록: Memory Wrapper

Memory Wrapper는 Activation용 A/B Buffer, 네 Weight Bank 및 Bias Bank로 구성된다. 각 Bank는 Read Latency가 1 cycle인 독립 Single-port SRAM이며, Weight·Bias·Activation 저장과 연산부·DMA의 데이터 접근을 담당한다. Bank별 용량은 목표 모델의 파라미터와 Activation 크기에 맞추고 FC3 Padding을 포함하였다.

각 32-bit Word에는 signed 8-bit 값 네 개를 저장한다. Weight는 Output Channel을 네 개씩 묶어 각 Row를 W0~W3에 분배하며, 한 Word에는 해당 Row의 연속 Weight 네 개를 배치한다. Bias Word에는 같은 Output Group의 Bias 네 개를 저장한다. 이에 따라 네 Weight Bank의 동일 주소에서 각 Lane에 필요한 피연산자를 공급할 수 있다.

A/B Buffer는 Input read와 Output write를 서로 다른 SRAM에서 수행하고 레이어마다 역할을 교환한다. 이 방식은 Single-port 접근 충돌과 레이어 사이의 데이터 복사를 방지한다.

| Bank | Word 수 | Word 폭 | 용량 |
|---|---:|---:|---:|
| A | 196 | 32-bit | 784 B |
| B | 128 | 32-bit | 512 B |
| W0~W3 | 각 29,280 | 32-bit | 총 468,480 B = 457.5 KiB |
| Bias | 163 | 32-bit | 652 B |
| 합계 | 117,607 | 32-bit | 470,428 B = 459.4 KiB |

외부 owner 설정에 따라 접근 MUX를 선택한다. DMA는 7개 Bank의 양방향 전송을, GEMM은 Input·Weight·Bias 읽기와 반대편 Activation Buffer의 결과 저장을 수행한다. ARGMAX는 지정된 A/B Buffer를 읽는다.

**Figure 1-B-1. Memory Wrapper의 SRAM Bank 구성, 접근 경로 및 데이터 Packing.**

#### 1-B-2) 서동민 학생 담당 블록: Accumulator & Postprocess, ARGMAX

**Accumulator & Postprocess**

Accumulator & Postprocess는 네 개의 Lane으로 구성되며, 각 Lane은 32-bit Accumulator Register, 별도의 Result Register 및 후처리 회로를 가진다. MAC Array에서 네 개의 32-bit Partial Sum을 받아 누산하고, 네 개의 8-bit Output을 생성한다.

그룹을 시작할 때 signed 8-bit Bias를 32-bit로 sign extension한 뒤, Fractional Bits 차이에 맞춰 signed shift하는 Bias Alignment를 수행한다. 정렬된 Bias로 Accumulator를 초기화하고 유효한 Partial Sum이 도착할 때마다 누산값을 갱신한다. 유효한 데이터가 없으면 누산값을 유지한다. 그룹 연산이 끝나면 Result Register에 결과를 보존하여 이전 그룹의 후처리·저장과 다음 그룹의 Bias 초기화·누산을 중첩할 수 있다.

후처리는 선택적 ReLU, Arithmetic Right Shift, signed 8-bit Saturation 순서로 수행한다. FC1과 FC2에는 ReLU를 적용하고 FC3에는 적용하지 않는다. 조합 논리로 변환한 결과를 [−128,127]로 제한한 뒤, 네 값을 32-bit Word로 Packing한다. 출력 주소와 Write Enable은 GEMM Controller가 생성하므로 이 모듈은 레이어 번호를 직접 관리하지 않는다.

Signed 8-bit 전체 범위에서 곱셈 결과를 표현하려면 최소 16-bit가 필요하며, 네 곱의 합에는 최소 18-bit가 필요하다. 목표 레이어의 K와 현재 Bias Alignment를 포함해 계산하면 FC1과 FC2의 누산에는 각각 최소 25-bit, FC3에는 최소 23-bit가 필요하다. 실제 구현은 16-bit 곱을 32-bit로 sign extension하고 이후 합산·누산 경로를 32-bit로 구성하므로, 계산한 목표 모델의 Worst-case 범위를 수용한다.

**Figure 1-B-2a. 네 Lane의 Accumulator & Postprocess 구성.**

**Figure 1-B-2b. 단일 Lane의 Bias Alignment, 누산, Result Register 및 후처리 경로.**

**ARGMAX**

ARGMAX는 SRAM에서 읽은 32-bit Word를 SRAM read-data 출력에 유지한 상태에서, 매 cycle signed byte 하나를 선택하여 비교한다. Comparator 하나와 Max/Index Register를 반복 사용한다. 첫 값으로 최댓값을 초기화하고 더 큰 값이 나타날 때만 갱신하므로, 동점이면 먼저 나온 Index를 유지한다.

FC3에서는 세 Word를 읽고 실제 Output 10개를 처리하므로 13 cycles가 소요된다. Padding 두 개는 비교에서 제외하며, 최종 분류 결과는 4-bit Index로 출력한다.

**Figure 1-B-2c. SRAM read-data를 이용한 ARGMAX의 Byte 선택 및 최댓값 갱신 경로.**

#### 1-B-3) 최우은 학생 담당 블록: MAC Array, DMA

**MAC Array**

MAC Array는 signed 8-bit Input 네 개와 Weight 16개로 네 Output Channel의 Partial Sum을 병렬 생성한다. 각 Lane은 곱셈기 네 개와 Adder Tree로 구성되며, 같은 Input 네 개를 모든 Lane이 공유한다. 따라서 Input SRAM에서 추가로 읽지 않고도 16개 곱셈기에 데이터를 공급할 수 있다.

데이터는 Input/Weight Register, Product Register, Adder Tree/Partial Sum Register를 거친다. 16-bit signed 곱을 32-bit로 sign extension하여 Product Register에 저장하고, 각 Lane의 네 곱을 합산하여 32-bit Partial Sum을 출력한다. Valid도 데이터에 맞춰 지연하여 입력과 결과의 대응을 유지한다.

연속 유효 입력에서는 매 cycle 새로운 묶음을 처리하며 최대 16 MACs/cycle의 연산을 발행할 수 있다. 네 Weight Bank와 Input 경로가 공급하는 피연산자는 총 160 bits/cycle이다. 시간에 걸친 Partial Sum 누산은 별도의 Accumulator에서 수행한다.

**Figure 1-B-3a. shared input을 사용하는 4×4 MAC Array.**

**Figure 1-B-3b. 단일 Output Lane의 곱셈, Register 및 Adder Tree 구성.**

**DMA**

DMA는 External DMEM과 Internal SRAM 사이에서 LOAD와 STORE를 수행한다. 외부 제어로부터 전송 방향, Source/Destination Address, Length(Bytes) 및 시작 요청을 받으며, 마지막 Write를 마친 뒤 완료를 반환한다. 전송 데이터의 종류와 레이어에는 의존하지 않는다.

Source read 이후 다음 cycle에 데이터와 목적지 주소를 보관하고, 그다음 cycle에 Destination write를 수행한다. Source와 Destination 주소는 Word마다 4 Byte씩 증가한다. 정해진 synchronous 응답 지연에 맞춰 읽기·데이터 보관·쓰기를 중첩하므로 연속 구간에서 1 Word/cycle, 최대 32 bits/cycle을 전송한다. N Words의 전송 시간은 시작 수락 edge를 제외하고 마지막 write edge를 포함하여 N+2 cycles이다.

**Figure 1-B-3c. DMA의 양방향 전송과 주소·데이터 보관 경로.**

#### 1-B-4) 홍동의 학생 담당 블록: Control Unit (GEMM Controller 및 Top)

GEMM Controller는 시작 시 K/N, Input·Weight·Bias·Output 시작 주소, A/B 선택, Bias/Output Shift 및 ReLU 설정을 수락한다. 한 번의 시작 요청으로 FC Layer 하나를 수행하며 레이어 실행 순서는 외부에서 제어한다.

Output Channel 네 개를 한 그룹으로 처리하고, Counter로 Input 묶음과 Output Group을 순회한다. Input 주소는 그룹 내에서 증가한 뒤 다음 그룹에서 시작 위치로 돌아가고, Weight 주소는 네 Bank에서 동일하게 사용하며 순차 증가한다. Bias와 Output 주소는 그룹마다 한 Word씩 이동한다.

각 모듈의 고정된 처리 지연에 맞춰 SRAM 읽기 요청 이후 1 cycle에 MAC 입력을 전달한다. 그룹의 마지막 피연산자 읽기 요청 이후 5 cycles에 Result Register를 저장하고, 6 cycles에 SRAM에 결과를 저장한다. 마지막 결과 저장을 마치면 GEMM을 종료한다. Top은 Memory Wrapper와 연산·전송 모듈을 연결하고 Word와 byte 사이의 변환 경로를 구성한다.

**Figure 1-B-4. GEMM Controller의 연산 설정, Counter·주소 생성 및 고정 지연 제어.**

## 2. Target AI 모델 설명 및 검증용 데이터 추출 방법 및 결과

### 2-A. Target AI 모델 개요

목표 모델은 MNIST 손글씨 숫자 0~9를 분류하는 MLP(Multi-Layer Perceptron)이다. 28×28 이미지의 784개 픽셀을 입력으로 받아 FC1(784→512), ReLU, FC2(512→128), ReLU, FC3(128→10)을 수행하고 ARGMAX로 분류 결과를 구한다. FC는 Fully Connected Layer이며, 각 FC Layer는 GEMV(General Matrix-Vector Multiplication)로 처리한다.

PE(Processing Element)는 병렬 연산 요소, MAC(Multiply-Accumulate)은 곱셈·누산 연산을 뜻한다. 데이터 적재와 결과 회수에는 DMA(Direct Memory Access)를 사용하고, TB(Testbench)에서 결과를 비교한다.

데이터에는 signed 8-bit FXP(Fixed-point) Per-tensor Quantization을 적용하며 레이어별 Fractional Bits(F)는 다음과 같다.

| Fractional Bits | FC1 | FC2 | FC3 |
|---|---:|---:|---:|
| Input Activation | 5 | 2 | 2 |
| Weight | 7 | 7 | 7 |
| Bias | 9 | 8 | 7 |
| Output Activation | 2 | 2 | 2 |

Bias Alignment 후 32-bit 누산과 출력 Requantization을 수행하고, 이전 Output과 다음 Input의 F를 같게 유지한다. Bias의 F9/F8/F7은 관측 분포를 포화 없이 표현하는 범위를 기준으로 정하였다.

**Figure 2-A. MNIST MLP의 FC Layer 구성과 ReLU·ARGMAX 처리 흐름.**

### 2-B. AI 모델 데이터 추출 방법 및 결과

#### 2-B-1) AI 모델 가중치

학습된 PyTorch Checkpoint에서 FC1~FC3의 Weight와 Bias를 추출하고, 지정된 F에 따라 signed 8-bit FXP로 양자화한다. Weight는 Output Row에 따라 네 Bank로 분배한 뒤 연속된 네 값을 little-endian byte 순서의 32-bit Word로 Packing한다. FC3의 마지막 두 Row에는 Weight와 Bias를 Zero Padding하고, 외부 DMEM에 적재할 `dmem.hex`에 저장한다.

외부 메모리의 데이터 주소는 Bank Base Address에 Layer Offset과 Data Offset을 더해 계산한다. HEX의 줄은 해당 주소가 DMEM 시작 위치에서 떨어진 Word Offset에 대응한다. Python의 변환 결과와 HEX Editor의 저장 내용을 Figure에서 함께 제시한다.

**Figure 2-B-1a. FC2 Weight·Bias의 FP32 값, FXP 코드 및 Python의 Bank별 Packing 결과.**

**Figure 2-B-1b. 외부 DMEM HEX의 FC2 Weight·Bias 배치.**

#### 2-B-2) Input Activation (Input Neuron)

MNIST 픽셀은 `(pixel/255 − 0.1307)/0.3081`로 정규화한 뒤 signed 8-bit FXP F5로 양자화한다. 784개 값을 네 개씩 Packing하여 196 Words를 구성하고 `dmem.hex`에 저장한다.

FC2와 FC3의 Input은 이전 레이어가 생성한 F2 Output을 그대로 사용한다. Python Golden에서 추출한 후속 레이어의 Input HEX는 데이터 확인과 검증에 사용한다.

**Figure 2-B-2a. MNIST Input의 정규화, FXP 변환 및 32-bit Packing 결과.**

**Figure 2-B-2b. 외부 DMEM HEX에 저장된 Input Activation.**

#### 2-B-3) 올바른 연산 검증을 위해 추출한 Output Activation (Output Neuron)

양자화된 Input, Weight 및 Bias를 독립 Python integer Golden Model에 입력하여 레이어별 기대 Output을 계산한다. Golden Model은 32-bit wrap, Bias Alignment, 선택적 ReLU, Arithmetic Right Shift 및 signed 8-bit Saturation을 반영한다.

기대 Output은 네 값씩 32-bit Word로 Packing하고 FC1, FC2, FC3 및 ARGMAX 순서로 `golden.hex`에 저장한다. 이 파일은 TB에서 실제 연산 결과와 비교하는 Golden Output으로 사용한다.

**Figure 2-B-3a. Python Golden Model의 레이어별 기대 Output과 ARGMAX.**

**Figure 2-B-3b. 레이어별 기대 결과를 저장한 Golden HEX.**

### 2-C. AI 모델 연산을 위해 Input Activation, Weight, Output Activation을 AI 가속기 내부에 저장, 가속기 연산 결과를 읽는 방법

검증 환경은 입력과 파라미터의 HEX 데이터를 External DMEM에 적재한다. 외부 제어는 DMA의 Source/Destination Address, Length(Bytes) 및 LOAD 방향을 설정하고 전송을 시작한다. DMA는 지정된 외부 메모리 영역의 Input·Weight·Bias를 Memory Wrapper를 통해 내부 SRAM에 저장한다.

**Figure 2-Ca. External DMEM과 Internal SRAM의 Memory Map.**

연산이 끝나면 A/B Buffer의 Output을 DMA STORE로 외부 Result 영역에 회수한다. ARGMAX Index는 외부 제어를 통해 별도로 기록한다. 내부 Output은 다음 레이어의 Input으로 계속 사용하며, 레이어별 STORE는 결과 검증을 위해 수행한다.

전체 실행 종료 후 TB는 외부 메모리에 기록된 레이어별 Output과 ARGMAX를 Golden Output과 비교한다. 결과 파일을 보존하고 Python에서도 독립 Reference와 비교한다.

**Figure 2-Cb. DMA LOAD/STORE에 의한 데이터 적재·결과 회수 및 TB 비교 과정.**

## 3. AI 가속기를 통한 모델 연산 검증 (GPU 연산과의 비교 결과)

이 절에서는 MNIST test ID0(label 7) 한 장에 대한 기능 검증 결과를 설명한다. 실제 비교 기준은 Python CPU integer FXP Golden이며, GPU FP32 결과와의 비교나 전체 데이터셋의 Test Accuracy와 구분한다. BMEM 기반 검증에서 전체 상주 방식과 레이어별 적재 방식 모두 같은 결과를 얻었으며, 이하 전송·연산 cycles는 레이어별 적재 방식의 기록을 기준으로 한다.

엔진별 소요 cycles는 시작 수락 edge를 제외하고 최종 write edge를 포함하여 계산한다. GEMM의 종료 기준은 마지막 Output의 SRAM 저장 완료이다. 연산 활용률과 이상적 cycles 대비 차이는 5번에서 분석한다.

### 3-A. FC1 연산 결과 (Output Activation, Output Neuron) 비교

FC1은 784개 Input(196 Words)을 받아 512개 Output(128 Words)을 생성한다. Input 784 B를 A에 LOAD하고, Weight는 Bank마다 25,088 Words, Bias는 128 Words를 적재한다. GEMM 결과는 B에 저장한 뒤 검증을 위해 외부 DMEM으로 STORE한다.

Input LOAD에는 198 cycles, Weight LOAD에는 Bank당 25,090 cycles로 네 Bank 합계 100,360 cycles가 소요된다. Bias LOAD는 130 cycles, GEMM은 25,222 cycles, Output STORE는 130 cycles이다. TB에서 512개 Output이 모두 Golden과 일치하였고 mismatch는 0이었다.

**Figure 3-A-1. FC1 Input의 외부 DMEM 읽기와 내부 Buffer A 쓰기 파형.**

**Figure 3-A-2. FC1 Weight의 대표 Bank LOAD 파형.**

**Figure 3-A-3. FC1 연산 시작과 SRAM 읽기·MAC 입력·누산 파형.**

**Figure 3-A-4. FC1 마지막 연산과 SRAM 결과 저장·완료 파형.**

**Figure 3-A-5. FC1 Output Group 전환과 결과 저장·다음 Bias 초기화의 중첩 파형.**

**Figure 3-A-6. FC1 Output 512개의 Golden 비교 결과.**

### 3-B. FC2 연산 결과 (Output Activation, Output Neuron) 비교

FC2는 B에 저장된 FC1 Output 512개를 Input으로 사용하여 Output 128개를 A에 생성한다. Input의 외부 재LOAD 없이 Weight를 Bank마다 4,096 Words, Bias를 32 Words 적재한다.

Weight LOAD는 Bank당 4,098 cycles로 네 Bank 합계 16,392 cycles이며, Bias LOAD는 34 cycles이다. GEMM은 4,134 cycles, Output STORE는 34 cycles가 소요된다. TB에서 Output 128개가 모두 Golden과 일치하였고 mismatch는 0이었다.

**Figure 3-B-1. Buffer B의 동일 주소에 대한 FC1 Output 쓰기와 FC2 Input 읽기 파형.**

**Figure 3-B-2. FC2 Weight의 대표 Bank LOAD 파형.**

**Figure 3-B-3. FC2 연산 시작과 Input 공급·누산 파형.**

**Figure 3-B-4. FC2 마지막 연산과 Buffer A 결과 저장·완료 파형.**

**Figure 3-B-5. FC2 Output 128개의 Golden 비교 결과.**

### 3-C. FC3 연산 결과 (Output Activation, Output Neuron) 비교

FC3는 A의 FC2 Output 128개를 Input으로 사용하고, 실제 Output 10개와 Padding 2개를 B에 저장한다. Input의 외부 재LOAD 없이 Weight를 Bank마다 96 Words, Bias를 3 Words 적재한다.

Weight LOAD는 Bank당 98 cycles로 네 Bank 합계 392 cycles이며, Bias LOAD는 5 cycles이다. GEMM은 105 cycles, Output STORE는 5 cycles가 소요된다. TB에서 Output 10개와 Padding 2개가 모두 Golden과 일치하였고 mismatch는 0이었다. ARGMAX는 13 cycles 동안 처리하여 기대값과 같은 Index 7을 출력하였다.

세 FC Layer의 GEMM은 합계 29,461 cycles이며, ARGMAX를 포함한 엔진 연산 구간은 29,474 cycles이다.

**Figure 3-C-1. Buffer A의 동일 주소에 대한 FC2 Output 쓰기와 FC3 Input 읽기 파형.**

**Figure 3-C-2. FC3 Weight의 대표 Bank LOAD 파형.**

**Figure 3-C-3. FC3 연산 시작과 Input 공급·누산 파형.**

**Figure 3-C-4. FC3 마지막 연산과 Buffer B 결과 저장·완료 파형.**

**Figure 3-C-5. FC3 Output 10개·Padding 2개 및 ARGMAX의 Golden 비교 결과.**

### 3-D. FP32 기반 MNIST 수행 및 가속기의 MNIST 수행 Test Accuracy 비교

| 항목 | FP32 | FXP | RTL |
|---|---|---|---|
| 정답 수 / 10,000 |  |  |  |
| Test Accuracy |  |  |  |

**Figure 3-D-1. Python GPU의 FP32·FXP MNIST Test Accuracy 비교 결과.**

**Figure 3-D-2. RTL MNIST Test Accuracy와 진행률별 Compute Cycles·Runtime.**

## 4. AI 가속기 하드웨어 설계 주요 결과

### 4-A. Schematic

#### 4-A-1) 전체 AI 가속기 (프로세서) Schematic

**Figure 4-A-1. 전체 AI 가속기의 Schematic.**

#### 4-A-2) 권준형: Memory Wrapper

**Figure 4-A-2. Memory Wrapper의 SRAM Bank와 접근 경로 Schematic.**

#### 4-A-3) 서동민: Accumulator & Postprocess, ARGMAX

**Figure 4-A-3a. Accumulator & Postprocess의 전체 및 단일 Lane Schematic.**

**Figure 4-A-3b. ARGMAX의 비교·최댓값 저장 회로 Schematic.**

#### 4-A-4) 최우은: MAC Array, DMA

**Figure 4-A-4a. MAC Array의 전체 및 주요 곱셈·합산 회로 Schematic.**

**Figure 4-A-4b. DMA의 전송 제어와 데이터 경로 Schematic.**

#### 4-A-5) 홍동의: Control Unit / GEMM Controller

**Figure 4-A-5. GEMM Controller의 제어 회로 Schematic.**

### 4-B. 주요 성능 수치

#### 4-B-1) Device Utilization Diagram

**Figure 4-B-1. 배치·배선된 AI 가속기의 Device Utilization Diagram.**

#### 4-B-2) Resource Usage Report

**Figure 4-B-2. AI 가속기의 Resource Usage Report.**

#### 4-B-3) Timing Analysis Results (Timing Constraint Margin Check)

**Figure 4-B-3a. XDC의 Clock 설정.**

**Figure 4-B-3b. Design Timing Summary.**

#### 4-B-4) Power

**Figure 4-B-4a. Power Summary.**

**Figure 4-B-4b. On-Chip Components별 Power 분석.**

## 5. 자체 평가 및 결론

### 5-A. 설계한 프로세서의 강점

본 설계는 32-bit Word에 저장하는 8-bit 값 네 개, 네 Weight Bank, 네 Output Lane 및 4×4 MAC Array의 처리 단위를 일치시켰다. 네 Weight Bank는 같은 주소를 사용하고 Input은 Output Group마다 반복해서 읽으며, Weight·Bias·Output은 정해진 순서로 이동한다. 이 배치를 통해 Counter와 순차 주소를 중심으로 제어를 구성하였다. Input과 Output의 형식을 통일하고 목표 모델의 파라미터와 중간 Activation을 내부에 유지하여 레이어 사이의 재배치·복사·외부 전송을 줄인다.

PE와 누산 경로를 기준으로 보면 Input은 네 Output Lane에서 공유되고, Weight는 각 곱셈에 한 번 사용된다. Output/PSUM은 네 곱을 하나의 부분합으로 합산한 뒤 K/4회 발행 동안 Accumulator에 유지한다.

| 항목 | Input | Weight | Output/PSUM |
|---|---:|---:|---:|
| Spatial Reuse | 4 | 1 | 4 |
| Temporal Reuse | 1 | 1 | K/4 |
| 이상적 B/W (bits/cycle) | 32 | 128 | 32/(K/4) |

Input과 Weight의 공급량은 각각 32 bits/cycle과 128 bits/cycle이다. Output Stationary는 32-bit PSUM을 누산 경로에 유지하고, 최종 8-bit Output 네 개만 한 Word로 저장한다. 발행 구간의 평균 Output write B/W는 `32/(K/4) bits/cycle`이며 FC1은 0.163, FC2는 0.250, FC3는 Padding을 포함하여 1.000 bits/cycle이다. 이는 Bias 접근과 발행 공백을 제외한 평균으로 순간 write 폭 32-bit와 구분한다.

**Figure 5-A-2. PE·누산 경로의 Input, Weight 및 Output/PSUM 재사용 관계.**

이상적 연산 cycles는 유효 MAC 수 `K×N`을 최대 발행량 16으로 나눈 값이다. 실제 소요 cycles는 GEMM Start 수락 직후부터 마지막 Output의 SRAM 저장 완료까지로 계산하며, 시작 수락 edge를 제외하고 마지막 write edge를 포함한다.

| 항목 | FC1 | FC2 | FC3 |
|---|---:|---:|---:|
| 유효 MAC 수 | 401,408 | 65,536 | 1,280 |
| 이상적 cycles | 25,088 | 4,096 | 80 |
| 실제 cycles | 25,222 | 4,134 | 105 |
| 유효 MAC 활용률 | 99.47% | 99.08% | 76.19% |

유효 MAC 활용률은 이상적 cycles를 실제 cycles로 나누어 계산한다. FC1과 FC2는 각각 99.47%, 99.08%로 주어진 16개 MAC의 연산 상한에 근접하였다. 이상적 값에 추가되는 cycles는 최초 준비, Output Group 사이의 read gap 및 마지막 결과 처리·저장에서 발생한다.

| 비발행 원인 | FC1 | FC2 | FC3 |
|---|---:|---:|---:|
| 최초 연산 준비 | 1 | 1 | 1 |
| Output Group 전환 read gap | 127 | 31 | 2 |
| 마지막 결과 처리/저장 | 6 | 6 | 6 |
| 합계 (cycles) | 134 | 38 | 9 |

그룹 전환에는 1 cycle의 read gap이 있으며, 최초 Bias 초기화는 첫 MAC Input과 겹친다. 누산·Result capture·write도 다른 묶음의 발행과 중첩되므로 이 시간을 별도 stall로 중복 합산하지 않는다.

FC3의 처음 8개 Output은 유효 MAC 1,024개를 64 cycles 동안 cycle당 16개씩 처리한다. 마지막 2개 Output은 유효 MAC 256개를 32 cycles 동안 cycle당 8개씩 처리하므로, 발행 중 유효 비율이 처음 두 그룹의 100%에서 마지막 그룹의 50%로 줄어든다. 이는 추가 stall이 아니라 마지막 그룹의 유효 Lane 감소에 따른 결과이다.

따라서 FC3의 유효 연산 하한은 80 cycles이지만 실제로는 96 cycles를 발행하고, 비발행 9 cycles를 더해 105 cycles가 소요된다. 발행 중 유효 MAC 비율은 83.33%, 전체 cycle 중 발행률은 91.43%이며, 최종 유효 MAC 활용률은 76.19%이다.

내부 Input/Weight 경로의 Roofline은 연산 상한 16 MACs/cycle과 공급량 20 Bytes/cycle을 기준으로 한다. Ridge는 0.8 MACs/Byte이고 Arithmetic Intensity는 약 0.79956 MACs/Byte이며, 측정 기반 처리량은 약 15.893 MACs/cycle이다. Figure는 Bias와 Output을 제외한 내부 피연산자 공급과 연산 상한의 관계를 보여준다.

**Figure 5-A-5. 내부 Input/Weight 경로의 Roofline과 측정 기반 처리량.**

연산 크기·데이터 시작 주소·Quantization 설정을 바꾸고 소프트웨어의 Packing·Encoding·연산 순서를 조정하여 같은 하드웨어를 재사용할 수 있다. 레이어별 적재와 분할 연산을 통한 더 큰 모델 처리, Matrix Multiplication 및 Convolution으로의 적용도 검토할 수 있다.

### 5-B. 설계한 프로세서의 단점 (설계에서 아쉬운 점)

Output Stationary는 Output Group이 바뀔 때 Input Vector를 SRAM에서 다시 읽으며, Input과 Weight의 PE 공급 경로에는 Temporal Reuse가 없다. SRAM의 Weight를 여러 이미지의 순차 연산에 재사용할 수 있지만, 여러 이미지를 병렬 처리하며 Weight를 공유하는 기능은 없다. 또한 고정된 네 Output Lane 때문에 Output 수가 4의 배수가 아니면 Padding에 따른 효율 저하가 발생한다.

A/B Buffer의 비대칭 용량과 Weight·Bias 저장 공간은 처리 가능한 모델 크기를 제한한다. 외부 파라미터 적재가 잦으면 DMA 전송이 병목이 될 수 있으며, 현재는 DMA와 GEMM을 순차 실행하므로 전송과 연산을 중첩할 수 없다.

곱셈기는 DSP를 사용하지 않고 Logic으로 매핑되어 있다. PE나 Batch 처리 경로를 확대할 때는 LUT 자원 부담이 증가할 수 있다.

### 5-C. 개선 가능성

기존 Output Stationary와 주요 연산 모듈을 유지하면서 Batch 병렬 처리와 데이터 재사용을 확대하는 방향을 검토할 수 있다. MAC·Accumulator·Activation Buffer를 복제하고 Weight Bank를 공유하면 여러 Input Vector를 병렬 처리하며 Weight를 재사용할 수 있다. Input Buffer/cache와 Weight 보존·공유 공급 경로를 보완하여 그룹 및 Batch 사이의 반복 접근도 줄일 수 있다.

Convolution Adapter로 Window 추출과 재배치를 수행하면 기존 MAC·Accumulator·Weight Banking을 활용하는 범위를 넓힐 수 있다. Accumulator의 32-bit Partial Sum을 유지하고 다시 입력하도록 확장하면 마지막 Tile에서만 후처리하는 분할 연산을 구성할 수 있다.

추가 Buffer와 Bank별 제어를 통해 DMA 전송과 연산을 중첩하면 데이터 적재 지연을 줄일 수 있다. 곱셈기의 DSP mapping은 LUT 부담을 완화하는 방안으로 검토할 수 있다.

**Figure 5-C. Weight Bank를 공유하고 연산 경로를 복제하는 Batch 병렬 처리 개선안.**

## 6. 팀원 별 역할 설명

| 팀원 | 담당 역할 |
|---|---|
| 권준형 | Memory Wrapper 설계, 발표 준비 |
| 서동민 | Accumulator & Postprocess, ARGMAX 설계, 보고서 제작 |
| 최우은 | MAC Array, DMA 설계, 발표자료(PPT) 제작 |
| 홍동의 | GEMM Controller 및 Top 모듈 설계, 전체 모듈 통합, Tester 및 Testbench를 포함한 검증 환경 구축 |
