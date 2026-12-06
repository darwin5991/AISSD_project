# AI Semiconductor and System Design — Final Project Report 1차 초안

- 작성 기준: 2026-12-06. 기술적 키워드·개괄식, 과제 1~6번 구성 및 최신 팀원 분담 유지.
- 대상: MNIST MLP용 GEMV 가속기. 기존 단일 이미지 기능 검증과 구현 증빙을 근거로 작성.
- 팀 번호·표지 이름/학번: [사용자 결정 필요] 공동 작성 원본의 기재 사항 최종 확인.
- Figure는 종류·내용·기존 위치만 지정. 4번은 캡처 자리, 3-D Accuracy는 공란 유지.
- 근거와 미해결 사항: [REPORT_REVIEW](<REPORT_REVIEW.md>). 과거 원시 NPZ/HEX/WDB/DCP는 현재 기록된 경로에 없어 보존 로그·CSV·리포트·이미지로 확인한 범위를 구분.

## 1. 설계한 AI 가속기 구조

### 1-A. AI 가속기 전체 구조 (Block Diagram)

- 단일 Input Vector의 FC Layer 연산. Input Channel 수 K, Output Channel 수 N, 시작 주소와 후처리 설정을 바꾸어 동일 하드웨어 재사용.
- Datapath와 Control Logic 분리. 연산 모듈은 전달된 데이터·제어에 따라 동작하고, 레이어 실행 순서는 Top 외부 제어에서 설정.
- 4×4 PE: Input 4개를 4개 Output Lane이 공유(shared input), Weight 16개와 병렬 곱셈. Lane별 네 곱의 합을 누산하여 Output Channel 4개 생성.
- Input/Weight/Bias/Output은 signed 8-bit FXP, 한 32-bit Word에 4개 저장. Weight Bank 4개와 Output Lane 4개 대응. 같은 Bank 주소의 Word 하나는 해당 Output Channel의 연속 Input 4개에 대한 Weight.
- Output Stationary: Partial Sum은 Lane별 Accumulator Register에 유지. Output 4개를 Input과 같은 형식으로 저장하여 다음 레이어에 재배치 없이 연결.
- A/B Ping-pong: FC1 A→B, FC2 B→A, FC3 A→B. 목표 모델 전체 Weight/Bias 상주 가능. 정상 추론의 중간 Activation 외부 전송 불필요; 검증용 STORE와 구분.
- FC3: 실제 Output 10개에 Weight/Bias 두 채널을 0으로 Padding하여 12개 연산. 동일한 그룹 제어 유지, ARGMAX는 유효한 10개만 비교.

| 항목 | 설계 사양 |
|---|---|
| 병렬 연산 | 4×4 PE, 최대 16 MACs/cycle |
| 데이터 / 누산 | Signed 8-bit FXP / signed 32-bit Partial Sum·Accumulator |
| SRAM | 7 Banks, logical capacity 470,428 B = 459.4 KiB |
| MAC 피연산자 공급 | Input 32 + Weight 128 = 160 bits/cycle |
| DMA | 연속 전송 구간 최대 32 bits/cycle |

> **Figure 1-A 자리 — 전체 Block Diagram.** 기존 전체도는 구성 참고. Top 내부 Memory Wrapper·MAC Array·Accumulator & Postprocess·GEMM Controller·DMA·ARGMAX 및 주요 데이터/제어 연결 표시. Tester/Instruction Controller와 External DMEM은 Top 밖. 6번의 학생별 담당 영역 표시 필요. [의도적 보류] 최신 분담·간결한 표현에 맞춘 Figure 정리는 후속 단계.

### 1-B. 주요 블록별 (학생별) 구조 (Block Diagram)

#### 1-B-1) 권준형 학생 담당 블록: Memory Wrapper

- 역할: Weight/Bias/Activation 저장, 연산 피연산자 공급, DMA 양방향 전송. Partial Sum은 Accumulator에 보관하여 별도 PSUM SRAM 불필요.
- 7개 독립 Single-port SRAM Bank. 각 Bank는 32-bit Word, 첫 signed byte가 [7:0]에 위치.
- Weight Banking: Output Channel을 4개씩 묶어 각 Lane의 Row를 W0~W3에 배분. 각 Word에는 해당 Row의 연속 Weight 4개 저장. Bias Word 하나에는 같은 그룹의 Bias 4개 저장.
- A/B를 분리하여 Input read와 Output write를 서로 다른 SRAM에서 처리. 레이어 간 버퍼 역할 교환으로 복사·재배치 제거.
- 용량: 목표 모델 전체 파라미터 및 최대 Activation 요구 기준, FC3 Padding 포함.

| Bank | Word 수 | Word 폭 | 용량 |
|---|---:|---:|---:|
| A | 196 | 32-bit | 784 B |
| B | 128 | 32-bit | 512 B |
| W0~W3 | 각 29,280 | 32-bit | 총 468,480 B = 457.5 KiB |
| Bias | 163 | 32-bit | 652 B |
| 합계 | 117,607 | 32-bit | 470,428 B = 459.4 KiB |

- 최종 검증 구성은 Block Memory Generator(BMG) IP 기반. Synchronous read 1 cycle, write/비활성 구간 read-data 유지. Reset은 저장 내용을 초기화하지 않음.
- 외부에서 전달받은 owner로 DMA/GEMM/ARGMAX 접근 MUX 선택. DMA는 주소에 따라 7개 Bank 모두 read/write 가능. GEMM은 Input/Weight/Bias read와 반대 Activation Bank write, ARGMAX는 A/B read.

