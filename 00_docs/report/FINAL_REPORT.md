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

<!-- FIGURE_CHOICES_BEGIN 1-A -->
<details open>
<summary>검토 1-A A · 추천 구성: 확정 역할이 표시된 전체 구조</summary>

<small>검토 패널 1-A A-1 · I051</small>

[![1-A A-1 · I051 · Fig_1-A_draft.png](<../assets/report/report_images/Fig_1-A_draft.png>)](<../assets/report/report_images/Fig_1-A_draft.png>)

</details>

<details>
<summary>검토 1-A B · 대안: 이전 전체 연결도 — Tester/IC 제외·역할 표시 필요</summary>

<small>검토 패널 1-A B-1 · I147</small>

[![1-A B-1 · I147 · architecture.png](<../assets/report/evidence/01_architecture/architecture.png>)](<../assets/report/evidence/01_architecture/architecture.png>)

</details>

<!-- FIGURE_CHOICES_END 1-A -->

본 AI 가속기는 MNIST 손글씨 분류를 위한 MLP의 FC Layer 연산을 수행하도록 설계하였다. GEMV 기반의 연산 구조를 사용하며, 연산 크기, 데이터의 시작 주소 및 후처리 설정을 변경하여 동일한 하드웨어를 여러 FC Layer에서 사용할 수 있다.

가속기는 Memory Wrapper, MAC Array, Accumulator & Postprocess, GEMM Controller, DMA 및 ARGMAX로 구성된다. DMA를 통해 Input, Weight 및 Bias를 내부 SRAM에 적재하면, GEMM Controller의 제어에 따라 Memory Wrapper가 연산에 필요한 데이터를 공급한다. MAC Array에서 생성한 Partial Sum은 Accumulator & Postprocess에서 누산 및 후처리되며, 연산 결과는 내부 SRAM에 저장된다. 마지막 FC Layer의 연산이 완료되면 ARGMAX를 통해 최종 분류 결과를 산출한다. Datapath와 Control Logic을 분리하여 각 연산 모듈이 모델 구조나 현재 레이어에 대한 정보를 별도로 관리하지 않고 입력 데이터와 제어 신호에 따라 동작하도록 설계하였다.

연산에는 4×4 PE를 사용하며, 최대 16 MACs/cycle의 연산이 가능하다. Input, Weight, Bias 및 Output은 Signed 8-bit FXP로 표현하고, Partial Sum 및 누산값은 32-bit로 처리한다. 내부 메모리는 총 7개의 SRAM Bank로 구성되며, 논리 용량은 약 459.4 KiB이다. MAC Array에는 매 cycle 총 160 bits의 피연산자를 공급할 수 있으며, DMA는 연속 전송 구간에서 매 cycle 32 bits의 데이터를 전송한다.

4개의 Output Channel을 동시에 연산하는 구조에 맞추어 데이터를 32-bit Word 단위로 Packing하고 Weight Banking을 적용하였다. Input과 Output의 저장 형식을 동일하게 구성하여 이전 레이어의 연산 결과를 별도의 데이터 재배치 없이 다음 레이어의 Input으로 사용할 수 있다. 또한 목표 모델의 전체 Weight와 Bias를 내부 SRAM에 적재할 수 있으며, A/B Activation Buffer를 이용하여 중간 Activation을 외부 메모리로 전송하지 않고 목표 모델의 End-to-End 추론을 수행할 수 있다.

FC3의 Output Channel 수는 10개로, 병렬 연산 단위인 4의 배수가 아니다. 이를 처리하기 위해 Weight 및 Bias에 2개 Output Channel에 해당하는 Zero Padding을 적용하였다. 따라서 별도의 예외 연산 회로 없이 모든 FC Layer에서 동일한 연산 구조를 사용할 수 있으며, ARGMAX에서는 Padding을 제외한 10개의 유효한 출력값만 비교한다.

설계에는 Artix-7(xc7a100tcsg324-1) FPGA와 Vivado 2025.2를 사용하였다. XSim을 통해 RTL Simulation을 수행하고, BMG IP를 적용한 설계에 대해 합성 및 배치배선을 수행하였다. 목표 동작 주파수는 100 MHz로 설정하였다.

### 1-B. 주요 블록별 (학생별) 구조 (Block Diagram)

#### 1-B-1) 권준형 학생 담당 블록: Memory Wrapper

*Figure: Block Diagram of Essential Blocks (Student 1)*

<!-- FIGURE_CHOICES_BEGIN 1-B-1 -->
<details open>
<summary>검토 1-B-1 A · 추천 구성: Banking·Packing·Ping-pong 중심</summary>

<small>검토 패널 1-B-1 A-1 · I052</small>

[![1-B-1 A-1 · I052 · Fig_1-B-1_draft.png](<../assets/report/report_images/Fig_1-B-1_draft.png>)](<../assets/report/report_images/Fig_1-B-1_draft.png>)

</details>

<details>
<summary>검토 1-B-1 B · 대안: 이전 Bank access / read MUX 중심</summary>

<small>검토 패널 1-B-1 B-1 · I152</small>

[![1-B-1 B-1 · I152 · memory_detail.png](<../assets/report/evidence/01_architecture/memory_detail.png>)](<../assets/report/evidence/01_architecture/memory_detail.png>)

</details>

<!-- FIGURE_CHOICES_END 1-B-1 -->

Memory Wrapper는 Weight, Bias, Input 및 Output Activation을 저장하고 각 연산 모듈에 필요한 데이터를 공급한다. DMA를 통해 외부 메모리와 내부 SRAM 사이의 데이터 전송이 이루어진다. Partial Sum은 Accumulator Register에 유지되므로 별도의 Partial Sum 저장용 SRAM은 사용하지 않는다.

내부 SRAM은 2개의 Activation Buffer, 4개의 Weight Bank 및 1개의 Bias Bank로 구성된다. 각 SRAM은 독립적으로 접근할 수 있으며, 연속된 8-bit 데이터 4개를 하나의 32-bit Word로 저장한다. Packing 시 첫 번째 데이터는 Word의 하위 8-bit에 배치한다.

Weight 행렬에서는 하나의 Output Channel에 대응하는 연속된 Weight 4개를 하나의 Word로 구성하고, 연속된 4개 Output Channel에 대응하는 Weight 행을 각각 Weight Bank 0~3에 분배한다. 따라서 4개의 Weight Bank에 동일한 주소를 전달하여 Weight 16개를 동시에 읽을 수 있다. 하나의 Input Word는 4개의 Output Lane에서 공유되므로 매 cycle Input 32-bit와 Weight 128-bit를 공급할 수 있다. Bias 역시 연속된 Output Channel 4개에 대응하는 값을 하나의 Word로 저장한다.

Single-port SRAM에서 Input 읽기와 Output 쓰기가 충돌하지 않도록 Activation Buffer를 A와 B로 분리하고 Ping-pong 방식으로 사용하였다. FC1은 Buffer A에서 읽어 Buffer B에 저장하고, FC2는 Buffer B에서 읽어 Buffer A에 저장하며, FC3는 다시 Buffer A에서 읽어 Buffer B에 저장한다. 이처럼 레이어마다 두 Buffer의 역할을 전환하여 중간 Activation을 별도의 복사나 데이터 재배치 없이 사용할 수 있다.

SRAM의 용량은 목표 모델의 전체 파라미터와 각 Buffer에 저장해야 하는 최대 Activation 크기를 기준으로 결정하였다. Buffer A와 Buffer B에는 각각 196 Words(784 B)와 128 Words(512 B)를 할당하였다. 4개의 Weight Bank는 각각 29,280 Words로 구성되며, 합계 용량은 457.5 KiB이다. Bias Bank는 163 Words(652 B)로 구성하였다. FC3의 Padding을 포함한 전체 SRAM의 논리 용량은 470,428 B로, 약 459.4 KiB이다.

각 SRAM은 Block Memory Generator(BMG) IP를 사용하여 읽기 지연이 1 cycle인 Single-port SRAM으로 구현하였다. 외부에서 전달된 접근 선택 신호에 따라 Multiplexer로 DMA, GEMM 및 ARGMAX의 메모리 접근 경로를 선택한다. DMA는 전달된 주소에 따라 7개의 SRAM Bank 모두에 대해 읽기 및 쓰기를 수행할 수 있다.

#### 1-B-2) 서동민 학생 담당 블록: Accumulator & Postprocess, ARGMAX

*Figure: Block Diagram of Essential Blocks (Student 2)*

<!-- FIGURE_CHOICES_BEGIN 1-B-2 -->
<details open>
<summary>검토 1-B-2 A · 추천 구성: 병렬·단일 Lane·ARGMAX의 세 패널</summary>

<small>검토 패널 1-B-2 A-1 · I053</small>

[![1-B-2 A-1 · I053 · Fig_1-B-2a.png](<../assets/report/report_images/Fig_1-B-2a.png>)](<../assets/report/report_images/Fig_1-B-2a.png>)

<small>검토 패널 1-B-2 A-2 · I054</small>

[![1-B-2 A-2 · I054 · Fig_1-B-2b.png](<../assets/report/report_images/Fig_1-B-2b.png>)](<../assets/report/report_images/Fig_1-B-2b.png>)

<small>검토 패널 1-B-2 A-3 · I055</small>

[![1-B-2 A-3 · I055 · Fig_1-B-2c.png](<../assets/report/report_images/Fig_1-B-2c.png>)](<../assets/report/report_images/Fig_1-B-2c.png>)

</details>

<details>
<summary>검토 1-B-2 B · 참고: 이전 ARGMAX 간략안 — A의 ARGMAX보다 정보 부족</summary>

<small>검토 패널 1-B-2 B-1 · I137</small>

[![1-B-2 B-1 · I137 · image3.png](<../assets/report/report_images/image3.png>)](<../assets/report/report_images/image3.png>)

</details>

<!-- FIGURE_CHOICES_END 1-B-2 -->

Accumulator & Postprocess는 4개의 독립적인 병렬 연산 Lane으로 구성된다. 각 Lane에는 32-bit Accumulator Register, Result Register 및 후처리 회로가 있으며, MAC Array에서 전달된 32-bit Partial Sum 4개를 입력받아 8-bit Output 4개를 생성한다.

Bias 초기화 신호가 입력되면 8-bit Bias를 32-bit로 Sign Extension하고, Fractional Bits의 차이만큼 Shift하여 Accumulator의 초기값으로 저장한다. 이후 유효한 Partial Sum이 입력될 때마다 누산을 수행하며, 결과 저장 신호가 입력되면 최종 누산값을 Result Register에 저장한다. 필요한 누산 횟수는 모듈 내부에서 별도로 관리하지 않는다. Result Register를 Accumulator Register와 분리하였으므로 이전 출력의 후처리 및 저장과 다음 출력의 Bias 초기화 및 누산을 중첩하여 수행할 수 있다.

