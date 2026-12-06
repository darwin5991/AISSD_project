# AISSD Final Project Report — 항목별 확정 구성안

2026-12-06 사용자 합의. 이 문서는 작성할 내용과 Figure 요구를 정의한다. 실제 보고서가 아니며, 수치와 파일 출처는 `REPORT_REVIEW.md` 및 저장소에서 확인한다. 최신 결정이 이전 초안보다 우선한다. 1차 작성은 개괄식, 실제 캡처/디자인은 후속 단계.

# 1. 설계한 AI 가속기 구조

## 1-A. AI 가속기 전체 구조 (Block Diagram)

- MNIST MLP의 FC Layer를 위한 GEMV 가속기. 단일 입력 벡터, K/N 및 주소/후처리 설정 가능한 구조.
- Datapath와 Control Logic 분리: 연산 모듈은 전달된 데이터와 설정/제어에 따라 동작하며 레이어/모델을 직접 관리하지 않음.
- 4×4 PE, Input 4개/Weight 16개로 Output Channel 4개 동시 계산. 동일 Input 공유(Spatial Reuse), Output Stationary 누산.
- 8-bit FXP Input/Weight/Bias/Output, 32-bit Word에 4개 저장. 4개의 Weight Bank와 4개 Output Lane이 대응. 각 Word는 한 Output Channel의 연속된 4개 Input에 대한 Weight. 4개 Bank가 같은 주소에서 각각 1 Word 공급. 결과 4개를 Input과 동일한 형식으로 저장하여 다음 레이어에서 재배치 없이 사용.
- A/B Ping-pong Buffer, 목표 모델 전체 Weight/Bias 및 필요한 Activation을 내부 SRAM에 적재 가능. 정상 추론 중간 Activation 외부 전송 불필요(검증용 STORE와 구분).
- FC3의 Output Channel 10개 → 12개에 맞춰 Weight/Bias에 2개 채널 Zero Padding. 마지막 그룹을 위한 별도 예외 회로 없이 동일 연산 제어. ARGMAX는 실제 10개만 비교. 상세 수치/비효율은 5번.

| 항목 | 설계 사양 |
|---|---|
| 병렬 연산 | 4×4 PE, 최대 16 MACs/cycle |
| 데이터 | Signed 8-bit FXP, Partial Sum/Accumulator 32-bit |
| SRAM | 7 Banks, 459.4 KiB (logical capacity) |
| MAC 피연산자 공급 | Input 32 + Weight 128 = 160 bits/cycle |
| DMA | 최대 32 bits/cycle (연속 전송 구간) |

Figure: 전체 Accelerator Top 내부의 실제 연결(외부 Tester/Instruction Controller는 포함하지 않음), Memory Wrapper, MAC Array, Accumulator & Postprocess, GEMM Controller, DMA, ARGMAX. 주요 데이터 흐름과 제어 흐름, 학생별 담당 영역 명확히 표시. 실제 RTL에 맞춰 연결하고 경계 밖 External DMEM/외부 제어 인터페이스는 필요 최소한. 전체도는 상세도보다 단순하게.

## 1-B. 주요 블록별 (학생별) 구조 (Block Diagram)

### 1-B-1. 권준형 — Memory Wrapper

- 목적: Weight/Bias/Activation 저장·공급, DMA 외부 전송, A/B Buffer로 중간 데이터 재사용. Partial Sum은 Accumulator Register에 유지하여 SRAM 저장하지 않음.
- 7개 독립 Single-port SRAM Bank. 32-bit Word, 4개 Signed 8-bit FXP 값. Weight Bank 4개가 같은 주소에서 병렬 읽기. Output Channel 번호의 4 나머지에 따라 Bank 분배, 각 Word에 연속된 Input 4개에 대응하는 Weight. Bias Word 1개는 4개 Output Channel의 Bias.
- A/B Ping-pong으로 Input read와 Output write를 다른 SRAM에서 수행; Single-port 충돌 방지, 형식 동일하므로 복사/재배치 불필요. FC1 A→B, FC2 B→A, FC3 A→B.
- 용량은 목표 모델 전체 Weight/Bias 및 Activation 요구 기준. FC3 Padding 포함.

| Bank | Word 수 | Word 폭 | 용량 |
|---|---:|---:|---:|
| A | 196 | 32-bit | 784 B |
| B | 128 | 32-bit | 512 B |
| W0~W3 | 각 29,280 | 32-bit | 총 457.5 KiB |
| Bias | 163 | 32-bit | 652 B |
| 합계 | | | 470,428 B = 459.4 KiB |

- 최종 BMG IP 기반 SRAM, synchronous read 1 cycle. MUX로 DMA/GEMM/ARGMAX의 접근 경로 선택, 상호 배타적 접근. Owner 설정은 외부에서 전달; 내부 중재 FSM처럼 설명하지 않음.
- Figure: SRAM Bank 구성, Weight Banking/Packing 및 Activation Buffer 구조, 접근 MUX. 기존 공동 DOCX의 좋은 내용 유지. 포트/세부 신호 나열 지양.

### 1-B-2. 서동민 — Accumulator & Postprocess, ARGMAX

#### Accumulator & Postprocess
- 4개 Lane, 각각 32-bit Accumulator Register, 32-bit Result Register, Postprocess. 입력 4×32-bit Partial Sum, 출력 4×8-bit.
- Bias 8→32-bit sign extension + signed shift로 Fractional Bits 정렬. Bias로 Accumulator 초기화, valid Partial Sum 반복 누산, 그 외에는 유지. Output Stationary.
- 별도의 Result Register로 누산 완료값 보존; 이전 그룹의 후처리/저장과 다음 그룹의 Bias 초기화/누산을 겹쳐 수행. 참고 타이밍: 이전 그룹의 마지막 누산 T, T+1 result capture와 다음 bias 초기화, T+2 이전 결과 SRAM write와 다음 그룹 partial sum 소비. 실제 waveform으로 확인 후 필요 시 설명.
- 선택적 ReLU(FC1/2 적용, FC3 미적용) → Arithmetic Right Shift → signed 8-bit Saturation. 조합 논리. 결과 4개를 32-bit Word로 저장. 주소/Write Enable은 GEMM Controller가 제어, 모듈은 레이어 정보 불필요.
- 곱셈/합산/누산 Bit Width의 이론적 최소 및 32-bit datapath 선택 근거는 아래와 같이 구분. 실제 설계 의도를 확인하지 못하면 '32-bit 통일, Worst-case 범위 여유'는 공학적 해석으로 표시. (근거: signed 8-bit 전체 범위, 목표 K 및 설정된 bias alignment.)