> **Figure 1-B-1 자리 — Bank/MUX와 Packing.** 공동 DOCX의 Memory Wrapper 설명·도식 재사용 후보. 기존 Memory 상세와 함께 Bank 용량, Weight Row/Word 대응, A/B 흐름 표시. DMA read-data 반환은 실제 RTL의 요청 Bank 선택 경로에 맞춰 확인. 포트·개별 주소선 나열 생략.

#### 1-B-2) 서동민 학생 담당 블록: Accumulator & Postprocess, ARGMAX

**Accumulator & Postprocess**

- 4개 Lane, Lane마다 32-bit Accumulator Register·Result Register·후처리 회로. 입력 4×32-bit Partial Sum → 출력 4×8-bit.
- 그룹 시작: signed 8-bit Bias를 32-bit로 sign extension, Fractional Bits 차이만큼 signed shift하여 Accumulator 초기화(Bias Alignment).
- 유효 Partial Sum 반복 누산, 그 외 유지. 그룹 완료 후 별도 Result Register가 최종 누산값 보존.
- 이전 그룹 마지막 누산 T → T+1 결과 보존과 다음 Bias 초기화 → T+2 이전 Output 저장과 다음 그룹 Partial Sum 소비 중첩. 기존 제어·이벤트 분석과 부합, Figure 표식은 후속 검토.
- 후처리: 선택적 ReLU → Arithmetic Right Shift → signed 8-bit Saturation [−128,127]. FC1/2 ReLU 사용, FC3 미사용. 조합 논리 결과 4개를 32-bit Word로 Packing.
- 출력 주소·Write Enable은 GEMM Controller가 생성. Accumulator는 레이어 번호를 관리하지 않음.

| 대상 | Worst-case 최소 signed Bit Width | 실제 구현 |
|---|---:|---|
| 8×8 곱셈 | 16 | 16-bit 곱 → 32-bit sign extension |
| 네 곱의 합 | 18 | 32-bit Adder Tree·Partial Sum Register |
| FC1 누산, K=784 | 25 | 32-bit |
| FC2 누산, K=512 | 25 | 32-bit |
| FC3 누산, K=128 | 23 | 32-bit |

- 최소 폭은 signed 8-bit 전체 범위와 현재 Bias Shift를 포함한 계산값. 최대 양수 곱 16,384, 네 곱의 합 65,536. 32-bit 통일은 목표 모델 Worst-case 수용이라는 **공학적 해석**; 폭 선정 당시의 이유는 [확인 필요].

> **Figure 1-B-2a/b 자리 — 4 Lane 및 Single Lane.** 기존 병렬 구성, Lane. Bias Alignment·누산 피드백·별도 Result Register·ReLU/shift/saturation을 연속 배치. Register만 제한적 색 사용.

**ARGMAX**

- SRAM Word read → 유지된 Word에서 매 cycle signed byte 하나 선택 → Max/Index 갱신 → 다음 Word 순회.
- Comparator 하나 반복 사용. 첫 값으로 초기화하고 더 큰 값에서만 갱신하여 동점이면 먼저 나온 Index 유지.
- Word는 SRAM read-data 출력에서 유지. ARGMAX 내부에 별도 32-bit Word Register가 추가된 구조는 아님.
- 실제 10개 대상: 3 Word read + 10개 byte 처리 = 13 cycles. Padding 2개 제외, 최종 Index 4-bit.
- 작은 대상에 순차 Comparator를 사용하는 구조적 이점은 분석 가능하나 선택 당시 의도는 [확인 필요].

> **Figure 1-B-2c 자리 — ARGMAX.** 기존 ARGMAX 상세, 공동 DOCX 참고. SRAM read-data 유지·Byte 선택·signed Comparator·Max/Index Register 중심. 추가 Word Register를 그리지 않음.

#### 1-B-3) 최우은 학생 담당 블록: MAC Array, DMA

**MAC Array**

- 4개 signed 8-bit Input과 16개 signed 8-bit Weight. Lane마다 곱셈기 4개와 Adder Tree, 4×32-bit Partial Sum 생성.
- shared input으로 Input SRAM 추가 read 없이 16개 곱셈기에 공급. 4 Weight Bank와 함께 160 bits/cycle 피연산자 제공.
- Input/Weight Register → Product Register → Adder Tree/Partial Sum Register. 16-bit signed 곱을 32-bit로 sign extension하여 저장. Valid를 데이터와 함께 지연하여 입력·결과 대응 유지.
- 연속 유효 입력에서 매 cycle 새 묶음 처리, 최대 16 MACs/cycle. 시간에 걸친 누산은 별도 Accumulator에서 수행.
- [확인 필요] 4×4 선정 당시 대안 비교 기록 미확보. Word·Bank·Lane 대응 효과는 5-A에서 분석.

> **Figure 1-B-3a/b 자리 — 4×4 연결 및 Single Lane.** 기존 병렬 구성, Lane, 공동 DOCX 참고. shared input, Weight 128-bit, Partial Sum 4×32-bit와 Register 경계 표시. 개별 Register Index 나열 생략.

**DMA**

- External DMEM↔Internal SRAM LOAD/STORE. 외부에서 방향·Source/Destination Address·Length(Bytes)·시작 전달, 마지막 Write 후 완료 반환.
- Source read → 다음 cycle 데이터와 목적지 주소 capture → 그다음 cycle Destination write. 주소는 Word마다 4 Byte 증가.
- 읽기·캡처·쓰기를 중첩하여 연속 구간 1 Word/cycle, 최대 32 bits/cycle. N Words 전송은 N+2 cycles(시작 수락 edge 제외, 마지막 write edge 포함).
- 데이터 종류·레이어에 독립적인 전송 경로. 정해진 synchronous 응답 지연 사용.