Signed 8-bit 피연산자의 전체 표현 범위와 현재 모델의 Bias 정렬 조건을 고려하면, FC1, FC2 및 FC3의 누산에 필요한 최소 Bit Width는 각각 25-bit, 25-bit 및 23-bit이다. 32-bit Accumulator를 사용하여 목표 모델에서 필요한 누산 범위를 충분히 수용하고 추가적인 표현 범위를 확보하였다.

후처리 과정에서는 외부 설정 신호에 따라 ReLU의 적용 여부를 선택한다. FC1과 FC2에서는 ReLU를 적용하고, FC3에서는 적용하지 않는다. 이후 Arithmetic Right Shift를 통해 설정된 Output의 Fractional Bits에 맞게 변환하고, Saturation을 통해 Signed 8-bit의 표현 범위인 −128~127을 벗어나지 않도록 한다. 변환된 8-bit 결과 4개는 하나의 32-bit Word로 Packing하여 Memory Wrapper에 전달한다. 결과를 저장할 주소와 Write Enable은 GEMM Controller에서 생성하며, Accumulator & Postprocess는 현재 레이어에 대한 정보 없이 입력된 설정값과 제어 신호에 따라 동작한다.

ARGMAX는 지정된 시작 주소에서 SRAM의 32-bit Word를 읽고, 유지된 읽기 데이터에서 8-bit Signed 값을 매 cycle 하나씩 선택하여 순차적으로 비교한다. 현재 최댓값보다 큰 값이 입력되면 최댓값과 해당 Index를 갱신하며, 하나의 Word에 대한 비교가 완료되면 다음 Word를 읽는다. 외부에서 설정한 데이터 개수만큼 비교한 후 최댓값에 해당하는 Index를 출력한다. 비교 대상의 크기가 작으므로 하나의 Comparator를 반복 사용하는 방식으로 구현하였다. FC3의 유효한 출력값 10개에 대해서는 3회의 Word 읽기와 10회의 비교를 통해 총 13 cycles에 연산을 완료하며, Padding에 해당하는 2개의 출력값은 비교에서 제외한다.

#### 1-B-3) 최우은 학생 담당 블록: MAC Array, DMA

*Figure: Block Diagram of Essential Blocks (Student 3)*

<!-- FIGURE_CHOICES_BEGIN 1-B-3 -->
<details open>
<summary>검토 1-B-3 A · 추천 구성: 병렬 Array·상세 Lane·간략 DMA</summary>

<small>검토 패널 1-B-3 A-1 · I056</small>

[![1-B-3 A-1 · I056 · Fig_1-B-3a.png](<../assets/report/report_images/Fig_1-B-3a.png>)](<../assets/report/report_images/Fig_1-B-3a.png>)

<small>검토 패널 1-B-3 A-2 · I151</small>

[![1-B-3 A-2 · I151 · mac_lane.png](<../assets/report/evidence/01_architecture/mac_lane.png>)](<../assets/report/evidence/01_architecture/mac_lane.png>)

<small>검토 패널 1-B-3 A-3 · I058</small>

[![1-B-3 A-3 · I058 · Fig_1-B-3c_draft.png](<../assets/report/report_images/Fig_1-B-3c_draft.png>)](<../assets/report/report_images/Fig_1-B-3c_draft.png>)

</details>

<details>
<summary>검토 1-B-3 B · 보완: 간략 Lane·상세 DMA — 필요 패널 교체용</summary>

<small>검토 패널 1-B-3 B-1 · I057</small>

[![1-B-3 B-1 · I057 · Fig_1-B-3b_draft.png](<../assets/report/report_images/Fig_1-B-3b_draft.png>)](<../assets/report/report_images/Fig_1-B-3b_draft.png>)

<small>검토 패널 1-B-3 B-2 · I148</small>

[![1-B-3 B-2 · I148 · dma_detail.png](<../assets/report/evidence/01_architecture/dma_detail.png>)](<../assets/report/evidence/01_architecture/dma_detail.png>)

</details>

<!-- FIGURE_CHOICES_END 1-B-3 -->

MAC Array는 Signed 8-bit Input 4개와 Weight 16개를 입력받아 4개의 Output Channel에 대한 Partial Sum을 병렬로 생성한다. 4×4 PE 구조로 총 16개의 병렬 곱셈기와 4개의 Output Lane을 구성하였으며, 각 Lane의 곱셈 결과 4개는 Adder Tree를 통해 합산되어 32-bit Partial Sum으로 출력된다. 동일한 Input 4개를 4개의 Output Lane에서 공유함으로써 Input의 Spatial Reuse를 활용하고 SRAM 접근량을 줄일 수 있다. 이에 필요한 피연산자는 Activation Buffer와 4개의 Weight Bank를 통해 공급한다.

Input과 Weight는 먼저 입력 Register에 저장된다. 8×8-bit 곱셈으로 생성된 16-bit 결과는 32-bit로 Sign Extension하여 Product Register에 저장하며, 이후 Adder Tree에서 합산한 값을 Partial Sum Register에 저장한다. 4개의 곱셈 결과를 합산하는 데 필요한 최소 Bit Width는 18-bit이지만, 실제 설계에서는 32-bit 데이터 경로를 사용하였다. 각 연산의 결과를 Register에 저장하는 구조를 통해 매 cycle 새로운 Input과 Weight를 입력받아 Partial Sum을 연속적으로 생성할 수 있으며, 최대 연산량은 16 MACs/cycle이다.

입력 데이터에 대응하는 Partial Sum의 출력 시점을 표시하기 위해 Valid 신호를 데이터 처리 과정에 맞추어 지연시킨다. MAC Array는 현재 레이어나 전체 연산 크기와 관계없이 입력된 데이터에 대한 연산을 수행한다.

DMA는 외부 DMEM과 내부 SRAM 사이의 데이터 전송을 담당하며, 32-bit Word 단위로 동작한다. LOAD는 외부 DMEM에서 내부 SRAM으로, STORE는 내부 SRAM에서 외부 DMEM으로 데이터를 전송하는 과정이다. 전송 방향, Source Address, Destination Address 및 Length를 입력받으면 Source의 데이터를 읽고, 읽은 데이터와 대응하는 Destination Address를 저장한 후 목적지에 데이터를 쓴다. Source Address와 Destination Address는 Word마다 4 Bytes씩 증가한다.

읽기와 쓰기 과정을 중첩하여 연속 전송 구간에서 매 cycle 1 Word를 처리할 수 있으며, N Words의 전송에는 N+2 cycles가 소요된다. 마지막 Word의 쓰기가 완료되면 전송 완료 신호를 출력한다. DMA는 전송하는 데이터의 종류나 레이어 정보와 관계없이 외부에서 전달된 설정값에 따라 주소를 생성하고 메모리 접근을 제어한다.

#### 1-B-4) 홍동의 학생 담당 블록: Control Unit (GEMM Controller 및 Top)

*Figure: Block Diagram of Essential Blocks (Student 4)*

<!-- FIGURE_CHOICES_BEGIN 1-B-4 -->
<details open>
<summary>검토 1-B-4 A · 추천 구성: 확정 본문의 설정·주소·지연 제어</summary>

<small>검토 패널 1-B-4 A-1 · I059</small>

[![1-B-4 A-1 · I059 · Fig_1-B-4_draft.png](<../assets/report/report_images/Fig_1-B-4_draft.png>)](<../assets/report/report_images/Fig_1-B-4_draft.png>)

</details>

<details>
<summary>검토 1-B-4 B · 대안: 이전 FSM/Parameter Register 상세안 — 단순화 필요</summary>

<small>검토 패널 1-B-4 B-1 · I149</small>

[![1-B-4 B-1 · I149 · gemm_detail.png](<../assets/report/evidence/01_architecture/gemm_detail.png>)](<../assets/report/evidence/01_architecture/gemm_detail.png>)

</details>

<!-- FIGURE_CHOICES_END 1-B-4 -->

GEMM Controller는 각 연산 모듈의 동작과 메모리 접근을 제어한다. 연산을 시작할 때 Input 및 Output Channel 수(K, N), Input, Weight, Bias 및 Output의 시작 주소, Activation Buffer의 선택 정보와 Bias Shift, Output Shift 및 ReLU 설정을 입력받아 하나의 FC Layer 연산을 수행한다.

연산은 연속된 4개 Output Channel을 단위로 진행된다. 매 cycle Input 4개와 Weight 16개를 읽도록 제어하며, Input Channel 수에 따라 필요한 누산 횟수를 결정하고 Output Channel 수에 따라 이러한 연산의 전체 반복 횟수를 결정한다. Counter를 사용하여 연산 진행 상태를 관리하고, 4개 Output Channel의 연산을 마치면 다음 4개 Output Channel에 대한 연산을 진행한다.

Input의 주소는 연산 중 순차적으로 증가하고, 다음 4개 Output Channel의 연산을 시작할 때 기존 시작 주소로 복귀한다. Weight의 주소는 전체 연산 동안 순차적으로 증가하며 4개의 Weight Bank에 동일한 주소를 전달한다. Bias의 읽기 주소와 Output의 쓰기 주소는 4개 Output Channel의 연산을 단위로 한 Word씩 증가한다.

각 모듈의 고정된 데이터 처리 지연을 고려하여 SRAM의 읽기 및 쓰기 신호, MAC 입력 Valid, Bias 초기화 및 Result Register 저장 신호를 생성한다. SRAM 읽기 요청 이후 1 cycle에 MAC으로 피연산자를 입력하며, 각 4개 Output Channel의 마지막 피연산자 읽기 요청 이후 5 cycles에 최종 누산값을 Result Register에 저장하고 6 cycles에 후처리 결과를 SRAM에 저장한다. 마지막 Output의 저장이 완료되면 연산 완료 신호를 출력한다.

연속적인 연산을 위해 매 cycle 새로운 피연산자의 읽기 요청을 생성하며, 다음 4개 Output Channel의 연산으로 전환하는 과정에서는 1 cycle의 읽기 공백이 발생한다. 이전 출력의 후처리 및 저장과 다음 출력의 Bias 초기화 및 누산을 중첩하여 연산 공백을 줄였다. Top 모듈은 Memory Wrapper, 연산 모듈 및 DMA를 연결하며, 외부에서 전달된 설정값과 제어 신호에 따라 데이터 전송, FC Layer 연산 및 ARGMAX를 수행하도록 구성하였다.

## 2. Target AI 모델 설명 및 검증용 데이터 추출 방법 및 결과

### 2-A. Target AI 모델 개요

*Figure: AI Model Overview*

<!-- FIGURE_CHOICES_BEGIN 2-A -->
<details open>
<summary>검토 2-A A · 추천 구성: MNIST MLP 구조</summary>