| 대상 | Worst-case 최소 signed Bit Width | 구현 |
|---|---:|---|
| 8×8 곱셈 | 16 | 16-bit 값 → sign extension 32-bit |
| 4개 곱셈 합산 | 18 | 32-bit |
| FC1 누산 | 25 | 32-bit |
| FC2 누산 | 25 | 32-bit |
| FC3 누산 | 23 | 32-bit |

- Figure: 4개 Lane 전체 및 Single Lane 내부(Accumulator/Result Register, Bias alignment, ReLU/shift/saturation). 복잡한 FSM/신호는 생략.

#### ARGMAX
- 작은 연산량을 고려해 Comparator 하나 반복 사용. SRAM Word 읽기→Register 보관→매 cycle 1개 signed byte 비교→더 큰 값일 때 max/index 갱신→다음 Word→지정 개수 비교 후 index 출력.
- FC3: 3 Word read + 10 compare = 13 cycles, Padding 2개 비교 제외. 실제 카운트/경계 확인.
- Figure: Word Register, Comparator, Max/Index Register 중심, 4바이트 개별 회로/FSM 상세 생략.

### 1-B-3. 최우은 — MAC Array, DMA

#### MAC Array
- 4 signed 8-bit Input, 16 signed 8-bit Weight. 4×4 PE, 16 multipliers. Lane마다 4개 곱셈 및 Adder Tree, 4×32-bit Partial Sum.
- Input 공유(Spatial Reuse)로 SRAM 접근량 절감. 4 Weight Bank와 함께 연계 설계, 160 bits/cycle 피연산자 공급. 최대 16 MACs/cycle.
- Input/Weight Register → Product Register(16-bit 곱셈값 sign extension 32-bit) → Adder Tree/Partial Sum Register. 매 cycle 새 입력과 결과 처리 가능. Valid 지연으로 결과와 입력 대응. 레이어 정보 불필요. Pipeline/Stage라는 이름 자체를 강조하지 않음.
- 16-bit product 및 18-bit 합산 최소 폭의 근거, 32-bit 일관 datapath/여유는 1-B-2와 중복하지 않게 설명. 4×4 선정의 구체적인 역사적 이유는 확인 필요; 모델과 메모리 구성에 맞춘 장점은 분석 가능.
- Figure: 4×4 병렬 연결 및 단일 Lane 내부. Register만 색 적용. 레퍼런스처럼 비트 폭 표시, input_reg[0]/[1] 등 개별 인덱스 나열 제외.

#### DMA
- 외부 DMEM↔내부 SRAM, LOAD/STORE. Direction, Source/Destination Address, Length(Bytes), 시작/완료.
- read → data와 목적지 주소 capture → write. 두 주소 4 Byte씩 증가. 읽기/쓰기 중첩으로 steady state 1 Word/cycle. 마지막 Write 완료 후 Done.
- N Words 전송 = N+2 cycles (시작 수락 제외, 마지막 Write 포함). 최대 32 bits/cycle. 데이터 종류와 레이어 무관.
- Figure: 실제 DMA Block Diagram. 주소/데이터 경로와 제어만 필요한 만큼.

### 1-B-4. 홍동의 — Control Unit (GEMM Controller 및 Top)

- GEMM Controller 중심. 외부 Instruction Controller 내부/ISA 설명 제외. Top 연결은 1-A와 중복하지 않음.
- 연산 시작 시 K/N, Input/Weight/Bias/Output 시작 주소, A/B 선택, Bias/Output Shift와 ReLU 설정. 연속 4개 Output을 한 그룹으로 처리, 매 cycle Input 4개/Weight 16개 공급. Counter로 K/N 반복 제어.

| 데이터 | 주소 생성 원리 |
|---|---|
| Input | 순차 증가, 새 Output Group에서 시작 위치로 복귀 |
| Weight | 순차 증가, 모든 Bank 같은 주소 |
| Bias | 그룹마다 1 Word |
| Output | 그룹마다 1 Word |

- 고정된 데이터 처리 지연에 맞춰 제어 생성: SRAM read+1 MAC input, 그룹 마지막 read+5 Result Register, +6 SRAM write. 매 cycle 읽기, 그룹 경계에 1 cycle read gap. 이전 결과의 저장/후처리와 다음 Bias 초기화 및 누산 중첩. 마지막 SRAM write 완료 후 Done.
- Figure: 연산 설정, Counter 반복, 주소 생성, 제어 신호 및 지연. FSM, 상세 RTL 코드 설명 금지. 상세 first/last read, bias timing, cycle 계산은 참고자료로 유지하여 5번에 활용.

# 2. Target AI 모델 설명 및 검증용 데이터 추출 방법 및 결과

## 2-A. Target AI 모델 개요

- 간단한 모델 설명: MNIST MLP (Multi-Layer Perceptron), 28×28 입력 784, FC1 784→512 + ReLU, FC2 512→128 + ReLU, FC3 128→10, ARGMAX. 이후 사용되는 약어 정의(FC Layer, PE, MAC, FXP 등 필요 최소한). Model overview Figure.
- Signed 8-bit FXP Per-tensor Quantization. 곱셈 결과 및 Bias sign extension, Fractional Bits 정렬 후 32-bit 누산, Output FXP 형식에 맞게 Requantization. 세부 shift 값/bit width 선정 설명은 1-B와 중복하지 않는다.

| Fractional Bits | FC1 | FC2 | FC3 |
|---|---:|---:|---:|
| Input Activation | 5 | 2 | 2 |
| Weight | 7 | 7 | 7 |
| Bias | 9 | 8 | 7 |
| Output Activation | 2 | 2 | 2 |