> **Figure 1-B-3c 자리 — DMA.** 기존 DMA 상세. 양방향 데이터·주소 경로, 주소/데이터 보존·완료 조건 중심으로 단순화. 상세 FSM 설명 생략.

#### 1-B-4) 홍동의 학생 담당 블록: Control Unit (GEMM Controller 및 Top)

- 시작 시 K/N, Input/Weight/Bias/Output 시작 주소, A/B 선택, Bias/Output Shift와 ReLU 설정 수락. 한 번 시작할 때 FC Layer 하나 수행; FC1→FC2→FC3 순서는 외부 제어.
- Output Channel 4개를 한 그룹으로 처리. 그룹 안에서 Input 4개와 Weight 16개를 매 cycle 공급, Counter로 Input 묶음·Output Group 반복 제어.

| 데이터 | 주소 생성 원리 |
|---|---|
| Input | 그룹 내 순차 증가, 새 그룹에서 시작 위치로 복귀 |
| Weight | 네 Bank가 같은 주소 사용, 그룹을 넘어 순차 증가 |
| Bias | 그룹마다 한 Word read |
| Output | 그룹마다 한 Word 저장, Input과 반대 A/B 사용 |

- 고정 지연 제어: SRAM read R → R+1 MAC Input → R+3 이후 Partial Sum valid → R+4 누산. 그룹 마지막 read 기준 R+5 Result capture, R+6 SRAM write.
- 그룹 경계 1 cycle read gap. 이전 결과 후처리·저장과 다음 Bias 초기화·누산 중첩. 최초 Bias 초기화는 첫 MAC Input과 겹침. 마지막 Output write 완료 시 GEMM 종료.
- Top은 메모리·연산·전송·ARGMAX 연결과 Word/byte 변환 담당. 외부 Instruction Controller의 ISA 내부 설명 제외.

> **Figure 1-B-4 자리 — GEMM 제어 원리.** 기존 GEMM 상세는 참고용. 설정 보관→Counter 반복/주소 생성→고정 지연 제어 표시. FSM 세부·Top 전체도 중복 생략.

## 2. Target AI 모델 설명 및 검증용 데이터 추출 방법 및 결과

### 2-A. Target AI 모델 개요

- MNIST 손글씨 0~9 분류 MLP(Multi-Layer Perceptron). 28×28 픽셀 → 784 Input → FC1 512/ReLU → FC2 128/ReLU → FC3 10 → ARGMAX.
- FC: Fully Connected Layer, PE: Processing Element, MAC: Multiply-Accumulate, FXP: Fixed-point, F: Fractional Bits. MAC Array는 부분합 생성, Accumulator는 누산 담당.
- Signed 8-bit FXP Per-tensor Quantization. 저장 정수 코드에 `2^(−F)`를 곱하여 실수 해석. F는 저장 Bit Width와 별개이므로 8-bit Bias에 F9 사용 가능.

| Fractional Bits | FC1 | FC2 | FC3 |
|---|---:|---:|---:|
| Input Activation | 5 | 2 | 2 |
| Weight | 7 | 7 | 7 |
| Bias | 9 | 8 | 7 |
| Output Activation | 2 | 2 | 2 |

- Offline: FP32 값 × `2^F` → round-to-nearest ties-to-even → signed 8-bit clip. 연산 시 Bias Alignment, 32-bit 누산, 출력 Requantization 수행. 이전 Output과 다음 Input의 F 동일.
- 누산 F12/9/9, Bias Shift +3/+1/+2, Output Right Shift 10/7/7. RTL 출력 변환은 산술 우측 shift·saturation이며 offline 반올림과 구분.
- F 선정: 기존 설계 문서는 Bias F9/8/7을 관측 분포의 비포화 표현 범위 기준으로 선택했다고 기록. F 증가 시 표현 간격 감소·범위 축소. [확인 필요] Input F5·Weight F7·Output F2의 최종 후보 비교·최적성 근거는 추가 확인. 과거 notebook Accuracy는 3-D로 전용하지 않음.

> **Figure 2-A 자리 — Model Overview.** 784→512→128→10과 ReLU 위치. [의도적 보류] 전용 Figure 정리, 신규 실험 없음.

### 2-B. AI 모델 데이터 추출 방법 및 결과

#### 2-B-1) AI 모델 가중치

- PyTorch Checkpoint → FC1/2/3 Weight·Bias 추출 → 지정 F로 signed 8-bit 양자화 → Output Row별 Bank 분배 → 연속 네 값 32-bit Packing → FC3 두 Row Weight/Bias Zero Padding → `dmem.hex`.
- Little-endian byte 순서: 첫 값 [7:0], 다음 값 [15:8]. 보존 Packing CSV의 FC2 W0 첫 네 정수 `[12,15,2,30]` → `1E020F0C`, Bias `[-66,-46,-34,16]` → `10DED2BE`.
- DMEM Address = Bank Base Address + Layer Offset + Data Offset(Bytes). HEX Line(1-based) = (DMEM Address − DMEM Base Address)/4 + 1.
- FC2 W1 첫 Word: `0x1001C980 + 0x18800 = 0x10035180`, line 54,369. FC2 W0 첫 Word line 25,089. 주소는 Manifest·생성 소스로 확인; 실제 HEX 줄 재대조는 [확인 필요].

| Figure 자리 | 필요한 내용 | 기존 근거 / 미확보 사항 |
|---|---|---|
| 2-B-1a Python Terminal | FC2 Weight shape (128,512), F7, `[0:8,0:8]` FP32와 decoded FXP+8-bit HEX, W0~W3 packed Word; Bias 일부 | Packing CSV, 파일 목록·해시. 전체 8×8 실제 값 출력 미확보 |
| 2-B-1b 실제 HEX Editor | `dmem.hex` 대응 Weight/Bias 줄, 줄 번호·Word 값 | 원본 HEX 현재 미확보. 확보 후 캡처, 임의 dump 생성 금지 |