<small>검토 패널 2-A A-1 · I060</small>

[![2-A A-1 · I060 · Fig_2-A_draft.png](<../assets/report/report_images/Fig_2-A_draft.png>)](<../assets/report/report_images/Fig_2-A_draft.png>)

</details>

<!-- FIGURE_CHOICES_END 2-A -->

가속 대상 모델은 MNIST 손글씨 숫자 분류를 위한 MLP(Multi-Layer Perceptron)이다. 28×28 크기의 이미지를 784개의 Input Channel로 변환하여 FC1(784→512), FC2(512→128) 및 FC3(128→10)의 연산을 순차적으로 수행한다. FC1과 FC2의 연산 이후에는 ReLU를 적용하며, FC3의 출력에 대해 ARGMAX를 수행하여 최종 분류 결과를 산출한다.

본 보고서에서 FC는 Fully Connected Layer, GEMV는 General Matrix-Vector Multiplication, PE는 Processing Element, MAC은 Multiply-Accumulate를 의미한다. FXP는 Fixed-point, PSUM은 Partial Sum, DMA는 Direct Memory Access, SRAM은 Static Random-Access Memory, DMEM은 Data Memory, TB는 Testbench를 의미한다.

모델의 Weight, Bias 및 Activation에는 Signed 8-bit FXP 기반의 Per-tensor Quantization을 적용하였다. 연산 과정에서 곱셈 결과와 Bias를 32-bit로 Sign Extension하고 Fractional Bits를 일치시켜 32-bit 누산을 수행한다. 누산이 완료된 값은 설정된 Output Bit Width 및 Fractional Bits에 맞추어 Requantization한다. 각 레이어에 적용한 Fractional Bits는 다음과 같다.

| Fractional Bits | FC1 | FC2 | FC3 |
|---|---:|---:|---:|
| Input Activation | 5 | 2 | 2 |
| Weight | 7 | 7 | 7 |
| Bias | 9 | 8 | 7 |
| Output Activation | 2 | 2 | 2 |

이전 레이어의 Output Activation을 다음 레이어의 Input Activation으로 사용하므로 두 데이터에는 동일한 Fractional Bits를 적용하였다. Fractional Bits는 전체 Bit Width보다 크게 설정할 수 있으며, FC1의 Bias가 이에 해당한다. Bias의 Fractional Bits는 관측된 데이터의 분포와 Saturation 없이 표현할 수 있는 범위를 고려하여 설정하였다.

### 2-B. AI 모델 데이터 추출 방법 및 결과

#### 2-B-1) AI 모델 가중치

*Figure: Python 상에서 본 AI 모델 가중치 및 Verilog 로 넣어줄 hex 파일 비교 + hex 파일 리스트*

<!-- FIGURE_CHOICES_BEGIN 2-B-1 -->
<details open>
<summary>검토 2-B-1 A · 추천 구성: Weight·Packing·Bias Terminal과 네 Bank/Bias HEX</summary>

<small>검토 패널 2-B-1 A-1 · I003</small>

[![2-B-1 A-1 · I003 · 2-B-1a_weight_terminal.png](<../assets/report/report_images/2-B-1a_weight_terminal.png>)](<../assets/report/report_images/2-B-1a_weight_terminal.png>)

<small>검토 패널 2-B-1 A-2 · I002</small>

[![2-B-1 A-2 · I002 · 2-B-1a_packing_terminal.png](<../assets/report/report_images/2-B-1a_packing_terminal.png>)](<../assets/report/report_images/2-B-1a_packing_terminal.png>)

<small>검토 패널 2-B-1 A-3 · I001</small>

[![2-B-1 A-3 · I001 · 2-B-1a_bias_terminal.png](<../assets/report/report_images/2-B-1a_bias_terminal.png>)](<../assets/report/report_images/2-B-1a_bias_terminal.png>)

<small>검토 패널 2-B-1 A-4 · I006</small>

[![2-B-1 A-4 · I006 · 2-B-1b_fc2_w0_vim_editor.png](<../assets/report/report_images/2-B-1b_fc2_w0_vim_editor.png>)](<../assets/report/report_images/2-B-1b_fc2_w0_vim_editor.png>)

<small>검토 패널 2-B-1 A-5 · I008</small>

[![2-B-1 A-5 · I008 · 2-B-1b_fc2_w1_vim_editor.png](<../assets/report/report_images/2-B-1b_fc2_w1_vim_editor.png>)](<../assets/report/report_images/2-B-1b_fc2_w1_vim_editor.png>)

<small>검토 패널 2-B-1 A-6 · I010</small>

[![2-B-1 A-6 · I010 · 2-B-1b_fc2_w2_vim_editor.png](<../assets/report/report_images/2-B-1b_fc2_w2_vim_editor.png>)](<../assets/report/report_images/2-B-1b_fc2_w2_vim_editor.png>)

<small>검토 패널 2-B-1 A-7 · I012</small>

[![2-B-1 A-7 · I012 · 2-B-1b_fc2_w3_vim_editor.png](<../assets/report/report_images/2-B-1b_fc2_w3_vim_editor.png>)](<../assets/report/report_images/2-B-1b_fc2_w3_vim_editor.png>)

<small>검토 패널 2-B-1 A-8 · I004</small>

[![2-B-1 A-8 · I004 · 2-B-1b_fc2_bias_vim_editor.png](<../assets/report/report_images/2-B-1b_fc2_bias_vim_editor.png>)](<../assets/report/report_images/2-B-1b_fc2_bias_vim_editor.png>)

</details>

<details>
<summary>검토 2-B-1 B · 보완: 각 Bank의 다음 출력 행(row4~7) — 추가 확인용</summary>

<small>검토 패널 2-B-1 B-1 · I005</small>

[![2-B-1 B-1 · I005 · 2-B-1b_fc2_w0_row4_vim_editor.png](<../assets/report/report_images/2-B-1b_fc2_w0_row4_vim_editor.png>)](<../assets/report/report_images/2-B-1b_fc2_w0_row4_vim_editor.png>)

<small>검토 패널 2-B-1 B-2 · I007</small>

[![2-B-1 B-2 · I007 · 2-B-1b_fc2_w1_row5_vim_editor.png](<../assets/report/report_images/2-B-1b_fc2_w1_row5_vim_editor.png>)](<../assets/report/report_images/2-B-1b_fc2_w1_row5_vim_editor.png>)

<small>검토 패널 2-B-1 B-3 · I009</small>

[![2-B-1 B-3 · I009 · 2-B-1b_fc2_w2_row6_vim_editor.png](<../assets/report/report_images/2-B-1b_fc2_w2_row6_vim_editor.png>)](<../assets/report/report_images/2-B-1b_fc2_w2_row6_vim_editor.png>)

<small>검토 패널 2-B-1 B-4 · I011</small>

[![2-B-1 B-4 · I011 · 2-B-1b_fc2_w3_row7_vim_editor.png](<../assets/report/report_images/2-B-1b_fc2_w3_row7_vim_editor.png>)](<../assets/report/report_images/2-B-1b_fc2_w3_row7_vim_editor.png>)

</details>

<!-- FIGURE_CHOICES_END 2-B-1 -->

학습된 PyTorch 모델로부터 각 FC Layer의 Weight와 Bias를 추출하고, 2-A에서 설정한 Fractional Bits에 따라 Signed 8-bit FXP로 양자화하였다. Weight 행렬은 내부 SRAM의 Banking 구조에 맞추어 Output Channel별로 분배한 후 연속된 8-bit 데이터 4개를 하나의 32-bit Word로 Packing하였다. Bias도 동일한 Word 단위로 구성하며, FC3의 Weight와 Bias에는 Zero Padding을 적용하였다. 각 Weight Bank 및 Bias 영역에 해당하는 데이터를 레이어 순서대로 배치하여 외부 DMEM 초기화에 사용하는 `dmem.hex` 파일을 생성하였다.

데이터가 저장되는 DMEM Address는 Bank Base Address + Layer Offset + Data Offset으로 결정하며, 각 Offset은 Byte 단위로 표현한다. HEX 파일의 한 줄은 32-bit Word 하나에 해당하므로 파일의 줄 번호는 (DMEM Address − DMEM Base Address) / 4 + 1로 계산할 수 있다.

#### 2-B-2) Input Activation (Input Neuron)

*Figure: Python 상에서 본 AI 모델 Input 및 Verilog 로 넣어줄 hex 파일 비교 + hex 파일 리스트*

<!-- FIGURE_CHOICES_BEGIN 2-B-2 -->
<details open>
<summary>검토 2-B-2 A · 추천 구성: Input Terminal·시작 HEX·비영 구간 HEX</summary>

<small>검토 패널 2-B-2 A-1 · I013</small>

[![2-B-2 A-1 · I013 · 2-B-2a_input_terminal.png](<../assets/report/report_images/2-B-2a_input_terminal.png>)](<../assets/report/report_images/2-B-2a_input_terminal.png>)

<small>검토 패널 2-B-2 A-2 · I015</small>

[![2-B-2 A-2 · I015 · 2-B-2b_input_vim_editor.png](<../assets/report/report_images/2-B-2b_input_vim_editor.png>)](<../assets/report/report_images/2-B-2b_input_vim_editor.png>)

<small>검토 패널 2-B-2 A-3 · I014</small>

[![2-B-2 A-3 · I014 · 2-B-2b_input_nonzero_vim_editor.png](<../assets/report/report_images/2-B-2b_input_nonzero_vim_editor.png>)](<../assets/report/report_images/2-B-2b_input_nonzero_vim_editor.png>)

</details>

<details>
<summary>검토 2-B-2 B · 보완: 실제 ID0 입력 이미지 — 선택 부가 패널</summary>

<small>검토 패널 2-B-2 B-1 · I129</small>

[![2-B-2 B-1 · I129 · ID0_actual_pixels.png](<../assets/report/report_images/ID0_actual_pixels.png>)](<../assets/report/report_images/ID0_actual_pixels.png>)

</details>

<!-- FIGURE_CHOICES_END 2-B-2 -->

MNIST 입력 이미지의 픽셀값은 (pixel/255 − 0.1307) / 0.3081을 적용하여 정규화하고, 784개의 Input Channel로 변환하였다. 이를 Fractional Bits가 5인 Signed 8-bit FXP로 양자화한 후 연속된 Activation 4개를 하나의 32-bit Word로 Packing하였다. 총 196 Words를 `dmem.hex` 파일의 Input 영역에 저장하며, Input Base Address와 Data Offset을 이용하여 각 데이터의 접근 주소를 결정한다.

FC2와 FC3의 Input Activation은 각각 이전 FC Layer의 Output Activation을 사용한다. 해당 레이어의 Input을 별도로 추출한 HEX 파일은 검증용 데이터이며, 실제 가속기의 연산 과정에서는 외부 메모리에서 다시 적재하지 않는다.

