**AI Semiconductor and System Design**

**Final Project Report**

**팀 번호: X 조**

|       | 학번 | 이름 |
|:-----:|:----:|:----:|
| 팀원1 |      |      |
| 팀원2 |      |      |
| 팀원3 |      |      |
| 팀원4 |      |      |

<table>
<colgroup>
<col style="width: 100%" />
</colgroup>
<thead>
<tr>
<th><p>문단 첫번째 단어만 띄어쓰는 양식을 활용하겠습니다.</p>
<p>글씨체는 영어: Arial / 한글: 맑은 고딕을 사용하며, 제목에는 12pts,
본문내용에는 10 pts 글씨크기를 사용하겠습니다.</p>
<p>하드웨어 모듈과 testbench 를 포함한 베릴로그 프로그램 (코드)에 대한
설명은 본문에 포함하지 않습니다. 해당 파일들은 모두 압축하여 zip 파일로
따로 제출해주시기 바랍니다.</p>
<p>베릴로그 프로그램에는 주석을 통해 반드시 주요 설명을 적어주어야
합니다. 주석이 없을시 감정 요소가 될 수 있습니다.</p></th>
</tr>
</thead>
<tbody>
</tbody>
</table>

**  **

**1. 설계한 AI 가속기 구조**

**1-A. AI 가속기 전체 구조 (Block Diagram)**

| Figure: Block Diagram of AI Accelerator |
|----|
| 설계한 AI 가속기의 전체 구조를 보여주는 Block Diagram 을 그리고 주요 block에 대해 설명합니다. 단, 전체 block diagram에서 어느 부분이 어느 학생이 설계한 부분인지가 명확하게 보여야 한다. 학생별로 세세한 block diagram 을 그릴 예정이므로 2-B 보다는 단순하게 그려도 좋다. |

**1-B. 주요 블록별 (학생별) 구조 (Block Diagram)**

**1-B-1) XXX 학생 담당 블록: XXX**

| Figure: Block Diagram of Essential Blocks (Student 1) |
|----|
| 설계한 AI 가속기에서 학생별로 설계한 블록에 대해 각각 구체적인 Block diagram 및 의 전체 구조를 보여주는 Block Diagram 을 그리고 주요 block에 대해 설명합니다. |

**1-B-2) XXX 학생 담당 블록: XXX**

| Figure: Block Diagram of Essential Blocks (Student 2) |
|----|
| 설계한 AI 가속기에서 학생별로 설계한 블록에 대해 각각 구체적인 Block diagram 및 의 전체 구조를 보여주는 Block Diagram 을 그리고 주요 block에 대해 설명합니다. |

**1-B-3) XXX 학생 담당 블록: XXX**

| Figure: Block Diagram of Essential Blocks (Student 3) |
|----|
| 설계한 AI 가속기에서 학생별로 설계한 블록에 대해 각각 구체적인 Block diagram 및 의 전체 구조를 보여주는 Block Diagram 을 그리고 주요 block에 대해 설명합니다. |

**1-B-4) XXX 학생 담당 블록: XXX**

| Figure: Block Diagram of Essential Blocks (Student 4) |
|----|
| 설계한 AI 가속기에서 학생별로 설계한 블록에 대해 각각 구체적인 Block diagram 및 의 전체 구조를 보여주는 Block Diagram 을 그리고 주요 block에 대해 설명합니다. |

**  **

**2. Target AI 모델 설명 및 검증용 데이터 추출 방법 및 결과**

**2-A. Target AI 모델 개요**

| Figure: AI Model Overview |
|----|
| 가속하려 하는 AI 모델에 대한 간단히 설명합니다. 특히 추후 설명을 위해 자주 사용하려는 약자가 있다면 반드시 이 부분에서 설명합니다. |

**2-B. AI 모델 데이터 추출 방법 및 결과**

**2-B-1) AI 모델 가중치**