- Terminal의 Word Offset은 Bank 내 해당 레이어 시작 기준. FC2는 Row당 128 Words이므로 같은 Bank Row0→Row4 등 사이 생략 표시. FP32/FXP와 Word를 같은 실제 데이터로 대응.
- 원본 위치 계약: 과거 BMEM layer-wise run의 `extracted/original_fp32.npz`, `quantized.npz`, `input/dmem.hex`. 정확한 run 경로·현재 부재는 리뷰에 보존.

#### 2-B-2) Input Activation (Input Neuron)

- Pixel 정규화 `(pixel/255 − 0.1307)/0.3081` → signed 8-bit FXP F5 → 784개를 4개씩 Packing, 196 Words → `dmem.hex`.
- ID0 첫 네 정수 `[-14,-14,-14,-14]`, decoded FXP `[-0.4375,...]`, Packed Word `F2F2F2F2`는 CSV 근거. 원본 Pixel/FP32 출력은 [확인 필요].
- Input Base `0x1007288C`, 첫 Word HEX line 117,284. Data Offset은 Word마다 4 Byte 증가.
- FC2/3 실제 입력은 이전 RTL Output F2. Python의 `fc2_input.hex`/`fc3_input.hex`는 검증·설명용이며 DUT에 재LOAD하지 않음.

| Figure 자리 | 필요한 내용 | 출처 / 상태 |
|---|---|---|
| 2-B-2a Python Terminal | ID0 첫 8 Pixel, normalized FP32, decoded FXP+HEX, packed Word/Index; 원본 이미지 선택 | 생성 소스·CSV. 원본 NPZ/입력 파일 확보 필요 |
| 2-B-2b 실제 HEX Editor | `dmem.hex` line 117,284 등, 같은 Word 대응 | 원본 HEX 미확보, 후속 단계 보류 |

#### 2-B-3) 올바른 연산 검증을 위해 추출한 Output Activation (Output Neuron)

- 양자화 Input/Weight/Bias → 주소·Packing에 독립적인 Python integer Golden → 32-bit wrap, Bias Alignment, 선택적 ReLU, Arithmetic Right Shift, signed 8-bit Saturation → 기대 Output.
- `golden.hex`: FC1→FC2→FC3→ARGMAX 순서, TB 비교용 164 Words. 가속기에 주입하는 Input과 구분.

| 기대 결과 | Words | HEX Line(1-based) |
|---|---:|---|
| FC1 | 128 | 1~128 |
| FC2 | 32 | 129~160 |
| FC3 (Padding 포함) | 3 | 161~163 |
| ARGMAX | 1 | 164 |

- ID0 FC3 정수 `[-62,-20,-6,-1,-5,-33,-60,53,-17,2]`, F2 실수 `[-15.50,-5.00,-1.50,-0.25,-1.25,-8.25,-15.00,13.25,-4.25,0.50]`, ARGMAX 7.
- 기대 Packed Words: `FFFAECC2`, `35C4DFFB`, `000002EF`, `00000007`. 보존 검증 기록·CSV·FC3 종료 GUI와 부합. [확인 필요] 원본 `golden.hex` 마지막 네 줄 직접 확인은 확보 후 수행.

| Figure 자리 | 필요한 내용 | 출처 / 상태 |
|---|---|---|
| 2-B-3a Python Terminal | FC1/2 일부, FC3 전체 10개 decoded FXP+HEX, packed Output·ARGMAX | 검증 기록, 실제 출력 형식 보완은 후속 단계 |
| 2-B-3b 실제 HEX Editor | `golden.hex` 각 레이어 일부·마지막 네 Word | 원본 미확보. 기존 [Packing 그림](<../assets/report_figures/packing_examples.png>)은 참고표이며 Terminal/Editor 캡처를 대신하지 않음 |

### 2-C. AI 모델 연산을 위해 Input Activation, Weight, Output Activation을 AI 가속기 내부에 저장, 가속기 연산 결과를 읽는 방법

- 외부 DMEM만 `dmem.hex`로 초기화. 외부 제어가 DMA의 Source/Destination Address·Length(Bytes)·LOAD/STORE·시작 전달.
- DMA LOAD: DMEM Input/Weight/Bias → 지정 내부 SRAM. Memory Wrapper에서 Bank 선택·Word 주소 변환. 주소·길이는 Byte 기준, 유효한 4 Byte 정렬 범위 사용.

| External DMEM | Base Address | Internal SRAM | Base Address |
|---|---|---|---|
| W0 | 0x10000000 | A | 0x80000000 |
| W1 | 0x1001C980 | B | 0x80020000 |
| W2 | 0x10039300 | W0 | 0x80040000 |
| W3 | 0x10055C80 | W1 | 0x80060000 |
| Bias | 0x10072600 | W2 | 0x80080000 |
| Input | 0x1007288C | W3 | 0x800A0000 |
| Result | 0x10072B9C | Bias | 0x800C0000 |