#### 2-B-3) 올바른 연산 검증을 위해 추출한 Output Activation (Output Neuron)

*Figure: Python 상에서 본 AI 모델 레이어별 Output 및 Verilog 에서 출력을 비교할 hex 파일 비교 + hex 파일 리스트*

<!-- FIGURE_CHOICES_BEGIN 2-B-3 -->
<details open>
<summary>검토 2-B-3 A · 추천 구성: Golden Terminal과 FC1·FC2·FC3/ARGMAX HEX</summary>

<small>검토 패널 2-B-3 A-1 · I016</small>

[![2-B-3 A-1 · I016 · 2-B-3a_golden_terminal.png](<../assets/report/report_images/2-B-3a_golden_terminal.png>)](<../assets/report/report_images/2-B-3a_golden_terminal.png>)

<small>검토 패널 2-B-3 A-2 · I018</small>

[![2-B-3 A-2 · I018 · 2-B-3b_golden_fc1_vim_editor.png](<../assets/report/report_images/2-B-3b_golden_fc1_vim_editor.png>)](<../assets/report/report_images/2-B-3b_golden_fc1_vim_editor.png>)

<small>검토 패널 2-B-3 A-3 · I019</small>

[![2-B-3 A-3 · I019 · 2-B-3b_golden_fc2_vim_editor.png](<../assets/report/report_images/2-B-3b_golden_fc2_vim_editor.png>)](<../assets/report/report_images/2-B-3b_golden_fc2_vim_editor.png>)

<small>검토 패널 2-B-3 A-4 · I017</small>

[![2-B-3 A-4 · I017 · 2-B-3b_golden_end_vim_editor.png](<../assets/report/report_images/2-B-3b_golden_end_vim_editor.png>)](<../assets/report/report_images/2-B-3b_golden_end_vim_editor.png>)

</details>

<!-- FIGURE_CHOICES_END 2-B-3 -->

Python에서 양자화된 Weight, Bias 및 Input Activation을 이용하여 각 레이어의 Golden Output을 계산하였다. 이때 실제 가속기와 동일한 Fixed-point 연산 및 Requantization 규칙을 적용하여 검증 기준이 되는 Output Activation을 생성하였다.

연속된 Output Activation 4개를 하나의 32-bit Word로 Packing하고, FC1의 128 Words, FC2의 32 Words, FC3의 Padding을 포함한 3 Words 및 ARGMAX의 1 Word를 순서대로 검증용 `golden.hex` 파일에 저장하였다. Testbench에서는 해당 파일을 별도로 읽어 저장한 Golden 데이터와 실제 가속기의 연산 결과를 비교함으로써 각 레이어의 연산이 올바르게 수행되었는지 검증한다.

### 2-C. AI 모델 연산을 위해 Input Activation, Weight, Output Activation 을 AI 가속기 내부에 저장, 가속기 연산 결과를 읽는 방법

*Figure: AI 연산용 메모리 접근 방법 및 과정*

<!-- FIGURE_CHOICES_BEGIN 2-C -->
<details open>
<summary>검토 2-C A · 추천 구성: 주소 Map·DMA 적재/회수의 두 패널</summary>

<small>검토 패널 2-C A-1 · I061</small>

[![2-C A-1 · I061 · Fig_2-Ca_draft.png](<../assets/report/report_images/Fig_2-Ca_draft.png>)](<../assets/report/report_images/Fig_2-Ca_draft.png>)

<small>검토 패널 2-C A-2 · I062</small>

[![2-C A-2 · I062 · Fig_2-Cb_draft.png](<../assets/report/report_images/Fig_2-Cb_draft.png>)](<../assets/report/report_images/Fig_2-Cb_draft.png>)

</details>

<!-- FIGURE_CHOICES_END 2-C -->

Python에서 생성한 `dmem.hex`를 이용하여 가속기 외부의 DMEM을 초기화한다. 외부 DMEM에는 Weight Bank별 데이터 영역과 Bias, Input 및 Result 영역을 할당하며, 가속기 내부 SRAM의 주소 공간은 Buffer A, Buffer B, Weight Bank 0~3 및 Bias Bank로 구분한다. 각 데이터의 접근 주소는 해당 영역의 Base Address와 레이어별 Offset을 이용하여 계산한다.

가속기 외부에서 DMA에 Source Address, Destination Address, Length 및 전송 방향을 전달하여 내부 SRAM에 대한 접근을 제어한다. 주소와 전송 길이는 Byte 단위로 지정하며 데이터는 4 Byte 단위로 전송한다. DMA LOAD를 통해 외부 DMEM에 저장된 Input, Weight 및 Bias를 내부 SRAM의 지정된 위치로 전송하고, Memory Wrapper는 전달된 주소를 기준으로 접근할 SRAM Bank와 Word 위치를 선택한다.

연산이 완료되면 Output Activation이 저장된 SRAM의 주소와 전송 길이를 지정하여 DMA STORE를 수행한다. 각 레이어의 연산 결과는 외부 DMEM의 Result 영역에 저장되며, Testbench에서는 해당 영역의 데이터와 별도의 Golden Memory에 저장된 기대 출력을 비교한다. 실제 가속기의 연산 결과를 파일로도 추출하여 추가적인 검증에 활용할 수 있도록 하였다.

## 3. AI 가속기를 통한 모델 연산 검증 (GPU 연산과의 비교 결과)

### 3-A. FC1 연산 결과 (Output Activation, Output Neuron) 비교

*FC1 연산에 필요한 Input data 전송 Waveform*

<!-- FIGURE_CHOICES_BEGIN 3-A-1 -->
<details open>
<summary>검토 3-A-1 A · 추천 구성: Input LOAD 시작·종료 확대</summary>

<small>검토 패널 3-A-1 A-1 · I064</small>

[![3-A-1 A-1 · I064 · Fig_3-A-1_fc1_input_start.png](<../assets/report/report_images/Fig_3-A-1_fc1_input_start.png>)](<../assets/report/report_images/Fig_3-A-1_fc1_input_start.png>)

<small>검토 패널 3-A-1 A-2 · I063</small>

[![3-A-1 A-2 · I063 · Fig_3-A-1_fc1_input_end.png](<../assets/report/report_images/Fig_3-A-1_fc1_input_end.png>)](<../assets/report/report_images/Fig_3-A-1_fc1_input_end.png>)

</details>

<details>
<summary>검토 3-A-1 B · 보완: Input LOAD 전체 구간</summary>

<small>검토 패널 3-A-1 B-1 · I173</small>

[![3-A-1 B-1 · I173 · fc1_input_full.png](<../assets/report/evidence/gui/fc1_input_full.png>)](<../assets/report/evidence/gui/fc1_input_full.png>)

</details>

<!-- FIGURE_CHOICES_END 3-A-1 -->

*FC1 연산에 필요한 Weight data 전송 Waveform*

<!-- FIGURE_CHOICES_BEGIN 3-A-2 -->
<details open>
<summary>검토 3-A-2 A · 추천 구성: W0 LOAD 시작·종료 확대</summary>

<small>검토 패널 3-A-2 A-1 · I066</small>

[![3-A-2 A-1 · I066 · Fig_3-A-2_fc1_weight_start.png](<../assets/report/report_images/Fig_3-A-2_fc1_weight_start.png>)](<../assets/report/report_images/Fig_3-A-2_fc1_weight_start.png>)

<small>검토 패널 3-A-2 A-2 · I065</small>

[![3-A-2 A-2 · I065 · Fig_3-A-2_fc1_weight_end.png](<../assets/report/report_images/Fig_3-A-2_fc1_weight_end.png>)](<../assets/report/report_images/Fig_3-A-2_fc1_weight_end.png>)

</details>

<details>
<summary>검토 3-A-2 B · 보완: 네 Weight Bank·Bias 전체 구간</summary>

<small>검토 패널 3-A-2 B-1 · I174</small>

[![3-A-2 B-1 · I174 · fc1_weights_full.png](<../assets/report/evidence/gui/fc1_weights_full.png>)](<../assets/report/evidence/gui/fc1_weights_full.png>)

<small>검토 패널 3-A-2 B-2 · I171</small>

[![3-A-2 B-2 · I171 · fc1_bias_load.png](<../assets/report/evidence/gui/fc1_bias_load.png>)](<../assets/report/evidence/gui/fc1_bias_load.png>)

</details>

<!-- FIGURE_CHOICES_END 3-A-2 -->

*Figure: AI FC1 layer 연산과정을 보여주는 Waveform*

<!-- FIGURE_CHOICES_BEGIN 3-A-3 -->
<details open>
<summary>검토 3-A-3 A · 추천 구성: GEMM 시작·종료 확대</summary>

<small>검토 패널 3-A-3 A-1 · I067</small>

[![3-A-3 A-1 · I067 · Fig_3-A-3_fc1_compute_start.png](<../assets/report/report_images/Fig_3-A-3_fc1_compute_start.png>)](<../assets/report/report_images/Fig_3-A-3_fc1_compute_start.png>)

<small>검토 패널 3-A-3 A-2 · I068</small>

[![3-A-3 A-2 · I068 · Fig_3-A-4_fc1_compute_end.png](<../assets/report/report_images/Fig_3-A-4_fc1_compute_end.png>)](<../assets/report/report_images/Fig_3-A-4_fc1_compute_end.png>)

</details>

<details>
<summary>검토 3-A-3 B · 보완: GEMM 전체 구간</summary>

<small>검토 패널 3-A-3 B-1 · I172</small>

[![3-A-3 B-1 · I172 · fc1_compute_full.png](<../assets/report/evidence/gui/fc1_compute_full.png>)](<../assets/report/evidence/gui/fc1_compute_full.png>)

</details>

<details>
<summary>검토 3-A-3 C · 보완: 첫 Output 그룹 전환</summary>

<small>검토 패널 3-A-3 C-1 · I069</small>

[![3-A-3 C-1 · I069 · Fig_3-A-5_fc1_group_zoom.png](<../assets/report/report_images/Fig_3-A-5_fc1_group_zoom.png>)](<../assets/report/report_images/Fig_3-A-5_fc1_group_zoom.png>)

</details>

<!-- FIGURE_CHOICES_END 3-A-3 -->

*Figure: AI FC1 layer 실제 출력과 연산 결과 비교 (연산 출력 결과를 비교하는 terminal 창 함께 첨부)*

<!-- FIGURE_CHOICES_BEGIN 3-A-4 -->
<details open>
<summary>검토 3-A-4 A · 추천 구성: FC1 기존 비교 결과 Terminal</summary>

<small>검토 패널 3-A-4 A-1 · I020</small>