- 이전 Output과 다음 Input의 Fractional Bits 동일. FXP Fractional Bits는 전체 Bit Width보다 클 수 있음(FC1 bias F9). 장황한 예시/그림 불필요.
- F 설정 선정 근거는 실제 notebook/실험 확인 후 한두 문장. 데이터 분포, 정밀도/범위, quantization error/accuracy 고려. 최종 값 선정의 실제 증거가 없으면 확인 필요로 표시. Accuracy는 3-D.
- 참고(본문 표에 반복 불필요): 누산 F12/9/9, Bias Shift +3/+1/+2, Output Right Shift 10/7/7, ReLU O/O/X. Offline round nearest ties-to-even/clip; RTL arithmetic shift/saturate와 구분.

## 2-B. AI 모델 데이터 추출 방법 및 결과

### 2-B-1. AI 모델 가중치

본문: 학습 PyTorch 모델 Weight/Bias 추출 → 설정된 F로 signed 8-bit FXP 양자화 → 4 Weight Bank 분배 → 연속 4값 32-bit Word packing → FC3 Weight/Bias Zero Padding → `dmem.hex`. 1-B의 메모리 설계/용량 표 반복하지 않음.

**Figure 1: Python Terminal.** 실제 모델의 FC2 Weight[0:8,0:8] 예시(다른 레이어는 필요한 경우). Shape (128,512), F7, 범위; 원본 FP32 8×8, quantized FXP decoded 실수값 + 8-bit HEX(동일 8×8), Bank별 packed 32-bit word를 실제 저장 순서/offset/index로 표시. 각 Bank는 두 row(예: W0 row0/4, W1 row1/5). 완전한 row의 Word 수 128이므로 두 row 사이 생략 부호 사용. 첫 byte [7:0]. Bias도 실제 벡터 일부로 같은 형식. 실제 값 외 임의 수치를 쓰지 않는다.

```text
[FC2 Weight]
Shape         : (128, 512)
Format        : Signed 8-bit FXP (F7)
Display Range : Weight[0:8, 0:8]
Original FP32 Weight
[actual 8x8]
Quantized FXP Weight (Real Value + HEX)
[0.0938(0C) 0.1172(0F) 0.0156(02) 0.2344(1E) ...]
[actual remainder]
Packed Weight (32-bit HEX)
Weight Bank 0
Word Offset    HEX Data    Weight Index
0              1E020F0C    W[0, 0:4]
1              ...         W[0, 4:8]
...
128            ...         W[4, 0:4]
129            ...         W[4, 4:8]
Weight Bank 1
0              01010F02    W[1, 0:4]
...
```

Word Offset은 Bank 내 해당 레이어 시작 기준(Word 단위). 실제 8×8의 값과 packed words를 검증 후 출력. 필요 시 색으로 Bank 대응 표시.

본문 주소 계산(별도 Terminal 캡처 없음): DMEM Address = Bank Base Address + Layer Offset + Data Offset (Bytes); HEX Line = (DMEM Address − DMEM Base Address)/4 +1. FC2 W1 첫 Word: 0x1001C980 + 0x18800 + 0 = 0x10035180, line 54369. 전체 Memory Map은 2-C.

**Figure 2: 실제 `dmem.hex` editor 캡처.** 해당 Weight/Bias 위치와 줄 번호/HEX 값. Figure 1의 Word와 대응. 예: FC2 W0 line25089, W1 line54369. 별도 synthetic dump, 주소/인덱스 중복 표기 불필요.

### 2-B-2. Input Activation (Input Neuron)

본문: MNIST pixel 정규화 `(pixel/255 − 0.1307)/0.3081`, 784개 Input Channel, signed 8-bit FXP F5, 4개씩 32-bit Word packing(196 Words), 실제 `dmem.hex`에 저장. FC2/3 입력은 이전 RTL Output F2이며 외부에서 별도로 적재하지 않음. Python Golden에서 추출한 해당 입력 HEX는 참고/검증용일 뿐 DUT에 주입하지 않음. 2-B-3과 중복 그림 불필요. Buffer A 적재는 2-C.

**Figure 1: Python Terminal.** 실제 이미지의 pixel 원본, normalized FP32, decoded FXP + 8-bit HEX, packed word offset/값/input index. 필요 시 원본 MNIST 이미지 작게 포함.

```text
[FC1 Input Activation]
Image Shape   : (28, 28)
Input Shape   : (784,)
Format        : Signed 8-bit FXP (F5)
Display Range : Input[0:8]
Original Pixel
[actual 8 pixels]
Normalized FP32
[-0.4242 -0.4242 -0.4242 -0.4242 ...]
Quantized FXP (Real Value + HEX)
[-0.4375(F2) -0.4375(F2) -0.4375(F2) -0.4375(F2) ...]
Packed Input (32-bit HEX)
Word Offset    HEX Data    Input Index
0              F2F2F2F2    Input[0:4]
1              ...         Input[4:8]
```

본문: DMEM Address = Input Base Address + Data Offset. 첫 Word 0x1007288C, HEX line117284. 나머지는 2-B-1과 동일.

**Figure 2:** 실제 `dmem.hex` 파일 line117284 등 캡처. 값은 실제 run에서 확인.

### 2-B-3. 올바른 연산 검증을 위해 추출한 Output Activation (Output Neuron)

본문: 양자화된 Input/Weight/Bias를 이용한 독립 Python FXP Golden Model 계산, RTL과 동일한 정수 연산/Requantization 규칙, 4개씩 packing, FC1→FC2→FC3→ARGMAX 기대값 `golden.hex` 저장. 가속기의 입력이 아니라 Testbench 비교용. FP32와의 차이는 3-D, 실제 비교 방법은 2-C, 실제 결과는 3-A~C.

**Figure 1: Python Terminal.** FC1/FC2 일부 Output, FC3 전체 10개 및 ARGMAX. 실제 FC3 기대값(기존 검증 ID0) 예시:

```text
[FC3 Golden Output]
Output Shape : (10,)
Format       : Signed 8-bit FXP (F2)
Golden Output (Real Value + 8-bit HEX)
[-15.50(C2) -5.00(EC) -1.50(FA) -0.25(FF)]
[ -1.25(FB) -8.25(DF) -15.00(C4) 13.25(35)]
[ -4.25(EF)  0.50(02)]
Packed Output (32-bit HEX)
Word Offset    HEX Data    Output Index
0              FFFAECC2    Output[0:4]
1              35C4DFFB    Output[4:8]
2              000002EF    Output[8:10] + Padding
ARGMAX : 7
```

| 데이터 | Words | HEX Line (1-based) |
|---|---:|---|
| FC1 | 128 | 1~128 |
| FC2 | 32 | 129~160 |
| FC3 | 3 | 161~163 |
| ARGMAX | 1 | 164 |

**Figure 2:** 실제 `golden.hex` editor 캡처. 마지막 4 Word는 `fffaecc2`, `35c4dffb`, `000002ef`, `00000007`. 실제 Python Golden 파일과 대조. DMEM 주소 계산 불필요. 별도 RTL 비교 코드 캡처는 생략, 2-C의 설명/구조로 대체.

## 2-C. AI 모델 연산을 위해 Input Activation, Weight, Output Activation을 AI 가속기 내부에 저장, 가속기 연산 결과를 읽는 방법

양식 핵심은 Top 외부에서 내부 SRAM에 입력/가중치를 넣고 연산 이후 결과를 읽는 방법. **DMA 중심**, 전체 검증 환경/ISA/metadata 구현 상세/적재 시나리오 비교/FC 연산 과정 반복은 제외.

- `dmem.hex`를 외부 DMEM에 초기 적재. 가속기 외부에서 DMA Src/Dst/Length/LOAD 또는 STORE 설정 전달. DMA LOAD로 Input/Weight/Bias를 지정 내부 SRAM에 기록.
- Memory Map: 외부 DMEM 및 내부 SRAM 주소 공간 배분, Base Address + Offset, 전송 크기(Length). 2-B의 주소 계산과 연결. 주소는 byte 기준; 내부 SRAM Word 주소 변환/Bank 선택은 필요하면 간략히.
- 연산 후 Output이 있는 Buffer 주소를 지정하여 DMA STORE로 DMEM의 결과 영역에 기록. 검증용 레이어별 STORE는 정상 추론의 필수 중간 전송이 아님. TB는 전체 종료 후 별도 Golden Memory를 읽고 DMEM의 결과와 비교, 일치/불일치 출력. 결과 파일도 저장하며 Python 검증 가능. 실제 기존 실행은 TB와 Python 양쪽 비교(3-D의 향후 구현과 구분).

**Figure 1: Memory Map** (실제 단일 이미지 검증 기준; 내부 주소는 SRAM 접근용 주소, 용량 비례 그림 아님; 측정 timer 영역 생략 표기.)

| External DMEM | Base Address | Internal SRAM | Base Address |
|---|---|---|---|
| W0 | 0x10000000 | A | 0x80000000 |
| W1 | 0x1001C980 | B | 0x80020000 |
| W2 | 0x10039300 | W0 | 0x80040000 |
| W3 | 0x10055C80 | W1 | 0x80060000 |
| Bias | 0x10072600 | W2 | 0x80080000 |
| Input | 0x1007288C | W3 | 0x800A0000 |
| Result | 0x10072B9C | Bias | 0x800C0000 |

외부 Weight 영역마다 FC1/2/3 순서, Bias도 동일. Layer Offset (Bytes): W 0x0/0x18800/0x1C800; Bias 0x0/0x200/0x280. SRAM 주소/offset은 선택한 적재 방식에 맞아야 하므로 외부 Offset이 항상 내부 Offset이라고 주장하지 않음. 결과 레코드 FC1 offset0, FC2 offset512, FC3 offset640(12 bytes incl padding), ARGMAX offset652(4 bytes), stride656. 결과 상세는 필요한 정도만 설명.

**Figure 2: AI 연산용 메모리 접근 방법 및 과정.** `dmem.hex`→External DMEM ↔ (Top 내부 DMA) ↔ Memory Wrapper(모든 A/B/W0~3/Bias). LOAD/STORE 양방향. 외부 Control→DMA 설정. DMA가 Buffer A에만 LOAD하거나 Buffer B에만 STORE하는 구조가 아님. 실제 `owner==DMA` 시 주소 decode로 모든 Bank read/write 지원(범위 내). 필요하면 TB comparison을 소형 별도 표시/본문으로 설명, 추가 거대한 Figure 불필요.

# 3. AI 가속기를 통한 모델 연산 검증 (GPU 연산과의 비교 결과)

## 3-A. FC1 / 3-B. FC2 / 3-C. FC3 연산 결과 비교

공통: 원래 양식의 Input Data 전송 Waveform, Weight Data 전송 Waveform, Compute Waveform, 실제 출력 vs Golden Terminal. 과제 참고 이미지는 Computing Start와 End 확대 파형을 모두 요구. 다음 구성으로 세 레이어를 동일하게 기술.

| Figure | FC1 | FC2 | FC3 |
|---|---|---|---|
| Input 전송 | DMA DMEM→A LOAD | B SRAM→MAC read | A SRAM→MAC read |
| Weight 전송 | Bank 하나의 LOAD 대표 | 동일 | 동일 |
| Computing Start | 필수 | 필수 | 필수 |
| Computing End | 필수 | 필수 | 필수 |
| Output Group 전환 | 추가(FC1만) | 생략 | 생략 |
| Terminal | 전체 512 비교 | 전체 128 비교 | 전체 10 + padding2 및 ARGMAX |