- 단일 이미지 검증 Memory Map. 내부 주소는 SRAM 접근용 공간이며 용량 비례 그림 아님. 측정 Timer 기록 영역 생략.
- 외부 Weight/Bias 영역은 FC1/FC2/FC3 순서. Layer Offset(Bytes): Weight `0 / 0x18800 / 0x1C800`, Bias `0 / 0x200 / 0x280`.
- 실제 layer-wise 검증은 외부 Layer Slice를 내부 W/Bias offset 0으로 LOAD. 외부 Offset을 항상 내부 Offset으로 적용하지 않음.
- 연산 후 DMA STORE: Output A/B 주소 → 외부 Result 영역. FC1/FC2/FC3 Offset 0/512/640 Bytes, ARGMAX는 외부 제어의 SW로 Offset 652에 기록. 총 656 Bytes(164 Words).
- 레이어별 STORE는 관측용이며 내부 Output을 제거하지 않음. 다음 레이어는 A/B의 실제 이전 Output 직접 사용.
- 종료 후 TB가 별도 Golden Memory와 외부 DMEM 비교. FC1 512개, FC2 128개, FC3 10개+Padding 2개, ARGMAX 1 Word 검사. `$fdisplay`로 결과 파일 저장; 기존 실행은 Python도 독립 Reference와 strict 비교.
- 내부 SRAM 직접 초기화·내부 결과 추출로 정답 판정하지 않음. DMA는 A LOAD/B STORE에 한정되지 않고 7개 Bank 양방향 접근 지원.

> **Figure 2-Ca 자리 — Memory Map.** 외부 영역·내부 Bank·Layer Offset. Manifest 확인 완료, Figure 제작 보류.
>
> **Figure 2-Cb 자리 — 메모리 접근 과정.** `dmem.hex`→External DMEM↔Top 내부 DMA↔Memory Wrapper의 7 Banks. 외부 Control→DMA 설정, LOAD/STORE 양방향, 결과 DMEM→TB 비교. 기존 [적재 순서](<../assets/diagrams/png/layerwise_schedule.png>)는 참고용. ISA/Metadata 상세 생략.

## 3. AI 가속기를 통한 모델 연산 검증 (GPU 연산과의 비교 결과)

- 기존 실제 비교 기준은 **Python CPU integer FXP Golden**. 제목은 과제 양식 유지, GPU FP32 비교 결과로 해석하지 않음.
- MNIST test ID0, label 7, 유일한 이미지 1장 기능 검증. BMEM layer-wise/resident의 보존 비교 결과 모두 일치. 데이터셋 Accuracy와 구분.
- Cycles: 엔진 시작 수락 edge 제외, 최종 write edge 포함. GEMM은 마지막 Output SRAM 저장까지. 활용률·차이 원인은 5번에서 분석.
- Figure 공통: Clock, 실제 Address/Data/Enable, 관련 start/done. DMA는 같은 Word 외부 read→내부 write, 연산은 시작·종료 확대 각각. 현재는 선정 경로·구간만 지정, 이미지 첨부·표식 보류.
- 실제 비교 xsim.log의 `GOLDEN_VALUE`, `GOLDEN_COMPARE`, `NPU_EXTERNAL_PASS` 확인. 새 표 모양 Terminal 출력은 미구현.

### 3-A. FC1 연산 결과 (Output Activation, Output Neuron) 비교

- 784 Input→512 Output. Input 784 B를 A에 최초 LOAD, Weight 각 Bank 25,088 Words·Bias 128 Words LOAD, GEMM A→B, 검증 STORE.
- Input LOAD 198 cycles. Weight LOAD Bank당 25,090/4 Banks 합 100,360 cycles. Bias LOAD 130, GEMM 25,222, Output STORE 130 cycles.
- TB 결과: **512/512 일치, mismatch 0**. Input/Output 196/128 Words.

| Figure 자리 | 기존 후보 / cycle 범위 | 표시·확인 내용 |
|---|---|---|
| 3-A-1 Input 전송 | start, c43~57; end, c234~247 | DMEM read→A write 동일 Word·주소·Enable·시작/완료 |
| 3-A-2 Weight 전송 | W0 start, c299~313; end, c25382~25395 | W0 대표 LOAD, 첫 Word `00060201`; 나머지 Bank 반복 생략 |
| 3-A-3 Computing Start | start, c101134~101151 | start→SRAM read→MAC Input→유효 Partial Sum/누산 |
| 3-A-4 Computing End | end, c126348~126363 | 마지막 read c126352→Result capture→write c126358→done |
| 3-A-5 Output Group 전환 | group, c101329~101344 | 마지막 read c101333, gap c101334, 다음 read c101335, Bias/Result c101338, write c101339 |
| 3-A-6 비교 Terminal | 기존 xsim.log FC1 행, 실제 화면 미확보 | 첫 8개 실제 값·전체 512개 비교 수·mismatch 0. 예시 화면 생성 금지 |

### 3-B. FC2 연산 결과 (Output Activation, Output Neuron) 비교

- FC1이 B에 저장한 512 Input→128 Output, GEMM B→A. Input 외부 재LOAD 없음.
- Weight 각 Bank 4,096 Words, LOAD Bank당 4,098/합 16,392 cycles. Bias 32 Words/34 cycles, GEMM 4,134, Output STORE 34 cycles.
- TB 결과: **128/128 일치, mismatch 0**. 첫 Output 정수 23,62,0,0 → `00003E17`.

| Figure 자리 | 기존 후보 / cycle 범위 | 표시·확인 내용 |
|---|---|---|
| 3-B-1 Input 전송 | 이전 B write, c126352~126362 + FC2 start, c143353~143370 | B SRAM→MAC. 이전 마지막 write Word127과 다음 첫 read Word0은 다르므로 동일 Word 대응 증빙 [확인 필요] |
| 3-B-2 Weight 전송 | W0 start, c126597~126611; end, c130688~130701 | 외부 FC2 Slice→내부 W0 offset0, 첫 Word `1E020F0C` |
| 3-B-3 Computing Start | 위 FC2 start | B read→MAC/누산. 새 Input LOAD로 표시하지 않음 |
| 3-B-4 Computing End | end, c147479~147494 | 마지막 read c147483→A write c147489→done |
| 3-B-5 비교 Terminal | 기존 xsim.log FC2 행, 실제 화면 미확보 | 실제 첫 8개·전체 128개 비교·mismatch 0 |