[![3-A-4 A-1 · I020 · 3-A-6_comparison_terminal.png](<../assets/report/report_images/3-A-6_comparison_terminal.png>)](<../assets/report/report_images/3-A-6_comparison_terminal.png>)

</details>

<!-- FIGURE_CHOICES_END 3-A-4 -->

### 3-B. FC2 연산 결과 (Output Activation, Output Neuron) 비교

*FC2 연산에 필요한 Input data 전송 Waveform*

<!-- FIGURE_CHOICES_BEGIN 3-B-1 -->
<details open>
<summary>검토 3-B-1 A · 추천 구성: B[0] 첫 저장 / 다음 레이어 첫 읽기</summary>

<small>검토 패널 3-B-1 A-1 · I069</small>

[![3-B-1 A-1 · I069 · Fig_3-A-5_fc1_group_zoom.png](<../assets/report/report_images/Fig_3-A-5_fc1_group_zoom.png>)](<../assets/report/report_images/Fig_3-A-5_fc1_group_zoom.png>)

<small>검토 패널 3-B-1 A-2 · I070</small>

[![3-B-1 A-2 · I070 · Fig_3-B-1_fc2_compute_start.png](<../assets/report/report_images/Fig_3-B-1_fc2_compute_start.png>)](<../assets/report/report_images/Fig_3-B-1_fc2_compute_start.png>)

</details>

<details>
<summary>검토 3-B-1 B · 보완: FC1 마지막 저장 — 종료 시점 보완이며 같은 Word 비교용 아님</summary>

<small>검토 패널 3-B-1 B-1 · I071</small>

[![3-B-1 B-1 · I071 · Fig_3-B-1_fc2_input_previous_write.png](<../assets/report/report_images/Fig_3-B-1_fc2_input_previous_write.png>)](<../assets/report/report_images/Fig_3-B-1_fc2_input_previous_write.png>)

</details>

<!-- FIGURE_CHOICES_END 3-B-1 -->

*FC2 연산에 필요한 Weight data 전송 Waveform*

<!-- FIGURE_CHOICES_BEGIN 3-B-2 -->
<details open>
<summary>검토 3-B-2 A · 추천 구성: W0 LOAD 시작·종료 확대</summary>

<small>검토 패널 3-B-2 A-1 · I073</small>

[![3-B-2 A-1 · I073 · Fig_3-B-2_fc2_weight_start.png](<../assets/report/report_images/Fig_3-B-2_fc2_weight_start.png>)](<../assets/report/report_images/Fig_3-B-2_fc2_weight_start.png>)

<small>검토 패널 3-B-2 A-2 · I072</small>

[![3-B-2 A-2 · I072 · Fig_3-B-2_fc2_weight_end.png](<../assets/report/report_images/Fig_3-B-2_fc2_weight_end.png>)](<../assets/report/report_images/Fig_3-B-2_fc2_weight_end.png>)

</details>

<details>
<summary>검토 3-B-2 B · 보완: 네 Weight Bank·Bias 전체 구간</summary>

<small>검토 패널 3-B-2 B-1 · I178</small>

[![3-B-2 B-1 · I178 · fc2_weights_full.png](<../assets/report/evidence/gui/fc2_weights_full.png>)](<../assets/report/evidence/gui/fc2_weights_full.png>)

<small>검토 패널 3-B-2 B-2 · I175</small>

[![3-B-2 B-2 · I175 · fc2_bias_load.png](<../assets/report/evidence/gui/fc2_bias_load.png>)](<../assets/report/evidence/gui/fc2_bias_load.png>)

</details>

<!-- FIGURE_CHOICES_END 3-B-2 -->

*Figure: AI FC2 layer 연산과정을 보여주는 Waveform*

<!-- FIGURE_CHOICES_BEGIN 3-B-3 -->
<details open>
<summary>검토 3-B-3 A · 추천 구성: GEMM 시작·종료 확대</summary>

<small>검토 패널 3-B-3 A-1 · I070</small>

[![3-B-3 A-1 · I070 · Fig_3-B-1_fc2_compute_start.png](<../assets/report/report_images/Fig_3-B-1_fc2_compute_start.png>)](<../assets/report/report_images/Fig_3-B-1_fc2_compute_start.png>)

<small>검토 패널 3-B-3 A-2 · I074</small>

[![3-B-3 A-2 · I074 · Fig_3-B-4_fc2_compute_end.png](<../assets/report/report_images/Fig_3-B-4_fc2_compute_end.png>)](<../assets/report/report_images/Fig_3-B-4_fc2_compute_end.png>)

</details>

<details>
<summary>검토 3-B-3 B · 보완: GEMM 전체 구간</summary>

<small>검토 패널 3-B-3 B-1 · I176</small>

[![3-B-3 B-1 · I176 · fc2_compute_full.png](<../assets/report/evidence/gui/fc2_compute_full.png>)](<../assets/report/evidence/gui/fc2_compute_full.png>)

</details>

<details>
<summary>검토 3-B-3 C · 보완: 첫 Output 그룹 전환</summary>

<small>검토 패널 3-B-3 C-1 · I177</small>

[![3-B-3 C-1 · I177 · fc2_group_zoom.png](<../assets/report/evidence/gui/fc2_group_zoom.png>)](<../assets/report/evidence/gui/fc2_group_zoom.png>)

</details>

<!-- FIGURE_CHOICES_END 3-B-3 -->

*Figure: AI FC2 layer 실제 출력과 연산 결과 비교 (연산 출력 결과를 비교하는 terminal 창 함께 첨부)*

<!-- FIGURE_CHOICES_BEGIN 3-B-4 -->
<details open>
<summary>검토 3-B-4 A · 추천 구성: FC2 기존 비교 결과 Terminal</summary>

<small>검토 패널 3-B-4 A-1 · I021</small>

[![3-B-4 A-1 · I021 · 3-B-5_comparison_terminal.png](<../assets/report/report_images/3-B-5_comparison_terminal.png>)](<../assets/report/report_images/3-B-5_comparison_terminal.png>)

</details>

<!-- FIGURE_CHOICES_END 3-B-4 -->

### 3-C. FC3 연산 결과 (Output Activation, Output Neuron) 비교

*FC3 연산에 필요한 Input data 전송 Waveform*

<!-- FIGURE_CHOICES_BEGIN 3-C-1 -->
<details open>
<summary>검토 3-C-1 A · 추천 구성: A[0] 첫 저장 / 다음 레이어 첫 읽기</summary>

<small>검토 패널 3-C-1 A-1 · I177</small>

[![3-C-1 A-1 · I177 · fc2_group_zoom.png](<../assets/report/evidence/gui/fc2_group_zoom.png>)](<../assets/report/evidence/gui/fc2_group_zoom.png>)

<small>검토 패널 3-C-1 A-2 · I075</small>

[![3-C-1 A-2 · I075 · Fig_3-C-1_fc3_compute_start.png](<../assets/report/report_images/Fig_3-C-1_fc3_compute_start.png>)](<../assets/report/report_images/Fig_3-C-1_fc3_compute_start.png>)

</details>

<details>
<summary>검토 3-C-1 B · 보완: FC2 마지막 저장 — 종료 시점 보완이며 같은 Word 비교용 아님</summary>

<small>검토 패널 3-C-1 B-1 · I076</small>

[![3-C-1 B-1 · I076 · Fig_3-C-1_fc3_input_previous_write.png](<../assets/report/report_images/Fig_3-C-1_fc3_input_previous_write.png>)](<../assets/report/report_images/Fig_3-C-1_fc3_input_previous_write.png>)

</details>

<!-- FIGURE_CHOICES_END 3-C-1 -->

*FC3 연산에 필요한 Weight data 전송 Waveform*

<!-- FIGURE_CHOICES_BEGIN 3-C-2 -->
<details open>
<summary>검토 3-C-2 A · 추천 구성: W0 LOAD 시작·종료 확대</summary>

<small>검토 패널 3-C-2 A-1 · I078</small>

[![3-C-2 A-1 · I078 · Fig_3-C-2_fc3_weight_start.png](<../assets/report/report_images/Fig_3-C-2_fc3_weight_start.png>)](<../assets/report/report_images/Fig_3-C-2_fc3_weight_start.png>)

<small>검토 패널 3-C-2 A-2 · I077</small>

[![3-C-2 A-2 · I077 · Fig_3-C-2_fc3_weight_end.png](<../assets/report/report_images/Fig_3-C-2_fc3_weight_end.png>)](<../assets/report/report_images/Fig_3-C-2_fc3_weight_end.png>)

</details>

<details>
<summary>검토 3-C-2 B · 보완: 네 Weight Bank·Bias 전체 구간</summary>

<small>검토 패널 3-C-2 B-1 · I182</small>

[![3-C-2 B-1 · I182 · fc3_weights_full.png](<../assets/report/evidence/gui/fc3_weights_full.png>)](<../assets/report/evidence/gui/fc3_weights_full.png>)

<small>검토 패널 3-C-2 B-2 · I179</small>

[![3-C-2 B-2 · I179 · fc3_bias_load.png](<../assets/report/evidence/gui/fc3_bias_load.png>)](<../assets/report/evidence/gui/fc3_bias_load.png>)

</details>

<!-- FIGURE_CHOICES_END 3-C-2 -->

*Figure: AI FC3 layer 연산과정을 보여주는 Waveform*

<!-- FIGURE_CHOICES_BEGIN 3-C-3 -->
<details open>
<summary>검토 3-C-3 A · 추천 구성: GEMM 시작·종료 확대</summary>

<small>검토 패널 3-C-3 A-1 · I075</small>

[![3-C-3 A-1 · I075 · Fig_3-C-1_fc3_compute_start.png](<../assets/report/report_images/Fig_3-C-1_fc3_compute_start.png>)](<../assets/report/report_images/Fig_3-C-1_fc3_compute_start.png>)

<small>검토 패널 3-C-3 A-2 · I079</small>

[![3-C-3 A-2 · I079 · Fig_3-C-4_fc3_compute_end.png](<../assets/report/report_images/Fig_3-C-4_fc3_compute_end.png>)](<../assets/report/report_images/Fig_3-C-4_fc3_compute_end.png>)

</details>

<details>
<summary>검토 3-C-3 B · 보완: GEMM 전체 구간</summary>

<small>검토 패널 3-C-3 B-1 · I180</small>

[![3-C-3 B-1 · I180 · fc3_compute_full.png](<../assets/report/evidence/gui/fc3_compute_full.png>)](<../assets/report/evidence/gui/fc3_compute_full.png>)

</details>

<details>
<summary>검토 3-C-3 C · 보완: 그룹 경계 확대 재캡처본</summary>

<small>검토 패널 3-C-3 C-1 · I050</small>

[![3-C-3 C-1 · I050 · fc3_group_zoom.png](<../assets/report/report_images/fc3_group_zoom.png>)](<../assets/report/report_images/fc3_group_zoom.png>)