| Figure: Python 상에서 본 AI 모델 가중치 및 Verilog 로 넣어줄 hex 파일 비교 + hex 파일 리스트 |
|----|
| 레이어별 가중치를 python 상에서 출력하고 이를 Verilog 파일에서 사용할 hex 파일로 변환하는 과정을 설명합니다. |

**2-B-2) Input Activation (Input Neuron)**

| Figure: Python 상에서 본 AI 모델 Input 및 Verilog 로 넣어줄 hex 파일 비교 + hex 파일 리스트 |
|----|
| 레이어별로 Input Activation (Input Neuron) 을 python 상에서 출력하고 이를 Verilog 파일에서 사용할 hex 파일로 변환하는 과정을 설명합니다. |

**2-B-3) 올바른 연산 검증을 위해 추출한 Output Activation (Output
Neuron)**

| Figure: Python 상에서 본 AI 모델 레이어별 Output 및 Verilog 에서 출력을 비교할 hex 파일 비교 + hex 파일 리스트 |
|----|
| 레이어별로 Output Activation (Output Neuron) 을 python 상에서 출력하고 이를 통해 설계한 AI 가속기가 올바른 출력을 만드는지 검사하는 과정을 설명합니다. |

**2-C. AI 모델 연산을 위해 Input Activation, Weight, Output Activation
을 AI 가속기 내부에 저장, 가속기 연산 결과를 읽는 방법**

| Figure: AI 연산용 메모리 접근 방법 및 과정 |
|----|
| Hex 파일로 추출한 입력 및 가중치 데이터를 AI 가속기 칩 내부에 저장하고, 연산을 마무리 한 뒤, 해당 연산이 올바르게 수행되었는지 확인하기 위해 AI 가속기에서 연산 결과를 읽는 과정에 대해 설명한다. |

**  **

**3. AI 가속기를 통한 모델 연산 검증 (GPU 연산과의 비교 결과)**

**3-A. FC1 연산 결과 (Output Activation, Output Neuron) 비교**

<table>
<colgroup>
<col style="width: 100%" />
</colgroup>
<thead>
<tr>
<th style="text-align: center;">FC1 연산에 필요한 Input data 전송
Waveform</th>
</tr>
</thead>
<tbody>
<tr>
<td style="text-align: center;">FC1 연산에 필요한 Weight data 전송
Waveform</td>
</tr>
<tr>
<td style="text-align: center;">Figure: AI FC1 layer 연산과정을 보여주는
Waveform</td>
</tr>
<tr>
<td style="text-align: center;"><p>Figure: AI FC1 layer 실제 출력과 연산
결과 비교</p>
<p>(연산 출력 결과를 비교하는 terminal 창 함께 첨부)</p></td>
</tr>
</tbody>
</table>

**3-B. FC2 연산 결과 (Output Activation, Output Neuron) 비교**

<table>
<colgroup>
<col style="width: 100%" />
</colgroup>
<thead>
<tr>
<th style="text-align: center;">FC2 연산에 필요한 Input data 전송
Waveform</th>
</tr>
</thead>
<tbody>
<tr>
<td style="text-align: center;">FC2 연산에 필요한 Weight data 전송
Waveform</td>
</tr>
<tr>
<td style="text-align: center;">Figure: AI FC2 layer 연산과정을 보여주는
Waveform</td>
</tr>
<tr>
<td style="text-align: center;"><p>Figure: AI FC2 layer 실제 출력과 연산
결과 비교</p>
<p>(연산 출력 결과를 비교하는 terminal 창 함께 첨부)</p></td>
</tr>
</tbody>
</table>

**3-C. FC3 연산 결과 (Output Activation, Output Neuron) 비교**

<table>
<colgroup>
<col style="width: 100%" />
</colgroup>
<thead>
<tr>
<th style="text-align: center;">FC3 연산에 필요한 Input data 전송
Waveform</th>
</tr>
</thead>
<tbody>
<tr>
<td style="text-align: center;">FC3 연산에 필요한 Weight data 전송
Waveform</td>
</tr>
<tr>
<td style="text-align: center;">Figure: AI FC3 layer 연산과정을 보여주는
Waveform</td>
</tr>
<tr>
<td style="text-align: center;"><p>Figure: AI FC3 layer 실제 출력과 연산
결과 비교</p>
<p>(연산 출력 결과를 비교하는 terminal 창 함께 첨부)</p></td>
</tr>
</tbody>
</table>