### 3-C. FC3 연산 결과 (Output Activation, Output Neuron) 비교

- FC2가 A에 저장한 128 Input→10 Output(Padding 포함 12), GEMM A→B. Input 외부 재LOAD 없음.
- Weight 각 Bank 96 Words, LOAD Bank당 98/합 392 cycles. Bias 3 Words/5 cycles, GEMM 105, Output STORE 5 cycles.
- TB 결과: **10/10 및 Padding 2/2 일치, mismatch 0**. ARGMAX expected 7 = actual 7, 13 cycles.
- 세 GEMM 합 29,461 cycles, ARGMAX 포함 29,474 cycles는 이 단일 이미지의 엔진 구간 합. 전체 추론 시간·Accuracy와 구분.

| Figure 자리 | 기존 후보 / cycle 범위 | 표시·확인 내용 |
|---|---|---|
| 3-C-1 Input 전송 | 이전 A write, c147483~147493 + FC3 start, c148359~148376 | A SRAM→MAC. 이전 마지막 write Word31과 첫 read Word0을 같은 데이터라고 연결하지 않음. 동일 Word 대응 [확인 필요] |
| 3-C-2 Weight 전송 | W0 start, c147632~147646; end, c147723~147736 | FC3 Weight LOAD, 첫 Word `FDD2DEFC`, Zero Padding 설명 |
| 3-C-3 Computing Start | 위 FC3 start | A Input read와 valid/누산 |
| 3-C-4 Computing End | end, c148456~148471 | 마지막 read c148460→B write c148466, 최종 Word `000002EF`, done |
| 3-C-5 비교 Terminal | 기존 xsim.log FC3·ARGMAX 행, 실제 화면 미확보 | 현재 첫 8개 출력·전체 10+2개 비교·ARGMAX 7. 전체 10개 표 출력은 후속 승인 필요 |

### 3-D. FP32 기반 MNIST 수행 및 가속기의 MNIST 수행 Test Accuracy 비교

**[의도적 보류] 최종 단계 별도 승인 후 구현·실행. 현재 수치 미기입.**

| 항목 | FP32 | FXP | RTL |
|---|---|---|---|
| 정답 수 / 10,000 |  |  |  |
| Test Accuracy |  |  |  |

> **Figure 3-D-1 자리 — 실제 Python GPU Terminal.** FP32/FXP 정답 수·Accuracy·감소량(%p), 수치 공란.
>
> **Figure 3-D-2 자리 — 실제 Vivado TB Terminal.** 진행률·누적 Compute Cycles·실제 Runtime·최종 정답 수/Accuracy, 수치 공란.

최종 단계 출력·저장 계약(이번에는 미구현):

1. 동일 Checkpoint·전처리·순서의 MNIST test 10,000장. Python FP32/FXP 모두 CUDA 실행, FXP는 RTL wrap/shift/saturation의 정수 정확성 확인. 불가하면 제약 보고·사용자 결정 요청. Python 중간 진행 출력 없이 최종 정확도·정답 수 표시.
2. TB가 `labels.hex`를 별도 Label Memory로 읽고 외부 DMEM의 이미지별 실제 ARGMAX와 직접 비교·정답 수 누적. 결과 순서·비교 시점·중복/누락/X·반복 실행·주소/메모리·Counter 범위 사전 검토. DUT 변경 없이 Tester/TB/소프트웨어 변경 우선.
3. 개별 이미지 비교값 출력 없음. 1%(100장)마다 같은 줄 갱신, 10%(1,000장)마다 줄 확정. CR/flush 미지원이면 10%마다 출력. 완료 이미지 수·누적 GEMM+ARGMAX Compute Cycles(64-bit 이상)·실제 Wall-clock Runtime 표시. DMA/외부 명령 제어 제외, `$time`을 Runtime으로 사용하지 않음.
4. 종료 후 DMEM ARGMAX 파일 보존. Python에서 RTL prediction 자동 cross-compare는 추가하지 않음. 원본 로그와 재구성 출력 구분.
5. `labels.hex`, `rtl_predictions.hex`, `fp32_predictions.hex`, `fxp_predictions.hex`: 동일 순서, 각각 10,000개 32-bit Words. `rtl_metrics.json`: 진행별 누적 cycles/host Runtime·최종 결과·측정 기준. 원본 `xsim.log`, Python 로그, Dataset/Checkpoint 해시·설정·이미지 순서 Metadata 보존.

## 4. AI 가속기 하드웨어 설계 주요 결과

**[의도적 보류] 1차는 캡처 항목·위치·필요 자료만 표시. 기존 측정값은 리뷰에 보존.**

- 공통 설명 자리: Vivado 2025.2 Build 6299465, XSim RTL simulation, Artix-7 `xc7a100tcsg324-1`, BMEM 기반 `accelerator_top` non-project OOC 합성·배치배선, clock 10.000 ns(100 MHz).
- 경계: Tester/Instruction Controller 합성 제외. 내부 register 경로 OOC timing, 외부 command/DMEM/board I/O·reset 전환의 물리 검증과 구분. Power는 routed vectorless estimate.
- 원시 DCP 현재 미확보. 기존 실제 GUI·PDF·raw report 존재. 새 캡처/합성/측정은 수행하지 않음.

### 4-A. Schematic