- Data Transmission은 실제 Read Address/Data, Write Address/Data/Enable, Clock, start/done(관련되는 경우). FC1 Input 및 Weight DMA는 동일 Word의 외부 read→내부 write 추적. FC2/3은 이전 Output을 실제 read하여 MAC에 공급, 새 DMA LOAD라고 쓰지 않음. 네 Weight Bank 전송 파형 반복 불필요. Bias는 관련 설명에 포함, 추가 필수 Figure 아님.
- Start: GEMM start→SRAM read→MAC Input/PSUM valid→누산. End: 마지막 MAC→최종 누산→Result Register/postprocess→SRAM write→done. FC1 Group 전환: 이전 결과 저장 및 다음 bias 초기화/누산 중첩, read gap. 실제 확대 파형을 사용하고 표식으로 중요 cycle 확인. 전체 실행 길이 파형은 필수 아님. 기존 확보한 BMEM layer-wise 검증 파형 우선, 실제 신호 및 캡처 범위 검증. 단일 이미지 ID0 label7.
- 각 레이어 본문은 입출력 크기, 전송/연산/저장 및 소요 cycles만 간략히. 자세한 이상적/실제 cycle 차이와 MAC 활용률은 5번으로 이동(3번에서 반복하지 않음).

| 항목 | FC1 | FC2 | FC3 |
|---|---:|---:|---:|
| K / N | 784 / 512 | 512 / 128 | 128 / 10 |
| Input DMA LOAD | 198 | 없음 | 없음 |
| W Word/Bank | 25,088 | 4,096 | 96 |
| W LOAD cycles/Bank | 25,090 | 4,098 | 98 |
| W LOAD cycles/4 Banks | 100,360 | 16,392 | 392 |
| Bias LOAD cycles | 130 | 34 | 5 |
| GEMM cycles | 25,222 | 4,134 | 105 |
| Output STORE cycles | 130 | 34 | 5 |
| logical output matches | 512/512 | 128/128 | 10/10 |

위 전송은 실제 layer-wise 검증 실행 기준. FC3 padding 2개도 bit-exact, ARGMAX=7, 13 cycles. 전체 추론 시간/accuracy로 혼동하지 않음.

**Terminal 형식 (후속 단계에서 TB 출력 개선 가능; 기존 출력 확인부터).** 실제 비교는 TB의 별도 164 Word Golden Array 및 DMEM의 저장 결과를 비교. 실제 값은 첫 8개 등 일부만 출력, 전체 검증 개수/불일치/FAIL 표시. FC3은 10개까지 출력 가능. 예시:

```text
[FC3 Output Verification]
Index    RTL Output    Golden Output    Result
0        C2 (-62)      C2 (-62)         MATCH
1        EC (-20)      EC (-20)         MATCH
2        FA ( -6)      FA ( -6)         MATCH
...
9        02 (  2)      02 (  2)         MATCH
Matched Output : 10 / 10
Padding Match  :  2 / 2
Mismatch       : 0
Result         : PASS
```

FC1/FC2 논리 출력 개수와 실제 값은 각 레이어에 맞춤. 원시 로그는 현재 `GOLDEN_VALUE`, `GOLDEN_COMPARE` 등 형식. 표는 실제 run으로 출력/재현해야 하며 예시를 실제 캡처로 사용 금지.

## 3-D. FP32 기반 MNIST 수행 및 가속기의 MNIST 수행 Test Accuracy 비교

**[의도적 보류] 최종 단계까지 10,000장 실험, TB/스크립트 변경, Accuracy 수치 기입 금지.** 단일 이미지 검증과 별개. 최종 단계의 작업 계약:

1. MNIST Test Set 전체 10,000장, 동일 checkpoint/전처리/순서. Python FP32 및 FXP 모델 모두 GPU(CUDA) 실행. FXP는 RTL과 동일한 integer 계산(정확한 wrap/shift/saturation 포함)을 확인; GPU 실행/정수 정확성을 실제로 확보하지 못하면 제약을 보고하고 사용자 결정 요청. 중간 진행 출력 없이 최종 정확도 및 정답 수만 표시. 정답 label과 FP32/FXP predictions 보존.
2. Vivado XSim TB에서 `labels.hex` 별도 Label Memory를 `$readmemh`로 읽음. 각 이미지의 실제 ARGMAX를 외부 DMEM에 순차 저장, TB가 실제 결과와 정답 Label 직접 비교하고 맞은 개수 누적. 실제 출력/정답 일대일 mapping, 비교 시점, 중복/누락/unknown 검사. 10,000장 실행에 맞는 주소/메모리/프로그램/리셋 및 반복 실행 방식, counter overflow 등을 먼저 검토. DUT 변경 없이 Tester/TB/소프트웨어 변경 우선. 기존 단일 이미지 `golden[0:163]` 방식 그대로 확장했다고 주장하지 않음.
3. 개별 이미지의 비교값 출력 금지. 1% (100장)마다 같은 줄 덮어쓰기, 10% (1,000장)마다 그 줄을 확정하고 다음 줄로. 최종 화면은 10% 단위만 남음. XSim Console에서 CR/flush 덮어쓰기가 불가능하면 10%마다 `$display`. 각 진행률에 완료 이미지 수, 누적 Compute Cycles, 실제 Wall-clock Runtime. TB에서 GEMM+ARGMAX cycles를 측정하여 누적(64-bit 이상), DMA 및 외부 명령 제어 제외. 실제 경과 시간은 호스트에서 XSim 실행 시간을 실측하고 출력과 연결(실시간 stream 또는 지원되는 Tcl/host 방법 검토). `$time`은 simulation time이므로 Runtime으로 쓰지 않는다. 도구 제약으로 host 보조 필요 시 명시. 예시의 수치 채우기 금지.
4. 전체 후 DMEM ARGMAX results를 파일로 추출. 기존 방식대로 보존하지만 Python에서 RTL predictions와 자동으로 비교하지 않는다. 추후 저장 파일만으로 재계산/분석/Terminal 재구성이 가능하도록 한다. 기존 `$fdisplay` dump 방식 사용 가능(기존 코드가 `$writememh`라고 잘못 설명하지 않음).
5. 보고서 Figure 두 개: 실제 Python GPU terminal, 실제 Vivado TB terminal. 양자화 전후 정확도 감소량, RTL 정확도 비교. Python에서 RTL과 자동 cross-compare하는 행은 추가하지 않는다. 추후 사용자가 원하면 저장된 파일로 비교. 재구성 출력은 원본 로그와 별도 표시.