**3-D. FP32 기반 MNIST 수행 및 가속기의 MNIST 수행 Test Accuracy 비교**

<table>
<colgroup>
<col style="width: 100%" />
</colgroup>
<thead>
<tr>
<th style="text-align: center;"><p>Figure: GPU vs AI 가속기 Test
Accuracy 비교</p>
<p>(Test Accuracy 를 증명할 수 있는 terminal 창 함께 첨부)</p></th>
</tr>
</thead>
<tbody>
</tbody>
</table>

**  **

**4. AI 가속기 하드웨어 설계 주요 결과**

**4-A. Schematic**

**4-A-1) 전체 AI 가속기 (프로세서) Schematic**

| Figure: Schematic of Full Processor (Captured Image) |
|------------------------------------------------------|

**4-A-2) XXX 학생 담당 블록: XXX Schematic**

| Figure: Schematic of Each Student’s IP Block (Student 1, Captured Image) |
|--------------------------------------------------------------------------|

**4-A-3) XXX 학생 담당 블록: XXX Schematic**

| Figure: Schematic of Each Student’s IP Block (Student 2, Captured Image) |
|--------------------------------------------------------------------------|

**4-A-4) XXX 학생 담당 블록: XXX Schematic**

| Figure: Schematic of Each Student’s IP Block (Student 3, Captured Image) |
|--------------------------------------------------------------------------|

**4-A-5) XXX 학생 담당 블록: XXX Schematic**

| Figure: Schematic of Each Student’s IP Block (Student 4, Captured Image) |
|--------------------------------------------------------------------------|

**4-B. 주요 성능 수치**

**4-B-1) Device Utilization Diagram**

| Figure: Device Utilization Diagram 화면 캡처 |
|----------------------------------------------|

**4-B-2) Resource Usage Report**

| Figure: Resource Usage Report 화면 캡처 (Design Runs tab 화면 캡처 결과) |
|--------------------------------------------------------------------------|

**4-B-3) Timing Analysis Results (Timing Constraint Margin Check)**

<table>
<colgroup>
<col style="width: 100%" />
</colgroup>
<thead>
<tr>
<th style="text-align: center;">Figure: xdc 파일 캡처 화면 (Clock
frequency 세팅 환경을 명시해야함)</th>
</tr>
</thead>
<tbody>
<tr>
<td style="text-align: center;"><p>Figure: Design Timing Summary 화면
캡처 결과</p>
<p>(Negative slack을 해결하지 못한 경우, 어느 block에서 어떤 회로의
문제인지를 따로 설명할 것)</p></td>
</tr>
<tr>
<td style="text-align: center;">Negative slack 이 있을 경우에만 어느
block에서 어떤 회로의 문제인지를 따로 설명합니다.</td>
</tr>
</tbody>
</table>

**4-B-4) Power**

| Figure: Power Summary 화면 캡처 |
|---------------------------------|

**  **

**5. 자체 평가 및 결론**

**5-A. 설계한 프로세서의 강점**

| 설계한 프로세서가 갖는 장점, 강점을 설명합니다. |
|-------------------------------------------------|

**5-B. 설계한 프로세서의 단점 (설계에서 아쉬운 점)**

| 설계한 프로세서의 단점, 약점을 설명합니다. |
|--------------------------------------------|

**5-C. 개선 가능성**

| 설계한 프로세서의 단점, 약점을 토대로 어떤 점을 추후 개선할 수 있을지 설명합니다. |
|----|

**  **

**6. 팀원 별 역할 설명**

| 팀원 이름 | 역할 설명 |
|:---------:|:---------:|
|           |           |
|           |           |
|           |           |
|           |           |