| 과제 항목 / Figure 자리 | 기존 실제 자료 후보 | 후속 확인 |
|---|---|---|
| 4-A-1) 전체 AI 가속기 (프로세서) Schematic | Core GUI, [Core PDF](<../assets/schematics/exports/core_overview.pdf>) | 실제 6개 주요 블록·합성 경계, 전체/확대 가독성 |
| 4-A-2) 권준형: Memory Wrapper | Bank GUI, BMEM A, [Memory PDF](<../assets/schematics/exports/memory_inside.pdf>) | Bank/MUX·BMG 실제 회로 |
| 4-A-3) 서동민: Accumulator & Postprocess, ARGMAX | Accumulator, Lane, 후처리, ARGMAX | 모듈별 전체/주요 회로 연속 배치 |
| 4-A-4) 최우은: MAC Array, DMA | MAC, 곱셈부, DMA 부분, [DMA PDF](<../assets/schematics/exports/dma_inside.pdf>) | DMA GUI는 valid FF 일부, 전체 경로 자료 병행 |
| 4-A-5) 홍동의: Control Unit / GEMM Controller | GEMM 부분, [GEMM PDF](<../assets/schematics/exports/gemm_inside.pdf>) | GUI 일부 상태 FF/비교기, 전체 자료 별도 선정 |

### 4-B. 주요 성능 수치

#### 4-B-1) Device Utilization Diagram

> **실제 Device View 캡처 자리.** 물리 BRAM/Logic 배치 화면 필요. 현재 미확보, 자원 표로 대체하지 않음. 원시 routed DCP 확보 필요.

#### 4-B-2) Resource Usage Report

> **실제 Design Runs tab / Resource Usage 캡처 자리.** 보존 utilization 확인용. [사용자 결정 필요] non-project OOC에는 완료 Design Runs row 없음. 실제 Utilization Report로 대체할지, 별도 project-mode OOC 재현을 승인할지 후속 결정 필요.

#### 4-B-3) Timing Analysis Results (Timing Constraint Margin Check)

> **XDC clock / Design Timing Summary 실제 캡처 자리.** [XDC](<../../06_fpga/constraints/accelerator_top_ooc.xdc>), Timing Summary. 실제 Negative Slack이 있을 때만 문제 Block/Circuit 설명. 내부 timing·외부 미제약 범위와 DRC 경고 확인.

#### 4-B-4) Power

> **실제 Power Summary / On-Chip Components 캡처 자리.** Power Report. Vectorless, activity file 없음, Confidence Medium 표시. 보드 측정·MNIST switching 기반 전력으로 표현하지 않음.

## 5. 자체 평가 및 결론

### 5-A. 설계한 프로세서의 강점

#### ① 목표 모델에 적합한 연산/메모리/제어 연계 설계

- 8-bit 4개/32-bit Word, 4 Weight Bank, 4 Output Lane, 4×4 MAC Array의 처리 단위 대응. Input/Output 형식 통일로 다음 FC Layer에 재배치 없이 연결.
- Weight Bank는 같은 주소 사용. Input 주소는 그룹마다 반복, Weight는 순차 증가, Bias/Output은 그룹마다 한 Word 이동. Counter·순차 주소 중심의 규칙적 제어.
- 목표 모델 전체 Weight/Bias 상주 가능, A/B Ping-pong으로 중간 Activation 외부 전송·내부 복사 제거. 구조 분석이며 타 설계와 자원량 실측 비교를 했다는 주장은 아님.

#### ② Dataflow 및 Spatial/Temporal Reuse, Bandwidth 분석

- 경계: PE와 누산 경로. SRAM 모델 상주와 PE에서 같은 값을 재사용하는 것을 구분.

| 항목 | Input | Weight | Output/PSUM |
|---|---:|---:|---:|
| Spatial Reuse | 4 | 1 | 4 |
| Temporal Reuse | 1 | 1 | K/4 |
| 이상적 B/W (bits/cycle) | 32 | 128 | 32/(K/4) |

- Input: 16 MACs / Spatial Reuse 4 × 8-bit = 32 bits/cycle. Weight: 16 × 8-bit = 128 bits/cycle.
- Output Spatial Reuse=4는 네 곱을 하나의 Output Partial Sum으로 reduction하는 강의 convention. 네 Output 병렬 생성과 구분.
- PSUM은 32-bit Accumulator에서 K/4회 발행 동안 유지, 최종 8-bit Output 4개만 한 Word 저장. PSUM SRAM 왕복 제거.
- 최종 Output 평균 write B/W: FC1 0.163, FC2 0.250, FC3 1.000 bits/cycle(Padding 포함). Bias·공백 제외한 발행 구간 기준 계산, 순간 write 폭 32-bit. PSUM 폭과 최종 Output 폭 구분.
- Input/Weight의 PE 공급 경로 Temporal Reuse는 1. 긴 K의 Output/PSUM 재사용 효과와 Input SRAM 재읽기 trade-off.

> **Figure 5-A-② 자리(선택).** 강의 reuse_01, reuse_02의 정의를 적용한 4 Input×4 Output·PSUM 유지 그림. 현재는 표 중심, 제작 보류.

#### ③ 이상적인 연산 cycles와 실제 측정값 비교

- 이상적 cycles = 유효 MAC 수(K×N) / 16. 16개 MAC을 모두 유효하게 사용하는 하한.
- 실제 구간: **GEMM Start 수락 직후부터 마지막 Output의 SRAM 저장 완료까지**. 시작 수락 edge 제외, 마지막 write edge 포함.

| 항목 | FC1 | FC2 | FC3 |
|---|---:|---:|---:|
| 유효 MAC 수 | 401,408 | 65,536 | 1,280 |
| 이상적 cycles | 25,088 | 4,096 | 80 |
| 실제 cycles | 25,222 | 4,134 | 105 |
| 유효 MAC 활용률 | 99.47% | 99.08% | 76.19% |