Python Terminal 예상 형식(실제 수치 미정):

```text
========== MNIST Accuracy Test ==========
Device        : CUDA
Total Images  : 10000
Model         Correct       Accuracy
-----------------------------------------
FP32          XXXX/10000      XX.XX%
FXP           XXXX/10000      XX.XX%
-----------------------------------------
Accuracy Drop : X.XX %p
```

Vivado Terminal 예상 형식(실제 수치 미정):

```text
============== RTL MNIST Accuracy Test ==============
Total Images : 10000
Progress      Images       Compute Cycles     Runtime
-----------------------------------------------------
[ 10%]    1000 / 10000         XXX,XXX,XXX    00:XX:XX
[ 20%]    2000 / 10000         XXX,XXX,XXX    00:XX:XX
[ 30%]    3000 / 10000         XXX,XXX,XXX    00:XX:XX
[ 40%]    4000 / 10000         XXX,XXX,XXX    00:XX:XX
[ 50%]    5000 / 10000         XXX,XXX,XXX    00:XX:XX
[ 60%]    6000 / 10000         XXX,XXX,XXX    00:XX:XX
[ 70%]    7000 / 10000         XXX,XXX,XXX    00:XX:XX
[ 80%]    8000 / 10000         XXX,XXX,XXX    00:XX:XX
[ 90%]    9000 / 10000         XXX,XXX,XXX    00:XX:XX
[100%]   10000 / 10000         XXX,XXX,XXX    00:XX:XX
==================== Test Result ====================
Correct Predictions   : XXXX / 10000
Test Accuracy         : XX.XX %
Total Compute Cycles  : XXX,XXX,XXX
Avg. Cycles / Image   : XX,XXX
Simulation Runtime    : XX:XX:XX
=====================================================
```

보존 파일(이름 예시, 기존 디렉터리 정책 유지): `labels.hex`, `rtl_predictions.hex`, `fp32_predictions.hex`, `fxp_predictions.hex` (동일 이미지 순서, 각각 10,000개 32-bit Words), `rtl_metrics.json` (진행별 누적 cycles/실제 runtime, 최종 결과, 측정 기준), `xsim.log` (원본), Python 실행 로그 및 dataset/checkpoint/실행 설정/이미지 순서 metadata. 재구성 시 원본과 별도 파일. 문제 발생 시 원본 결과 및 측정 파일로 조사 가능하도록 보존. 세부 실행 구현은 최종 단계에서만.

# 4. AI 가속기 하드웨어 설계 주요 결과

**[의도적 보류] 1차에는 원래 양식의 제목/실제 캡처 위치/필요 자료만 표시.** 실제 이미지 첨부 후 사용자 검토. FPGA Device, Vivado 버전/환경 및 clock 공통 정보 자리. Schematic과 구현 결과의 실제 설계 경계/OOC 조건 명확히. 재합성/새 측정은 이번 단계에서 하지 않음.

## 4-A. Schematic
- 4-A-1 전체 AI 가속기(프로세서) Schematic
- 4-A-2 권준형 Memory Wrapper Schematic
- 4-A-3 서동민 Accumulator & Postprocess, ARGMAX Schematic
- 4-A-4 최우은 MAC Array, DMA Schematic
- 4-A-5 홍동의 Control Unit / GEMM Controller Schematic

## 4-B. 주요 성능 수치
- 4-B-1 Device Utilization Diagram 실제 캡처
- 4-B-2 Resource Usage Report (Design Runs tab 화면 캡처)
- 4-B-3 Timing Analysis Results: XDC clock 설정 및 Design Timing Summary. 양식상 Negative slack이 있을 때만 문제 block/circuit 설명.
- 4-B-4 Power Summary 실제 캡처

기존 최종 BMEM OOC의 측정값은 리뷰 참고용. 원본 screenshot과 수치가 실제 일치하는지 후속 검토. 4-B에 별도 GEMM 속도 분석 항목 추가하지 않음.

# 5. 자체 평가 및 결론

비교 대상 없이 '빠름/대역폭 큼'을 주장하지 말 것. 주어진 16개 MAC과 목표 모델에 맞춘 설계, 실제 상한 근접성, 범용성, 구조 유지한 확장 가능성. 아래 순서 유지. Cycle 비교 표와 원인 분석 표를 분리. 5-B와 중복하지 않도록 FC3의 자세한 분석은 5-A 효율 분석에 두고 5-B에서 요약/참조.

## 5-A. 설계한 프로세서의 강점

### ① 목표 모델에 적합한 연산/메모리/제어 연계 설계
- GEMV 중심 설계, 8-bit FXP 값 4개를 32-bit SRAM Word에 저장, 4 Weight Bank, 4 Output Lane, 4×4 MAC Array가 서로 대응. 연산/저장 단위의 일치, 재배치 없이 연속적인 연산. Input/Output 동일 형식.
- Weight Bank 동일 주소, Input 주소 그룹별 반복, Weight 순차 증가, Bias/Output 그룹마다 주소 증가. **주소 계산식은 표시하지 말고 말로 간결히 설명.** Counter/순차 주소로 규칙적 제어 가능. 데이터 형식/SRAM/연산 구조를 함께 설계하여 제어를 단순화하고 효율적인 연산 공급을 확보. 다른 설계와 실제 자원량 비교를 했다는 주장은 금지.
- 목표 모델 전체 Weight/Bias 내부 적재, A/B Ping-pong으로 중간 Activation의 외부 전송 및 복사 제거.

### ② Dataflow 및 Spatial/Temporal Reuse, Bandwidth 분석
강의 참고 이미지(`references/reuse_*.png`)에 맞추어 Input/Weight/Output 각 재사용을 비교. 분석 경계는 PE와 누산 경로(내부 SRAM/외부 DMEM reuse와 구분).

| 항목 | Input | Weight | Output/PSUM |
|---|---:|---:|---:|
| Spatial Reuse | 4 | 1 | 4 |
| Temporal Reuse | 1 | 1 | K/4 |
| 이상적 B/W (bits/cycle) | 32 | 128 | 32/(K/4) |