</details>

<!-- FIGURE_CHOICES_END 3-C-3 -->

*Figure: AI FC3 layer 실제 출력과 연산 결과 비교 (연산 출력 결과를 비교하는 terminal 창 함께 첨부)*

<!-- FIGURE_CHOICES_BEGIN 3-C-4 -->
<details open>
<summary>검토 3-C-4 A · 추천 구성: 전체10개·Padding·ARGMAX 기존 결과</summary>

<small>검토 패널 3-C-4 A-1 · I080</small>

[![3-C-4 A-1 · I080 · Fig_3-C-5_fc3_full_terminal.png](<../assets/report/report_images/Fig_3-C-5_fc3_full_terminal.png>)](<../assets/report/report_images/Fig_3-C-5_fc3_full_terminal.png>)

</details>

<details>
<summary>검토 3-C-4 B · 대안: 이전 간략 비교 화면 — 전체10개 미표시</summary>

<small>검토 패널 3-C-4 B-1 · I022</small>

[![3-C-4 B-1 · I022 · 3-C-5_comparison_terminal.png](<../assets/report/report_images/3-C-5_comparison_terminal.png>)](<../assets/report/report_images/3-C-5_comparison_terminal.png>)

</details>

<!-- FIGURE_CHOICES_END 3-C-4 -->

### 3-D. FP32 기반 MNIST 수행 및 가속기의 MNIST 수행 Test Accuracy 비교

*Figure: GPU vs AI 가속기 Test Accuracy 비교 (Test Accuracy 를 증명할 수 있는 terminal 창 함께 첨부)*

<!-- FIGURE_CHOICES_BEGIN 3-D -->
<!-- FIGURE_CHOICES_END 3-D -->

## 4. AI 가속기 하드웨어 설계 주요 결과

### 4-A. Schematic

#### 4-A-1) 전체 AI 가속기 (프로세서) Schematic

*Figure: Schematic of Full Processor (Captured Image)*

<!-- FIGURE_CHOICES_BEGIN 4-A-1 -->
<details open>
<summary>검토 4-A-1 A · 추천 구성: 실제 routed Vivado 전체 화면</summary>

<small>검토 패널 4-A-1 A-1 · I081</small>

[![4-A-1 A-1 · I081 · Fig_4-A-1_4A_core.png](<../assets/report/report_images/Fig_4-A-1_4A_core.png>)](<../assets/report/report_images/Fig_4-A-1_4A_core.png>)

</details>

<details>
<summary>검토 4-A-1 B · 대안: 같은 회로의 PDF export PNG</summary>

<small>검토 패널 4-A-1 B-1 · I082</small>

[![4-A-1 B-1 · I082 · Fig_4-A-1_context.png](<../assets/report/report_images/Fig_4-A-1_context.png>)](<../assets/report/report_images/Fig_4-A-1_context.png>)

</details>

<!-- FIGURE_CHOICES_END 4-A-1 -->

#### 4-A-2) 권준형 학생 담당 블록: Memory Wrapper Schematic

*Figure: Schematic of Each Student’s IP Block (Student 1, Captured Image)*

<!-- FIGURE_CHOICES_BEGIN 4-A-2 -->
<details open>
<summary>검토 4-A-2 A · 추천 구성: 전체 Bank·BMEM A 확대</summary>

<small>검토 패널 4-A-2 A-1 · I084</small>

[![4-A-2 A-1 · I084 · Fig_4-A-2_4A_memory_banks.png](<../assets/report/report_images/Fig_4-A-2_4A_memory_banks.png>)](<../assets/report/report_images/Fig_4-A-2_4A_memory_banks.png>)

<small>검토 패널 4-A-2 A-2 · I083</small>

[![4-A-2 A-2 · I083 · Fig_4-A-2_4A_bmem_a.png](<../assets/report/report_images/Fig_4-A-2_4A_bmem_a.png>)](<../assets/report/report_images/Fig_4-A-2_4A_bmem_a.png>)

</details>

<details>
<summary>검토 4-A-2 B · 대안: 전체 내부 PDF export</summary>

<small>검토 패널 4-A-2 B-1 · I086</small>

[![4-A-2 B-1 · I086 · Fig_4-A-2_full_inside.png](<../assets/report/report_images/Fig_4-A-2_full_inside.png>)](<../assets/report/report_images/Fig_4-A-2_full_inside.png>)

</details>

<!-- FIGURE_CHOICES_END 4-A-2 -->

#### 4-A-3) 서동민 학생 담당 블록: Accumulator & Postprocess, ARGMAX Schematic

*Figure: Schematic of Each Student’s IP Block (Student 2, Captured Image)*

<!-- FIGURE_CHOICES_BEGIN 4-A-3 -->
<details open>
<summary>검토 4-A-3 A · 추천 구성: 병렬·단일 Lane·후처리·ARGMAX 실제 GUI</summary>

<small>검토 패널 4-A-3 A-1 · I088</small>

[![4-A-3 A-1 · I088 · Fig_4-A-3a_4A_accumulator_parallel.png](<../assets/report/report_images/Fig_4-A-3a_4A_accumulator_parallel.png>)](<../assets/report/report_images/Fig_4-A-3a_4A_accumulator_parallel.png>)

<small>검토 패널 4-A-3 A-2 · I087</small>

[![4-A-3 A-2 · I087 · Fig_4-A-3a_4A_accumulator_lane.png](<../assets/report/report_images/Fig_4-A-3a_4A_accumulator_lane.png>)](<../assets/report/report_images/Fig_4-A-3a_4A_accumulator_lane.png>)

<small>검토 패널 4-A-3 A-3 · I089</small>

[![4-A-3 A-3 · I089 · Fig_4-A-3a_4A_accumulator_postprocess.png](<../assets/report/report_images/Fig_4-A-3a_4A_accumulator_postprocess.png>)](<../assets/report/report_images/Fig_4-A-3a_4A_accumulator_postprocess.png>)

<small>검토 패널 4-A-3 A-4 · I092</small>

[![4-A-3 A-4 · I092 · Fig_4-A-3b_4A_argmax.png](<../assets/report/report_images/Fig_4-A-3b_4A_argmax.png>)](<../assets/report/report_images/Fig_4-A-3b_4A_argmax.png>)

</details>

<details>
<summary>검토 4-A-3 B · 대안: Accumulator와 ARGMAX 전체 내부 export</summary>

<small>검토 패널 4-A-3 B-1 · I091</small>

[![4-A-3 B-1 · I091 · Fig_4-A-3a_full_inside.png](<../assets/report/report_images/Fig_4-A-3a_full_inside.png>)](<../assets/report/report_images/Fig_4-A-3a_full_inside.png>)

<small>검토 패널 4-A-3 B-2 · I094</small>

[![4-A-3 B-2 · I094 · Fig_4-A-3b_full_inside.png](<../assets/report/report_images/Fig_4-A-3b_full_inside.png>)](<../assets/report/report_images/Fig_4-A-3b_full_inside.png>)

</details>

<details>
<summary>검토 4-A-3 C · 보완: 단일 Lane PDF export 확대</summary>

<small>검토 패널 4-A-3 C-1 · I167</small>

[![4-A-3 C-1 · I167 · accumulator_lane.png](<../assets/report/evidence/04_implementation/schematics/details/accumulator_lane.png>)](<../assets/report/evidence/04_implementation/schematics/details/accumulator_lane.png>)

</details>

<!-- FIGURE_CHOICES_END 4-A-3 -->

#### 4-A-4) 최우은 학생 담당 블록: MAC Array, DMA Schematic

*Figure: Schematic of Each Student’s IP Block (Student 3, Captured Image)*

<!-- FIGURE_CHOICES_BEGIN 4-A-4 -->
<details open>
<summary>검토 4-A-4 A · 추천 구성: MAC 전체·Product 확대·DMA 전체/valid 확대</summary>

<small>검토 패널 4-A-4 A-1 · I096</small>

[![4-A-4 A-1 · I096 · Fig_4-A-4a_4A_mac_parallel.png](<../assets/report/report_images/Fig_4-A-4a_4A_mac_parallel.png>)](<../assets/report/report_images/Fig_4-A-4a_4A_mac_parallel.png>)

<small>검토 패널 4-A-4 A-2 · I097</small>

[![4-A-4 A-2 · I097 · Fig_4-A-4a_4A_mac_product.png](<../assets/report/report_images/Fig_4-A-4a_4A_mac_product.png>)](<../assets/report/report_images/Fig_4-A-4a_4A_mac_product.png>)

<small>검토 패널 4-A-4 A-3 · I102</small>

[![4-A-4 A-3 · I102 · Fig_4-A-4b_full_inside.png](<../assets/report/report_images/Fig_4-A-4b_full_inside.png>)](<../assets/report/report_images/Fig_4-A-4b_full_inside.png>)

<small>검토 패널 4-A-4 A-4 · I100</small>

[![4-A-4 A-4 · I100 · Fig_4-A-4b_4A_dma_valid.png](<../assets/report/report_images/Fig_4-A-4b_4A_dma_valid.png>)](<../assets/report/report_images/Fig_4-A-4b_4A_dma_valid.png>)

</details>

<details>
<summary>검토 4-A-4 B · 보완: MAC 전체 내부·Lane 확대 교체용</summary>

<small>검토 패널 4-A-4 B-1 · I099</small>

[![4-A-4 B-1 · I099 · Fig_4-A-4a_full_inside.png](<../assets/report/report_images/Fig_4-A-4a_full_inside.png>)](<../assets/report/report_images/Fig_4-A-4a_full_inside.png>)

<small>검토 패널 4-A-4 B-2 · I095</small>

[![4-A-4 B-2 · I095 · Fig_4-A-4a_4A_mac_lane.png](<../assets/report/report_images/Fig_4-A-4a_4A_mac_lane.png>)](<../assets/report/report_images/Fig_4-A-4a_4A_mac_lane.png>)

</details>

<!-- FIGURE_CHOICES_END 4-A-4 -->

#### 4-A-5) 홍동의 학생 담당 블록: Control Unit (GEMM Controller 및 Top) Schematic

*Figure: Schematic of Each Student’s IP Block (Student 4, Captured Image)*

<!-- FIGURE_CHOICES_BEGIN 4-A-5 -->
<details open>
<summary>검토 4-A-5 A · 추천 구성: Top·GEMM 전체 내부·State 확대</summary>

<small>검토 패널 4-A-5 A-1 · I081</small>

[![4-A-5 A-1 · I081 · Fig_4-A-1_4A_core.png](<../assets/report/report_images/Fig_4-A-1_4A_core.png>)](<../assets/report/report_images/Fig_4-A-1_4A_core.png>)

<small>검토 패널 4-A-5 A-2 · I105</small>