- 유효 활용률 = 이상적 cycles / 실제 cycles ×100. FC1/2는 99% 이상으로 자체 연산 상한에 근접. 타 설계 대비 절대 속도 우위는 미비교.

#### ④ 차이 원인 분석

| 비발행 원인 | FC1 | FC2 | FC3 |
|---|---:|---:|---:|
| 최초 연산 준비 | 1 | 1 | 1 |
| Output Group 전환 read gap | 127 | 31 | 2 |
| 마지막 결과 처리/저장 | 6 | 6 | 6 |
| 합계 (cycles) | 134 | 38 | 9 |

- 그룹마다 Bias 초기화·결과 보존/저장 시점 정렬, 그룹 사이 1 cycle read gap. 최초 Bias 초기화는 첫 MAC Input과 겹치므로 Bias 횟수를 전부 추가 stall로 세지 않음.
- 누산·Result capture·write는 다른 묶음 발행과 겹침. 위 tail 외에 중복 cycle을 더하지 않음.
- FC3 Padding은 별도 stall이 아닌 마지막 그룹의 유효 Lane 감소.

| FC3 | 처음 8 Output (2개 그룹) | 마지막 2 Output (1개 그룹) |
|---|---:|---:|
| 필요한 유효 MAC | 1,024 | 256 |
| 발행 cycle당 유효 MAC | 16 | 8 |
| 연산 발행 cycles | 64 | 32 |
| 발행 중 유효 비율 | 100% | 50% |

- FC3: 유효 연산만의 하한 80 cycles → 현 구조 발행 96(64+32) → 비발행 9 → 실제 105 cycles.
- 발행 중 유효 MAC 비율 83.33%, 전체 cycle 발행률 91.43%, 최종 유효 활용률 76.19%. Padding 물리 연산과 제어 gap 구분.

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

### 5-B. 설계한 프로세서의 단점 (설계에서 아쉬운 점)

- Output Stationary Trade-off: Input/Weight의 PE 공급 경로 Temporal Reuse 부재. Output Group마다 Input Vector를 SRAM에서 반복 읽고, 단일 이미지의 Weight는 각 연산에서 한 번 소비. SRAM 상주와 PE reuse 구분.
- 단일 벡터 GEMV: Batch 병렬 연산·Batch 간 Weight reuse 부족.
- 고정 4 Output Lane: 4의 배수가 아닌 Output에서 일부 Lane Padding. FC3 유효 활용률 76.19%, 원인은 5-A 참조.
- SRAM·Counter·정렬 제약: A/B 용량 비대칭. 큰 모델은 Layer/Tile 적재 필요, K/N field 폭만으로 지원 크기 판단 불가.
- DMA 32 bits/cycle와 내부 Operand 160 bits/cycle은 다른 경계. 모델 재적재가 잦으면 전송 병목 가능. 목표 모델 상주 후에는 Weight 외부 재전송 불필요하므로 항상 memory-bound라고 단정하지 않음.
- DMA/GEMM 순차 실행: 다음 데이터 선적재와 현재 연산 중첩 불가.
- DSP 사용 없이 곱셈을 Logic으로 매핑한 기존 구현. PE/Batch 확대 시 LUT 부담 증가 가능성은 예상, 확장 효과 미측정.

### 5-C. 개선 가능성

**기존 Output Stationary와 주요 연산 모듈 유지. 아래 효과는 미구현·미측정 제안.**

| 개선 방향 | 방법·기대 효과 | 필요한 조건 / 제약 |
|---|---|---|
| Batch 병렬 연산 | MAC·Accumulator·Activation Buffer 복제, Weight Bank 공유로 Batch 간 Weight Spatial Reuse | 추가 Activation 용량/BW·동기 제어, 필요 시 Bias 공급 확대 |
| Input Temporal Reuse | MAC 앞 Input Register Buffer/cache로 그룹 간 벡터 재사용 | 현재 순서 유지 시 재사용 범위 저장 공간 필요. 작은 Tile이면 loop 순서·추가 PSUM 상태 검토 |
| Weight reuse | Batch/반복용 작은 Buffer·공유 공급 | 실제 반복 사용 일정·보존 경로 필요, SRAM 상주와 구분 |
| Convolution Adapter | Window 추출·재배치 공급, 기존 MAC/Accumulator·Weight Banking 재사용 | Window/stride/padding·Activation 용량·정수 형식 검토 |
| Accumulator/Postprocess 확장 | 32-bit PSUM 보존·재입력, 마지막 Tile만 후처리 | 추가 상태·저장/입력 경로 필요 |
| DMA/GEMM 중첩 | 추가 Buffer·Bank별 제어로 다음 데이터 선적재 | 배타적 owner 확장, Single-port 충돌·BW 검증 |
| 자원 개선 | 기존 곱셈기 DSP mapping으로 LUT 부담 완화 가능 | 자원·배선·Timing 실제 비교 필요 |

> **Figure 5-C 자리(선택).** 공유 Weight Bank→복제된 Input/Output Buffer+MAC+Accumulator의 Batch 확장 개념. 제안과 현재 구현 Figure 구분.

## 6. 팀원 별 역할 설명

| 팀원 | 담당 역할 |
|---|---|
| 권준형 | Memory Wrapper 설계, 발표 준비 |
| 서동민 | Accumulator & Postprocess, ARGMAX 설계, 보고서 제작 |
| 최우은 | MAC Array, DMA 설계, 발표자료(PPT) 제작 |
| 홍동의 | GEMM Controller 및 Top 모듈 설계, 전체 모듈 통합, Tester 및 Testbench를 포함한 검증 환경 구축 |

- 최신 사용자 확정 분담 적용, 1-B·4-A와 동일. [사용자 결정 필요] 표지 팀 번호와 학번·이름 최종 확인.