- Input: 16 MACs / 4 × 8 = 32 bits/cycle. Weight: 16 × 8 = 128 bits/cycle. 각 PE operand가 8-bit.
- Output: K/4번 issue 동안 4 Output의 PSUM을 accumulator에 유지; 결과 4×8-bit Word 한 번 저장. 평균 최종 Output write B/W = 32/(K/4) bits/cycle (FC1 0.163, FC2 0.250, FC3 1.000; FC3 padding 포함). Bias/공백 제외. 평균과 순간 32-bit 쓰기 구분. PSUM reuse와 최종 8-bit output B/W를 동일 폭으로 혼동하지 않음. Output Spatial Reuse=4는 4개의 곱셈이 하나의 output partial sum으로 reduction된다는 강의 convention. 강의 이미지의 정의/계산과 정확히 대조하고 표현 조정 필요 시 리뷰에 기록.
- Output Stationary: Partial Sum Register에서 temporal reuse, PSUM SRAM 불필요, 중간 read/write 제거. K가 큰 목표 FC에 적합. Input/Weight의 MAC 공급 경로 내 temporal reuse는 없음; 5-B의 trade-off로 연결. SRAM에 Weight를 계속 적재하는 것과 PE-level reuse는 구분.
- Figure 필요 시 하나: 강의 예시처럼 Input/Weight/Output의 S/T reuse 및 B/W. 기존 구조/재사용 근거에 맞게 그리며, 1차는 표 중심 및 placeholder.

### ③ 이상적인 연산 cycles와 실제 측정값 비교 (먼저 결과만)
- 이상적인 연산 cycles = 총 유효 MAC 연산 수(K×N) / 16. 이 모델에서는 정수. 최대 16개를 모두 유효하게 사용하는 하한.
- 실제 측정 구간: **GEMM Start 수락 직후부터 마지막 Output의 SRAM 저장 완료까지** (start 수락 edge 제외, 마지막 write edge 포함). 측정 도구 이름, 제외 항목 나열 등은 본문 생략; 리뷰에는 근거 보존.

| 항목 | FC1 | FC2 | FC3 |
|---|---:|---:|---:|
| 유효 MAC 수 | 401,408 | 65,536 | 1,280 |
| 이상적 cycles | 25,088 | 4,096 | 80 |
| 실제 cycles | 25,222 | 4,134 | 105 |
| 유효 MAC 활용률 | 99.47% | 99.08% | 76.19% |

유효 활용률 = 이상적 cycles / 실제 cycles ×100. FC1/FC2 99% 이상으로 자체 연산 상한에 근접. 절대 속도 우위 주장 금지.

### ④ 차이 원인 분석 (별도로)

| 발생 원인 | FC1 | FC2 | FC3 |
|---|---:|---:|---:|
| 최초 연산 준비 | 1 | 1 | 1 |
| Output Group 전환 read gap | 127 | 31 | 2 |
| 마지막 결과 처리/저장 | 6 | 6 | 6 |
| 합계(비발행) | 134 | 38 | 9 |

- Output Group마다 4개 채널 연산. 그룹 전환 과정에서 다음 Bias 초기화 및 이전 결과 저장을 위한 제어. 그룹 사이 1 cycle read gap. 최초 Bias 초기화는 첫 MAC input과 겹침; Bias 초기화 횟수만큼 별도 stall이라고 쓰지 않음. 마지막 result 처리 지연도 이미 측정에 포함. 상세 타이밍은 1-B-4/근거 문서 활용.
- FC3 Padding은 별도 stall이나 시간 구성비로 표현하지 않고 마지막 그룹 유효 Lane 감소로 설명.

| FC3 | 처음 8 Output (2개 그룹) | 마지막 2 Output (1개 그룹) |
|---|---:|---:|
| 필요한 유효 MAC | 128×8 = 1,024 | 128×2 = 256 |
| 유효 MAC/cycle | 16 | 8 |
| 연산 발행 cycles | 64 | 32 |
| 발행 중 유효 비율 | 100% | 50% |

- FC3: 완전 유효한 이상적 하한 80; 현 구조에서 64+32=96 issue cycles; 비발행 9, 실제 105. 연산 발행 중 유효 MAC 비율 1280/(96×16)=83.33%; 전체 cycle 중 발행률 96/105=91.43%; 최종 유효 활용률 76.19%. 두 비율을 구분하여 설명. '91.43%가 이상적인 cycle' 등 혼동 방지. 불필요한 cycle 구성비 차트/패딩 추가 stall 표는 만들지 않는다. 필요 시 마지막 그룹의 2/4 Lane을 설명하는 단순 그림(선택).

### ⑤ Roofline 분석 (주파수 독립적 MAC/cycle)
- 기존 `analysis/ROOFLINE_ANALYSIS.md`를 내부 Input/Weight 경로 기준으로 재표현. Peak16 MACs/cycle, operand BW20 Bytes/cycle, ridge 0.8 MAC/Byte.
- 총 유효 MAC 468,224; 실제 Input/Weight operand bytes = (25088+4096+96)×20 = 585,600; AI≈0.7996 MAC/Byte; 세 FC GEMM cycles 합 29,461; 처리량≈15.89 MACs/cycle. 내부 operand 공급과 계산 성능의 균형, 이론 상한에 근접함. Bias/output는 다른 bank/경로이며 위 BW/AI에 포함하지 않음. 경계에 가깝다는 사실이 전체 시스템/외부 메모리 효율 또는 타 설계 대비 우위를 증명하지 않음.
- Figure 필요 시 단순 Roofline, x MACs/Byte, y MACs/cycle, 내부 operand BW limit/compute peak/current measured point. 정확한 수치 검증 후 사용. Cold/Warm 외부 Roofline은 5-B의 DMA trade-off 설명에 도움이 될 경우 한두 문장으로만; 별도 불필요한 분석 그림 피함.