[![4-A-5 A-2 · I105 · Fig_4-A-5_full_inside.png](<../assets/report/report_images/Fig_4-A-5_full_inside.png>)](<../assets/report/report_images/Fig_4-A-5_full_inside.png>)

<small>검토 패널 4-A-5 A-3 · I103</small>

[![4-A-5 A-3 · I103 · Fig_4-A-5_4A_gemm_state.png](<../assets/report/report_images/Fig_4-A-5_4A_gemm_state.png>)](<../assets/report/report_images/Fig_4-A-5_4A_gemm_state.png>)

</details>

<!-- FIGURE_CHOICES_END 4-A-5 -->

### 4-B. 주요 성능 수치

#### 4-B-1) Device Utilization Diagram

*Figure: Device Utilization Diagram 화면 캡처*

<!-- FIGURE_CHOICES_BEGIN 4-B-1 -->
<!-- FIGURE_CHOICES_END 4-B-1 -->

#### 4-B-2) Resource Usage Report

*Figure: Resource Usage Report 화면 캡처 (Design Runs tab 화면 캡처 결과)*

<!-- FIGURE_CHOICES_BEGIN 4-B-2 -->
<details open>
<summary>검토 4-B-2 A · 추천 구성: 참고 후보: 실제 utilization report의 Logic·Memory Terminal</summary>

<small>검토 패널 4-B-2 A-1 · I023</small>

[![4-B-2 A-1 · I023 · 4-B-2_utilization_logic_terminal.png](<../assets/report/report_images/4-B-2_utilization_logic_terminal.png>)](<../assets/report/report_images/4-B-2_utilization_logic_terminal.png>)

<small>검토 패널 4-B-2 A-2 · I024</small>

[![4-B-2 A-2 · I024 · 4-B-2_utilization_memory_terminal.png](<../assets/report/report_images/4-B-2_utilization_memory_terminal.png>)](<../assets/report/report_images/4-B-2_utilization_memory_terminal.png>)

</details>

<details>
<summary>검토 4-B-2 B · 대안: 참고 후보: 원본 utilization report 편집기</summary>

<small>검토 패널 4-B-2 B-1 · I025</small>

[![4-B-2 B-1 · I025 · 4-B-2_utilization_vim_editor.png](<../assets/report/report_images/4-B-2_utilization_vim_editor.png>)](<../assets/report/report_images/4-B-2_utilization_vim_editor.png>)

</details>

<details>
<summary>검토 4-B-2 C · 참고: 참고 후보: Inferred/BMEM 비교 재작성 표 — GUI 아님</summary>

<small>검토 패널 4-B-2 C-1 · I106</small>

[![4-B-2 C-1 · I106 · Fig_4-B-2_existing_table.png](<../assets/report/report_images/Fig_4-B-2_existing_table.png>)](<../assets/report/report_images/Fig_4-B-2_existing_table.png>)

</details>

<!-- FIGURE_CHOICES_END 4-B-2 -->

#### 4-B-3) Timing Analysis Results (Timing Constraint Margin Check)

*Figure: xdc 파일 캡처 화면 (Clock frequency 세팅 환경을 명시해야함)*

<!-- FIGURE_CHOICES_BEGIN 4-B-3a -->
<details open>
<summary>검토 4-B-3a A · 추천 구성: 실제 XDC 파일 편집기</summary>

<small>검토 패널 4-B-3a A-1 · I027</small>

[![4-B-3a A-1 · I027 · 4-B-3a_xdc_vim_editor.png](<../assets/report/report_images/4-B-3a_xdc_vim_editor.png>)](<../assets/report/report_images/4-B-3a_xdc_vim_editor.png>)

</details>

<details>
<summary>검토 4-B-3a B · 대안: 같은 XDC 내용의 Terminal 재표시</summary>

<small>검토 패널 4-B-3a B-1 · I026</small>

[![4-B-3a B-1 · I026 · 4-B-3a_xdc_terminal.png](<../assets/report/report_images/4-B-3a_xdc_terminal.png>)](<../assets/report/report_images/4-B-3a_xdc_terminal.png>)

</details>

<!-- FIGURE_CHOICES_END 4-B-3a -->

*Figure: Design Timing Summary 화면 캡처 결과 (Negative slack을 해결하지 못한 경우, 어느 block에서 어떤 회로의 문제인지를 따로 설명할 것)*

<!-- FIGURE_CHOICES_BEGIN 4-B-3b -->
<details open>
<summary>검토 4-B-3b A · 추천 구성: 참고 후보: 실제 report Timing·Clock Summary Terminal</summary>

<small>검토 패널 4-B-3b A-1 · I028</small>

[![4-B-3b A-1 · I028 · 4-B-3b_timing_terminal.png](<../assets/report/report_images/4-B-3b_timing_terminal.png>)](<../assets/report/report_images/4-B-3b_timing_terminal.png>)

</details>

<details>
<summary>검토 4-B-3b B · 대안: 참고 후보: 원본 Timing report 편집기</summary>

<small>검토 패널 4-B-3b B-1 · I029</small>

[![4-B-3b B-1 · I029 · 4-B-3b_timing_vim_editor.png](<../assets/report/report_images/4-B-3b_timing_vim_editor.png>)](<../assets/report/report_images/4-B-3b_timing_vim_editor.png>)

</details>

<details>
<summary>검토 4-B-3b C · 참고: 참고 후보: 요약 재작성 표 — GUI 아님</summary>

<small>검토 패널 4-B-3b C-1 · I107</small>

[![4-B-3b C-1 · I107 · Fig_4-B-3b_existing_table.png](<../assets/report/report_images/Fig_4-B-3b_existing_table.png>)](<../assets/report/report_images/Fig_4-B-3b_existing_table.png>)

</details>

<!-- FIGURE_CHOICES_END 4-B-3b -->

#### 4-B-4) Power

*Figure: Power Summary 화면 캡처*

<!-- FIGURE_CHOICES_BEGIN 4-B-4 -->
<details open>
<summary>검토 4-B-4 A · 추천 구성: 참고 후보: 실제 report Summary·Breakdown Terminal</summary>

<small>검토 패널 4-B-4 A-1 · I030</small>

[![4-B-4 A-1 · I030 · 4-B-4a_power_summary_terminal.png](<../assets/report/report_images/4-B-4a_power_summary_terminal.png>)](<../assets/report/report_images/4-B-4a_power_summary_terminal.png>)

<small>검토 패널 4-B-4 A-2 · I032</small>

[![4-B-4 A-2 · I032 · 4-B-4b_power_breakdown_terminal.png](<../assets/report/report_images/4-B-4b_power_breakdown_terminal.png>)](<../assets/report/report_images/4-B-4b_power_breakdown_terminal.png>)

</details>

<details>
<summary>검토 4-B-4 B · 대안: 참고 후보: 원본 Power report 편집기</summary>

<small>검토 패널 4-B-4 B-1 · I031</small>

[![4-B-4 B-1 · I031 · 4-B-4a_power_summary_vim_editor.png](<../assets/report/report_images/4-B-4a_power_summary_vim_editor.png>)](<../assets/report/report_images/4-B-4a_power_summary_vim_editor.png>)

<small>검토 패널 4-B-4 B-2 · I033</small>

[![4-B-4 B-2 · I033 · 4-B-4b_power_breakdown_vim_editor.png](<../assets/report/report_images/4-B-4b_power_breakdown_vim_editor.png>)](<../assets/report/report_images/4-B-4b_power_breakdown_vim_editor.png>)

</details>

<details>
<summary>검토 4-B-4 C · 참고: 참고 후보: Summary·Breakdown 재작성 표 — GUI 아님</summary>

<small>검토 패널 4-B-4 C-1 · I108</small>

[![4-B-4 C-1 · I108 · Fig_4-B-4a_existing_table.png](<../assets/report/report_images/Fig_4-B-4a_existing_table.png>)](<../assets/report/report_images/Fig_4-B-4a_existing_table.png>)

<small>검토 패널 4-B-4 C-2 · I109</small>

[![4-B-4 C-2 · I109 · Fig_4-B-4b_existing_table.png](<../assets/report/report_images/Fig_4-B-4b_existing_table.png>)](<../assets/report/report_images/Fig_4-B-4b_existing_table.png>)

</details>

<!-- FIGURE_CHOICES_END 4-B-4 -->

## 5. 자체 평가 및 결론

### 5-A. 설계한 프로세서의 강점

본 가속기는 8-bit FXP 데이터, 32-bit SRAM Word, 4개의 Weight Bank, 4개의 Output Lane 및 4×4 MAC Array의 저장 및 연산 단위가 서로 일치하도록 설계하였다. 4개의 Weight Bank에 동일한 주소를 전달하고, Input 주소는 4개 Output Channel의 연산을 단위로 반복하며, Weight 주소는 연속적으로 증가시킨다. Bias와 Output의 주소 역시 4개 Output Channel마다 한 Word씩 이동하므로 규칙적인 주소 생성이 가능하다. 이처럼 데이터 표현 방식과 메모리 구성, 병렬 연산 구조를 함께 고려하여 데이터 공급 및 제어 로직을 단순화하였다. 또한 Input과 Output의 Packing 형식을 통일하고 A/B Ping-pong 구조를 적용하였으며, 목표 모델의 전체 Weight와 Bias를 내부 SRAM에 적재할 수 있도록 하여 중간 Activation의 복사 및 외부 메모리 전송을 제거하였다.

데이터 재사용 측면에서 MAC Array의 Input은 Spatial Reuse가 4이고 Temporal Reuse가 1이다. 동일한 Input 4개를 4개의 Output Lane에서 공유하므로 필요한 Input 공급량은 16 / 4 × 8 = 32 bits/cycle이다. Weight의 Spatial Reuse와 Temporal Reuse는 각각 1이며, 필요한 Weight 공급량은 16 × 8 = 128 bits/cycle이다.

Output에는 Output Stationary Dataflow를 적용하였다. 한 Output에 대응하는 4개의 곱셈 결과를 합산하고, Input Channel 수를 K라고 할 때 Partial Sum을 Accumulator Register에 유지하면서 K/4회의 연속 누산을 수행한다. 따라서 Output의 Spatial Reuse는 4이며 Temporal Reuse는 K/4이다. Partial Sum을 별도의 SRAM에 저장하지 않고 Register에서 재사용하므로 누산 과정에서 반복적인 SRAM 읽기 및 쓰기가 필요하지 않다. 누산이 끝나면 8-bit Output 4개만 하나의 Word로 저장하므로 이상적인 연산 구간에서 Output의 평균 쓰기량은 32 / (K/4) bits/cycle이다. FC1, FC2 및 FC3에서 각각 약 0.163, 0.250 및 1.000 bits/cycle이며, FC3의 경우 Padding을 포함한 저장량이다. 이러한 방식은 Input Channel 수가 큰 목표 모델의 FC Layer 연산에 적합하다.

연산 효율은 이상적인 연산 cycles와 실제 측정된 연산 cycles를 비교하여 분석하였다. 이상적인 연산 cycles는 각 FC Layer의 전체 유효 MAC 연산 수를 MAC Array의 최대 연산량인 16 MACs/cycle로 나누어 계산하였다. 실제 연산 cycles의 측정 범위는 GEMM Start 수락 직후부터 마지막 Output의 SRAM 저장 완료까지이다. 유효 MAC 활용률은 이상적인 연산 cycles를 실제 연산 cycles로 나눈 값의 백분율로 산출하였다.

FC1의 유효 MAC 연산 수는 784 × 512 = 401,408이며, 이상적인 연산 시간은 25,088 cycles이고 실제 측정값은 25,222 cycles이므로 유효 MAC 활용률은 99.47%이다. FC2의 유효 MAC 연산 수는 512 × 128 = 65,536으로, 이상적인 4,096 cycles와 실제 측정값인 4,134 cycles를 비교하면 유효 MAC 활용률은 99.08%이다. FC3의 유효 MAC 연산 수는 128 × 10 = 1,280이며, 이상적인 80 cycles에 대해 실제 105 cycles가 소요되어 유효 MAC 활용률은 76.19%이다. FC1과 FC2에서는 99% 이상의 유효 MAC 활용률을 확보하여 주어진 16개 PE의 이론적인 연산 성능 상한에 근접하였다. Weight와 Bias가 사전에 적재된 상태에서 FC1~FC3에 필요한 Compute Cycles의 합은 29,461 cycles이며, ARGMAX의 13 cycles를 포함하면 총 29,474 cycles이다.

이상적인 연산 시간과 실제 연산 시간의 차이는 연산 준비, Output Channel 그룹 전환 및 마지막 결과 처리 과정에서 발생한다. 최초 연산 준비에 1 cycle이 소요되며, 마지막 피연산자 읽기부터 최종 결과 저장까지 6 cycles가 소요된다. 또한 4개 Output Channel의 연산이 완료되고 다음 4개 Output Channel의 연산으로 전환될 때 Bias 초기화 및 누산 시점을 맞추기 위한 1 cycle의 읽기 공백이 발생한다. 첫 번째 Bias 초기화는 초기 데이터 처리 과정과 중첩하여 수행한다. FC1은 총 128개의 출력 연산 그룹으로 구성되므로 전환 공백이 127 cycles 발생하여 제어 및 처리 지연은 1 + 127 + 6 = 134 cycles이다. FC2는 32개 그룹으로 구성되어 1 + 31 + 6 = 38 cycles, FC3는 3개 그룹으로 구성되어 1 + 2 + 6 = 9 cycles의 지연이 발생한다.

FC3에서는 제어 및 처리 지연 외에도 Padding에 의해 유효 MAC 활용률이 감소한다. 처음 8개 Output Channel을 계산할 때는 16개 MAC을 모두 유효하게 사용하므로 128 × 8 / 16 = 64 cycles가 필요하다. 반면 마지막 2개 Output Channel을 계산할 때는 Padding으로 인해 8개 MAC만 유효한 연산에 사용되므로 128 × 2 / 8 = 32 cycles가 필요하다. 따라서 현재 구조에서 FC3의 연산 발행에 필요한 시간은 64 + 32 = 96 cycles이며, 연산 발행 중 유효 MAC 비율은 80 / 96 = 83.33%이다. 실제 전체 연산 시간 중 발행 구간의 비율은 96 / 105 = 91.43%이므로 두 요인을 함께 고려한 최종 유효 MAC 활용률은 76.19%이다.

Roofline 분석은 내부 Input 및 Weight 공급 경로를 기준으로 수행하였다. 최대 연산 성능은 16 MACs/cycle이고 최대 피연산자 공급량은 20 Bytes/cycle이므로 Ridge Point는 16 / 20 = 0.8 MACs/Byte이다. FC1~FC3의 전체 유효 MAC 연산 수와 연산 발행 횟수에 따른 피연산자 읽기량을 기준으로 산출한 Arithmetic Intensity는 약 0.7996 MACs/Byte이며, 실제 GEMM 연산 cycles를 기준으로 계산한 유효 처리량은 약 15.89 MACs/cycle이다. 이때 Bias 및 최종 Output 저장은 피연산자 공급량의 계산에서 제외하였다. 이 결과는 목표 모델에서 연산 구조와 내부 데이터 공급 구조가 균형을 이루며, 실제 연산 성능이 주어진 하드웨어의 이론적 성능 상한에 근접함을 보여준다.

또한 연산 크기, 데이터 시작 주소, Quantization 및 후처리 설정을 변경할 수 있도록 구성하여 연산 모듈이 특정 모델의 구조에 종속되지 않도록 하였다. 하드웨어 변경 없이 소프트웨어에서 데이터 Packing, Encoding, 제어 설정 및 실행 순서를 변경함으로써 다양한 크기의 FC Layer에 적용할 수 있으며, 레이어별 데이터 적재 및 분할 연산을 통해 더 큰 모델에도 적용할 가능성이 있다. GEMV의 반복 수행과 입력 데이터의 재구성을 통해 Matrix Multiplication 및 Convolution 연산에도 기존 하드웨어를 활용할 수 있는 가능성이 있다. 이러한 활용 범위는 현재 하드웨어의 지원 범위와 메모리 용량, 정밀도 제약을 고려한 것이며, 목표 모델 이외의 연산에 대한 실제 검증 결과를 의미하지는 않는다.

### 5-B. 설계한 프로세서의 단점 (설계에서 아쉬운 점)

Output Stationary Dataflow를 적용한 결과 Partial Sum의 재사용에는 유리하지만, Input과 Weight에는 연산 경로 내 Temporal Reuse가 없다. 동일한 Input Vector를 4개 Output Channel의 연산마다 SRAM에서 반복하여 읽어야 하며, 단일 입력 벡터의 연산에서는 각 Weight가 한 번씩 사용된다. 또한 내부 SRAM에 Weight를 유지한 상태에서 여러 이미지를 순차적으로 처리할 수는 있지만, 여러 Batch를 병렬로 연산하면서 동일한 Weight를 공유할 수 있는 구조는 구현되어 있지 않다.

4개의 Output Lane으로 연산 구조가 고정되어 있으므로 Output Channel 수가 4의 배수가 아닌 경우 일부 MAC이 유효한 연산에 사용되지 않는다. FC3에서는 실제 Output Channel이 10개이므로 Padding에 의해 마지막 그룹의 유효 MAC 수가 감소한다. 그룹 전환에 필요한 읽기 공백과 함께 유효 MAC 활용률이 감소하는 원인이 된다.

내부 SRAM의 용량과 A/B Buffer의 크기는 목표 모델에 맞추어 결정하였으므로 더 큰 모델의 전체 Weight를 적재하거나 더 큰 연산을 수행하는 데에는 제약이 있다. 따라서 전체 모델의 데이터가 내부 SRAM에 들어가지 않는 경우에는 레이어별 데이터 적재 또는 분할 적재가 필요하다. DMA의 연속 전송량은 매 cycle 1 Word이며, GEMM 연산과 동시에 동작할 수 없다. 이에 따라 더 큰 모델에서 Weight의 재적재가 빈번하게 발생하면 외부 데이터 전송이 전체 처리 성능의 병목이 될 수 있다.

현재 FPGA 구현에서는 DSP를 사용하지 않고 LUT 기반으로 곱셈기를 구현하였다. 따라서 PE 수를 늘리거나 Batch 병렬 연산을 위한 구조를 추가하는 경우 Logic Resource 사용량의 증가가 확장에 제약이 될 수 있다.

### 5-C. 개선 가능성

기존 Output Stationary Dataflow를 유지하면서 MAC Array, Accumulator & Postprocess 및 Activation Buffer를 병렬로 확장하고 Weight Bank를 공유하는 구조로 개선할 수 있다. 동일한 Weight를 여러 입력 벡터의 연산에 동시에 공급함으로써 Batch 간 Weight Spatial Reuse를 확대하고 처리량을 높일 수 있을 것으로 예상된다.

Input의 반복적인 SRAM 접근을 줄이기 위해 별도의 데이터 보관용 Buffer 또는 Register를 추가하는 방법도 고려할 수 있다. 동일한 Input을 여러 Output Channel의 연산에 재사용하도록 하고, Batch 간 Weight 공급 경로를 공유하거나 데이터를 보관함으로써 데이터 재사용을 확대할 수 있다. 이러한 구조를 적용할 때에는 기존 연산 순서에서 필요한 데이터 보관 용량과 추가적인 제어를 함께 고려해야 한다.

기존 연산 모듈을 유지하면서 Convolution 연산을 지원하기 위해 Input Feature Map에서 Convolution Window를 추출하고 재배치하는 Adapter를 추가할 수 있다. 이를 통해 기존 MAC Array, Accumulator 및 Weight Banking을 활용하는 연산 구조로 확장할 가능성이 있다.

Accumulator에는 32-bit Partial Sum을 보존하거나 다시 입력받을 수 있는 기능을 추가할 수 있다. Input Channel을 분할하여 연산할 때 이전 분할의 누산값을 유지한 채 다음 분할의 연산을 이어서 수행하고, 마지막 분할에서만 Requantization을 적용한다면 중간 결과를 8-bit로 변환할 때 발생하는 추가적인 정밀도 손실을 방지하면서 더 큰 행렬 연산을 수행할 수 있을 것으로 예상된다.

추가 Buffer와 Bank별 메모리 접근 제어를 통해 DMA의 데이터 전송과 GEMM의 연산을 중첩하는 구조도 고려할 수 있다. 이를 통해 현재 연산이 수행되는 동안 다음 연산에 필요한 데이터를 미리 적재할 수 있다. 다만 Single-port SRAM의 읽기 및 쓰기 충돌을 방지하기 위한 접근 제어가 필요하다. 또한 기존 곱셈기의 DSP Mapping을 검토하여 LUT 자원 부담을 완화하고, 확보된 자원을 활용한 연산 모듈의 확장 가능성을 검토할 수 있다.

## 6. 팀원 별 역할 설명

| 팀원 이름 | 역할 설명 |
|---|---|
| 권준형 | Memory Wrapper 설계, 발표 준비 |
| 서동민 | Accumulator & Postprocess 및 ARGMAX 설계, 보고서 제작 |
| 최우은 | MAC Array 및 DMA 설계, 발표자료(PPT) 제작 |
| 홍동의 | GEMM Controller 및 Top 모듈 설계, 전체 모듈 통합, Tester 및 Testbench를 포함한 검증 환경 구축 |