### ⑥ 범용성 및 확장 가능성 (간략)
- 연산 크기, 주소, Quantization/후처리 설정 변경 가능; 특정 모델에 종속되지 않는 모듈/제어.
- 소프트웨어에서 데이터 Packing, Encoding, 제어 신호/실행 순서 변경하여 하드웨어 재사용.
- 레이어별 적재 및 분할 연산을 통해 더 큰 모델 처리 가능. GEMV 반복 및 데이터 재구성으로 Matrix Multiplication, Convolution 등 적용 가능성.
- 목표 모델에 최적화하면서 하드웨어 변경 없이 적용 범위 확장 가능. 단 실제 dimension/Bank capacity, 양자화 및 연산 제약 내에서. 검증된 layer-wise와 미검증 확장 방식을 구분. **구체적인 분할/Im2col/이전 Output을 Bias로 쓰는 사례의 구현 세부는 본문 제외, 리뷰 참고만.** 정밀도 손실을 허용하는 Input 방향 분할 가능성은 보조 검토이며 완전 정확한 연속 누산 지원 주장 금지.

## 5-B. 설계한 프로세서의 단점 (설계에서 아쉬운 점)

- Output Stationary의 Trade-off: Input/Weight의 PE 공급 경로 Temporal Reuse 부재. Output Group마다 동일 Input Vector를 SRAM에서 반복 읽음. Weight는 단일 입력 처리에 따라 각 연산에서 한 번 소비, 여러 이미지 간 SRAM resident와 PE reuse 구분.
- 단일 벡터 GEMV: Batch 병렬 처리 및 Batch 간 Weight reuse 부족.
- 고정 4 Output Lane: 출력 수가 4의 배수가 아니면 일부 Lane 유효 연산 감소. FC3 최종 76.19% (5-A 분석 참조).
- SRAM 용량 및 지원 연산 크기의 제약. 큰 모델은 레이어별/분할 적재 등 필요, 성능 trade-off.
- DMA와 GEMM의 순차 실행, DMA 32 bits/cycle와 내부 operand 공급 160 bits/cycle은 서로 다른 경계. 외부 적재가 잦으면 병목 가능, 목표 모델을 내부에 유지한 후에는 Weight 재적재 불필요. 무조건 memory-bound 주장 금지. 필요 시 기존 외부 cold/warm Roofline으로 설명하되 실제 순차 실행 시간과 상한 구분.
- DSP 없이 LUT 기반 multiplier, PE 확장 시 logic resource 부담 가능. 실제 측정 자원과 예상 제약 구분.

## 5-C. 개선 가능성

**기존 Output Stationary 및 주요 연산 모듈 유지.** Dataflow 전체를 Input/Weight Stationary로 교체하는 방안은 제외. 5-B의 제약에 대응하는 작은 수정/Adapter/복제 중심, 실제 검증되지 않은 예상 효과로 표현. 너무 많은 별도 Figure 불필요.

| 개선 방향 | 방법 및 기대 효과 / 주의사항 |
|---|---|
| Batch 병렬 연산 | 기존 MAC Array, Accumulator, Activation Buffer 병렬 복제; Weight Bank(필요시 Bias) 공유하여 Batch 간 Weight Spatial Reuse 확대. 동일 Weight를 여러 연산 경로에 공급; 추가 activation bandwidth/capacity와 동기 제어 필요. 기존 Weight Banking/Output Stationary 유지. |
| Input Temporal Reuse | MAC 앞 Input Register Buffer/cache 등 추가; 동일 벡터/Tile을 다른 Output Group에서 재사용하여 SRAM 반복 접근 감소. 현재 순서 유지 시 전체 재사용 범위 저장 공간 필요, 작은 Tile만 저장하면 loop reorder 및 추가 PSUM 상태가 필요할 수 있음. |
| Weight reuse | Batch/반복 실행을 위한 작은 buffer/공유 공급 구조 검토; 같은 Weight를 SRAM에 두는 것과 PE-level reuse 구분. Temporal reuse는 해당 weight를 실제로 연속 재사용할 수 있는 스케줄/저장 구조 필요. |
| Convolution 지원 | 기존 MAC/Accumulator 및 Weight Banking 유지, Convolution Window 추출/재배치 Adapter를 입력 공급 경로에 추가. 소프트웨어 im2col 방식(5-A)보다 데이터 공급을 효율적으로 만드는 확장. 실제 window/stride/padding 제어 및 SRAM 용량 검토. |
| Accumulator/Postprocess 일부 확장 | 32-bit PSUM 유지/재입력, 중간 Tile에서 8-bit Requantization 이전의 결과 보존 및 마지막 Tile만 후처리. K 방향 분할 시 기존 Bias 재활용보다 정밀도 손실 없는 누산 지원 가능. 추가 상태/저장 경로 필요. |
| DMA/GEMM 중첩 | 추가 Buffer 및 bank별 접근 제어 개선(현재 배타적 owner 수정 필요), 다음 데이터 선적재. 전면 구조 변경보다는 메모리 제어 확장. |
| 자원 개선 | 기존 multiplier의 DSP mapping, LUT 부담 완화 가능성. 추가 PE/Batch 경로의 자원과 BW 검토. 효과 미실측. |

Batch 확장 Figure는 필요시 Weight Bank 공유→복제된 Input/Output Buffer+MAC+Accumulator. 그 외는 말로 충분하면 Figure 생략.

# 6. 팀원 별 역할 설명

| 팀원 | 담당 역할 |
|---|---|
| 권준형 | Memory Wrapper 설계, 발표 준비 |
| 서동민 | Accumulator & Postprocess, ARGMAX 설계, 보고서 제작 |
| 최우은 | MAC Array, DMA 설계, 발표자료(PPT) 제작 |
| 홍동의 | GEMM Controller 및 Top 모듈 설계, 전체 모듈 통합, Tester 및 Testbench를 포함한 검증 환경 구축 |

1-B 및 4-A 담당 영역 동일하게 적용. 역할은 사용자 확정 기준(기존 repo/PPT의 다른 분담 표현보다 우선). 표지의 혼재 학번/이름은 별도 확인. 1-B와 설계 상세 반복하지 않음.
