# Block Diagram Design Guidelines — v3

## 목적과 참조 우선순위
- 최종 MNIST MLP 가속기의 기능과 데이터 흐름을 이해시키는 기술 도식. 실제 Vivado Schematic이나 검증 화면이 아니다.
- 최우선 레퍼런스: 교수님 과제 공지 `AISSD_project-1(5).pdf` p.15 (R01). 회로 기호, 포트, 비트 폭, 전체 구조와 학생별 상세 구조의 표현 기준. 동일한 회로를 복제하라는 의미는 아니다.
- 다음 레퍼런스: `ViT_X_v2.pdf` (R02~R08). 모듈의 계층, 반복 구조, 전체→대표 내부 확대, 간결한 연결 및 배치를 참고한다. ViT의 색 분류, 실제 회로, 데이터 폭, Systolic 구조, DDR/AXI 등을 본 MLP에 가져오지 않는다.
- ARGMAX 참고 그림(R09)은 정보 밀도·추상화 수준만 참고한다. 디자인이나 실제 배선의 정답으로 사용하지 않는다.
- 그림의 기술적 사실은 각 D01~D12 상세 명세의 실제 MLP 구조를 따른다. 레퍼런스와 명세가 충돌하면 실제 연결·기능을 지키고, 교수님 요구의 표현 기준을 우선 적용한다.

## 그림에 표시할 정보와 제작 참고 정보의 구분
- 각 상세 명세의 **그림에 포함**은 시각화에 필요한 최소 구성이다. **제작 참고(그림에 넣지 않아도 됨)**는 정확한 연결과 생략을 위한 배경 지식이다. 텍스트를 그대로 그림에 옮기지 않는다.
- 핵심 데이터 경로, 저장 요소, 연산기 및 필요한 선택/피드백을 우선한다. 순수 제어·카운터·FSM·주소 bit slicing은 기능을 이해하는 데 필요하지 않으면 생략한다.
- 제어 자체가 설명 대상인 D09에서는 설정·Input Word/Output Group Counter·주소 생성·제어 신호 생성 블록을 구체적으로 표시한다. DMA(D08)는 상단 주소 생성과 하단 양방향 32b 데이터 전달 경로만 핵심으로 단순화한다.
- 여러 실제 소자를 기능 블록 하나로 묶거나, 반복 회로를 대표 1개로 표시할 수 있다. 다만 존재하지 않는 연산/저장 단계 또는 잘못된 연결을 그려서는 안 된다. 생략한 입력·제어가 데이터 경로를 대신하는 것처럼 그리지 않는다.
- 전체 구조는 모듈 단위, 병렬 구조는 Lane 단위, 내부 구조는 필요한 연산기·Register 단위. 동일 회로를 모든 Lane에서 반복하지 않는다.

## 시각 스타일
- 흰색 배경, 검정 선과 글자, Register에만 연한 파란색(권장 #CDE5F4). 교수님 예시의 강조용 빨강/파랑 박스 및 ViT의 모듈별 색 분류는 복제하지 않는다.
- 교수님 그림에 가까운 디지털 회로 표기. Register는 동일한 D/Q 직사각형 기호, 필요 시 Clock 삼각형만 표시. 레지스터 블록 내부에는 해당 레지스터의 이름(제목)을 직접 적으며, 기호와 색상으로 레지스터임을 파악할 수 있으므로 `"Register"` 텍스트 라벨은 생략한다. MUX는 표준 선택기, Multiplier/Adder는 ×/+, Comparator는 >. SRAM은 직사각형. D/Q 기호는 실제 저장 요소에만 사용한다.
- 영어 라벨, 통일된 산세리프 글꼴·선 두께·화살표. 한글 담당자 이름은 원문 유지. 긴 설명 대신 기호와 연결선으로 이해할 수 있게 한다.
- 데이터 흐름은 가능한 좌→우, 선은 수평/수직 위주. 접점과 단순 교차 구분. 데이터는 실선, 꼭 필요한 제어는 얇은 점선. 레지스터 및 기능 블록 내부에는 비트 수를 표기하지 않고 블록 이름만 표시하며, 비트 폭(`8b`, `32b`, `4×8b` 등)은 연결선(wire/path) 위에 간단히 표기한다. 모든 선마다 폭을 반복하지 않는다.
- 모듈의 외곽 경계와 내부 하위 모듈(Sub-module)의 경계를 구분하는 박스를 명시적으로 표시한다. 전체 제목, 문장, Legend, 장식, 그림자, 입체 효과, 임의 강조 박스, 포트 이름의 별도 박스는 제외. 내부 Clock/Reset 공통 배선은 생략(단 D01 Top 외부 I/O 포트 묶음 표기는 예외).
- 도식 내 불필요한 빈 공간이나 한쪽 쏠림이 없도록 블록 크기와 좌우 밀도의 균형을 맞춘다.
- 32b packed word와 4×8b 병렬 데이터 구분. 주소 폭과 데이터 폭을 혼동하지 않는다. 실제 없는 레지스터, FIFO, MUX, 연산기를 추가하지 않는다.

## 제작 및 검토
- 공식 보고서의 기존 Figure 칸 7개(1-A, 1-B-1~4, 2-A, 2-C) 안에 D01~D12 패널 배치. 5번의 설명용 추가 Figure 금지.
- 이미지 생성 AI에 이 가이드 + 해당 명세 + R01 및 해당 보조 레퍼런스를 전달. 저장소나 코드를 추가로 읽을 필요 없음. 명세의 기술 정보가 불명확하면 임의 생성하지 않는다.
- 한 그림씩 회로의 연결, 폭, 데이터 방향, 레지스터 위치, 불필요한 요소의 제거를 검토. 생성형 이미지의 글자/회로 오류를 육안 확인한다.
- 가능한 경우 SVG와 고해상도 PNG를 함께 보존. PNG만 생성 가능하면 PNG 사용. 긴 변 1800px 이상 권장(필수 규격 아님). 보고서 삽입 크기에서도 읽히게 구성.
- 그림 제작 이후에만 보고서 MD/DOCX에 반영한다. 이번 명세 수정에는 그림 생성 및 보고서 수정이 포함되지 않는다.

---

# Block Diagram Image List — v3

| ID | 공식 Figure 위치 | 제작 대상 | 그림에 보일 핵심 | 참고 |
|---|---|---|---|---|
| D01 | 1-A | Accelerator Architecture | 6개 블록 및 연결, 외부 I/O, 담당자 | R01, R03, R07 |
| D02 | 1-B-1 | Memory Wrapper | 7 Bank, 접근 선택, A/B 버퍼 선택 | R01, R03 |
| D03 | 1-B-2 | Accumulator Parallel | 4 Lane, 입력 분기, Output Pack | R01, R04 |
| D04 | 1-B-2 | Accumulator Single Lane | Bias Align, 피드백, Result, 후처리 | R01, R05 |
| D05 | 1-B-2 | ARGMAX | Byte Select, signed Compare, Best Record | R01, R09 |
| D06 | 1-B-3 | MAC Array Parallel | Input 공유, 4개 Dot Product | R01, R04 |
| D07 | 1-B-3 | MAC Single Lane | 4 곱셈, Sign Extend, Product, Adder Tree | R01, R05 |
| D08 | 1-B-3 | DMA | 주소 생성(상단), 32b 양방향 Data 경로(하단), LOAD/STORE | R01, R06, R08 |
| D09 | 1-B-4 | GEMM Controller | 설정, Input/Output Counter, 주소·제어 신호 생성 | R01, R03, R06 |
| D10 | 2-A | MNIST MLP | FC1/2/3, ReLU, ARGMAX | R01, R02 |
| D11 | 2-C | Memory Map | 외부/내부 주소 배치 | R01, R07 |
| D12 | 2-C | Memory Access | TB 내 DMEM↔Top Module(DMA)↔7 Bank 양방향 접근 | R01, R07, R08 |

12개 이미지, 기존 Figure 칸 7개. D03~05, D06~08, D11~12는 각각 동일 Figure 칸 안의 복수 패널이다. 별도의 Figure 칸을 추가하지 않는다. R01은 항상 최우선이고, R09는 정보 밀도만 참고한다.

---

# D01 — Accelerator Architecture

**배치 및 레퍼런스:** 1-A; R01, R03, R07

## 그림에 포함
- Top 외곽 경계 내부에 Memory Wrapper, MAC Array, Accumulator & Postprocess, ARGMAX, DMA, GEMM Controller의 6개 하위 모듈 블록.
- Top 모듈의 외부 입출력 인터페이스를 기능 단위로 묶어 간결하게 표시하고, 실제로 연결되는 내부 모듈과의 연결 관계를 명확히 표현:
  - **Clock / Reset**: Top 경계 외부 입력 포트 묶음으로 표시(내부 개별 블록으로의 공통 배선은 생략).
  - **Control / Configuration Input**: DMA(전송 설정/Start), GEMM Controller(연산 설정/Start), ARGMAX(Length/Start), Memory Wrapper(Memory Owner 선택) 등 실제 제어·설정 대상 내부 모듈로 연결.
  - **External DMEM Interface**: 외부 DMEM ↔ DMA 양방향 32b 데이터·주소 인터페이스.
  - **Done / Status / Prediction Output**: DMA Done, GEMM Controller Done, ARGMAX Done/Status 및 Prediction(Index 4b)이 각 실제 생성 모듈(DMA, GEMM Controller, ARGMAX)에서 외부로 출력.
- 내부 데이터 경로:
  - DMA ↔ Memory Wrapper (32b).
  - Memory Wrapper → MAC Array: Input 32b / Weight 128b. Memory Wrapper → Accumulator & Postprocess: Bias 32b. MAC Array → Accumulator & Postprocess: Partial Sum 4×32b. Accumulator & Postprocess → Memory Wrapper: Output 32b.
  - Memory Wrapper → ARGMAX: 32b.
  - GEMM Controller에서 Memory Wrapper / MAC Array / Accumulator & Postprocess로 주요 제어 점선.
- 담당자 작은 라벨: 권준형(Memory Wrapper), 서동민(Accumulator & Postprocess, ARGMAX), 최우은(MAC Array, DMA), 홍동의(GEMM Controller, Top).

## 제작 참고 (그림에 넣지 않아도 됨)
- Input/Weight/Bias Word는 필요한 곳에서 8b 단위로 unpack된다. MAC의 PSUM Valid도 Accumulator에 전달된다. 외부에서 DMA/GEMM/ARGMAX를 개별 시작시키고 Memory Owner를 선택한다. GEMM Controller가 DMA 또는 ARGMAX를 지휘하는 구조는 아니다. ARGMAX 읽기 요청은 Memory Wrapper로 돌아간다. 외부 Control/Configuration 및 Done/Status 포트는 개별 신호를 모두 나열하지 않고 기능 그룹으로 묶어 실제 연결 대상 모듈과 대응시킨다.

## 배치 및 생략
- Memory Wrapper–MAC Array–Accumulator & Postprocess를 주 흐름으로 배치하고 Output의 복귀선을 명확히 표현. GEMM Controller는 아래, DMA와 ARGMAX는 주변. 외부 입력 인터페이스는 주로 좌측/하단, 외부 출력 인터페이스는 우측으로 기능 단위 그룹화하여 좌우 균형을 유지한다. Tester와 Instruction Controller 자체는 그리지 않는다. SRAM 내부, 개별 Register, 주소표, ISA, 성능값, 내부 Clock/Reset 공통 배선 제외. Bias는 MAC이 아니라 Accumulator로 연결.

## 최종 확인
- 공통 가이드에 맞는 최소한의 라벨, Top 외부 입출력 인터페이스의 기능별 묶음과 실제 내부 모듈 연결, 데이터 방향 및 저장/연산 경계인지 검토. 제작 참고의 정보를 모두 그림에 넣지 않는다.

---

# D02 — Memory Wrapper Architecture

**배치 및 레퍼런스:** 1-B-1; R01, R03

## 그림에 포함
- Memory Wrapper 외곽 경계 내부에 7개 SRAM Bank 세로 정렬: A 196 Words, B 128 Words, W0~W3 각각 29,280 Words, Bias 163 Words. 왼쪽에 Memory Access MUX, 오른쪽에 A/B Input 선택, Weight 4×32b, Bias 32b, ARGMAX Word 32b. DMA는 모든 Bank에 양방향 접근.
- Output 32b → A/B 중 Input과 반대편 Buffer. A/B 선택이 보이게 표현. W0~W3는 공통 Word 주소로 Weight 16개 공급.
- 블록 내부에는 비트 수를 표기하지 않고 이름(필요 시 Bank 깊이)만 표기하며, 데이터 폭(32b, 4×32b 등)은 연결선 위에 표기.

## 제작 참고 (그림에 넣지 않아도 됨)
- 모든 Bank는 Single-port BMG, 1-cycle Read, 공통 32b Word(8b 4개, 첫 값 LSB). Owner에 의해 DMA/GEMM/ARGMAX 중 하나 접근. DMA Read MUX는 요청 시 기록한 Bank의 응답을 반환한다. GEMM은 W/Bias를 읽기만 하며 ARGMAX는 A/B만 읽는다. W Bank b에는 출력 행 b, b+4...의 연속 Input 4개/Word가 배치. Bias Word는 연속 출력 4개. A/B의 Input/Output 형식 동일.

## 배치 및 생략
- 독립 Bank 접근 선택은 하나의 기능 블록으로 묶어도 됨. 32b Word Packing 예시(4×8b, 첫 값 LSB 표기 등)는 그림에 포함하지 않고 제외. 주소 Decoder, owner 인코딩, read-response Bank Register, BMG 내부 primitive, FC별 일정표 제외. 단일 포트 메모리를 별도 Read/Write 물리 포트처럼 표현하지 않음.

## 최종 확인
- 공통 가이드에 맞는 최소한의 라벨, 실제 데이터 방향 및 저장/연산 경계인지 검토. 제작 참고의 정보를 모두 그림에 넣지 않는다.

---

# D03 — Accumulator & Postprocess Parallel

**배치 및 레퍼런스:** 1-B-2; R01, R04

## 그림에 포함
- Accumulator & Postprocess 외곽 경계 내부에 4개 동일 Lane 하위 모듈 경계를 박스로 구분해 배치(`Lane 0`~`Lane 3`, LSB/MSB 구분 표기 생략).
- Bias 4×8b와 Partial Sum 4×32b를 각각 4개 동일 Lane으로 분기. 각 Lane 내부를 텍스트로만 두지 않고 `Accumulator`(레지스터) → `Result`(레지스터) → `Postprocess`(블록)의 간략화된 구조로 시각화. 네 개의 8b Output → Pack → Output Word 32b. 비트 폭은 블록 내부가 아닌 연결선 위에 표기.

## 제작 참고 (그림에 넣지 않아도 됨)
- 각 Lane은 독립적으로 해당 Bias/PSUM을 처리. 공통 Bias Load, PSUM Valid, Result Load, Bias Shift, ReLU Enable, Output Shift가 있으나 전부 생략 가능. Lane 0은 Word LSB. Pack은 조합 배선이며 별도 Register 없음.

## 배치 및 생략
- Lane 네 개를 같은 크기로 배치. D04에서 대표 내부를 설명하므로 세부 회로 반복 금지. Lane 간 합산, 별도 Pack Register, SRAM, 주소·Write Enable 생성 제외.

## 최종 확인
- 공통 가이드에 맞는 최소한의 라벨, 실제 데이터 방향 및 저장/연산 경계인지 검토. 제작 참고의 정보를 모두 그림에 넣지 않는다.

---

# D04 — Accumulator & Postprocess Single Lane

**배치 및 레퍼런스:** 1-B-2; R01, R05

## 그림에 포함
- Single Lane 외곽 경계 내부에 좌→우 데이터 경로 배치: Bias 8b → Bias Align → 32b → MUX. Partial Sum 32b와 Accumulator Q → + → MUX. MUX → Accumulator의 D. Q를 Adder에 피드백.
- Accumulator Q → 별도 Result → `Postprocess` 하위 경계 박스(`ReLU` → `Arithmetic Right Shift` → `Saturation`) → Output 8b. 후처리 3개 블록은 `Postprocess` 경계 박스로 묶어 구분.
- MUX에 `Bias Load` 제어 신호를 점선으로 연결하듯, `ReLU` 블록에도 선택/활성화용 제어 신호(`ReLU En`)를 점선으로 연결해 표시.
- 두 레지스터는 D/Q 기호 내부에 이름(`Accumulator`, `Result`)만 직접 적고 `"Register"` 텍스트와 내부 비트 수는 생략. 비트 폭은 연결선 위에 표기. Bias Align을 Sign Extend와 Shift로 나눌지는 가독성에 따라 선택.

## 제작 참고 (그림에 넣지 않아도 됨)
- Bias Load에서 Bias로 초기화, PSUM Valid에서 합 저장, 그 외 유지. 둘의 동시 활성은 지원하지 않으므로 우선순위를 추가하지 않는다. Result Load에서 이전 누산 결과 저장, 다음 Bias 초기화와 중첩 가능. Bias signed shift(6b)는 좌/산술 우측, Output Shift(5b)는 산술 우측. ReLU는 FC1/2만 활성(`ReLU En`). 포화 범위 −128~127. 상세 제어 폭과 조건은 그림에 넣지 않아도 된다.

## 배치 및 생략
- 피드백이 보이도록 짧고 균형 있게 배치. Bias가 매 cycle 더해지는 구조, 후처리 사이 추가 Register, 상세 제어 Gate, 반복되는 bit width, Clock/Reset 제외. `Bias Load`, `Result Load`, `ReLU En` 등 동작 이해에 필요한 제어만 점선으로 간단히 표시.

## 최종 확인
- 공통 가이드에 맞는 최소한의 라벨, 실제 데이터 방향 및 저장/연산 경계인지 검토. 제작 참고의 정보를 모두 그림에 넣지 않는다.

---

# D05 — ARGMAX Datapath

**배치 및 레퍼런스:** 1-B-2; R01, R09(정보 밀도만)

## 그림에 포함
- 왼쪽 Word 32b → Byte Select → Candidate 8b. Candidate를 signed Comparator(>)와 Best Record의 값 입력으로 분기.
- Index 4b → Byte Select의 선택 입력(하위 2b 사용) 및 Best Record의 Index 입력.
- Best Record에는 `Max Value`와 `Best Index`가 저장됨. 두 레지스터를 한 개 D/Q 묶음으로 표현 가능하며, 레지스터 내부에는 이름만 적고 `"Register"` 텍스트와 비트 수는 생략(비트 폭 8b, 4b는 연결선 위에 표기).
- Max Value Q 8b → Comparator의 두 번째 입력으로 피드백. Best Index Q 4b → Prediction 4b.
- Comparator의 Update는 Best Record의 갱신 제어(점선)로 연결. 초기화는 생략하거나 짧은 Init 라벨만 표시.

## 제작 참고 (그림에 넣지 않아도 됨)
- SRAM의 synchronous read-data가 Word를 유지하며, 내부 별도 32b Word Register 없음. Index는 순차 증가하고 첫 비교에서 초기화, 이후 signed 값이 엄격히 클 때만 갱신(동점은 먼저 나온 Index 유지). Word당 최대 4개 Byte 비교, 설정된 Length에서 종료. FC3 유효 10개만 비교, Padding 제외. 제어 Counter/Word Read scheduling/Length/13 cycles는 실제 사실이지만 그림에 표시할 필요 없음.

## 배치 및 생략
- R09처럼 Byte Select–Compare–Best Record만으로 간단하게. 단 R09의 배선을 그대로 복제하지 않는다: Comparator 출력은 저장할 값이 아니라 Update 제어, Index는 signed 비교의 데이터 입력이 아님, Prediction을 Comparator에 피드백하지 않음. Max Value를 피드백하고 Candidate 및 Index를 실제 저장 입력으로 전달. Counter, FSM, 주소 생성, SRAM 내부, Sort/Softmax, 4개 Comparator 제외.

## 최종 확인
- 공통 가이드에 맞는 최소한의 라벨, 실제 데이터 방향 및 저장/연산 경계인지 검토. 제작 참고의 정보를 모두 그림에 넣지 않는다.

---

# D06 — MAC Array Parallel

**배치 및 레퍼런스:** 1-B-3; R01, R04

## 그림에 포함
- MAC Array 외곽 경계와 각 Dot Product Lane 하위 모듈 경계를 박스로 명시적으로 구분.
- 공통 Input 4×8b → 공유 `Input` 레지스터 묶음 → 네 Dot Product Lane. Weight 4×4×8b → 네 개의 Lane별 `Weight` 레지스터 묶음(각 4×8b) → 해당 Lane.
- 4개의 동일 Dot Product Lane 내부를 텍스트 설명으로만 두지 않고, 간단한 블록(Multiplier, Adder Tree)과 레지스터(`Product`, `PSUM`) 구조로 시각화. 각 Lane → Partial Sum 32b; 전체 4×32b.
- 레지스터 내부에는 이름만 직접 적고 `"Register"` 라벨과 내부 비트 수는 생략하며, 비트 폭은 연결선 위에 표기.

## 제작 참고 (그림에 넣지 않아도 됨)
- Input Register 4개는 전체 Lane이 공유, Weight Register 16개는 독립. 각 Lane의 내부 연산은 D07의 4개 곱과 Adder Tree. Valid는 3 Register 경계에 대응하지만 도식에서는 생략 가능. MAC은 running accumulation을 하지 않는다.

## 배치 및 생략
- 네 Lane 동일 크기로 좌우 밀도와 여백이 균형 잡히도록 배치하고, 공통 Input 선과 독립 Weight 선을 명확히 구분. 각 Lane 내부는 Multiplier·Product·Adder Tree·PSUM의 간략화된 블록/레지스터 구조로 표현하되, D07의 개별 4경로 전체 전개 및 Sign Extend 세부 배선까지는 중복하지 않는다. ViT의 Skew/Systolic/Weight Stationary/Shadow Register/DSP cascade는 이 설계에 없다. Bias, ReLU, 별도 Accumulator 제외.

## 최종 확인
- 공통 가이드에 맞는 최소한의 라벨, 실제 데이터 방향 및 저장/연산 경계인지 검토. 제작 참고의 정보를 모두 그림에 넣지 않는다.

---

# D07 — MAC Array Single Lane

**배치 및 레퍼런스:** 1-B-3; R01, R05

## 그림에 포함
- Single Lane 외곽 경계 내부에 좌→우 경로 배치: Input 4×8b(`Input` 레지스터) 및 Weight 4×8b(`Weight` 레지스터)를 네 곱셈기 ×로 각각 짝지어 연결. 입력 레지스터 라벨에서 `Shared` 표기를 제거하고 `Input`으로만 표기.
- 각 8×8 signed 곱 → 16b → `Sign Extend` 블록 → 32b → `Product` 레지스터. 네 `Product` 레지스터. 16b → 32b 부호 확장은 화살표 위 텍스트가 아니라 실제 `Sign Extend` 블록으로 표시.
- 4개 Product → 2개 + → 1개 + → `PSUM`(또는 `Partial Sum`) 레지스터 → Partial Sum 32b. Adder Tree는 4→2→1이며 중간 레지스터 없음.
- 레지스터 내부에는 이름(`Input`, `Weight`, `Product`, `Partial Sum` 등)만 직접 적고 `"Register"` 텍스트와 내부 비트 수는 생략. 비트 폭(8b, 16b, 32b)은 연결선 위에 표기.

## 제작 참고 (그림에 넣지 않아도 됨)
- Operand Register는 MAC Array 입구의 실제 Register. D07의 Input Register는 D06에서 이미 공유한 Register의 표현이며 새로 복제한 하드웨어가 아니다(단 도식 라벨은 `Input`으로만 표기). Product는 16b signed를 32b로 확장, 모든 Adder는 32b. Valid 지연은 3 Register 경계.

## 배치 및 생략
- 평행한 네 경로가 Tree로 수렴. `Adder Tree` 영역이 과도하게 크지 않도록 축소하여 전체 좌우 밀도와 블록 크기의 균형을 맞춘다. 개별 Index, Valid Delay, Stage 번호, Bias, running Accumulator, DSP primitive, Systolic 이웃 PE 연결 제외. 실제 Register 위치 유지.

## 최종 확인
- 공통 가이드에 맞는 최소한의 라벨, 실제 데이터 방향 및 저장/연산 경계인지 검토. 제작 참고의 정보를 모두 그림에 넣지 않는다.

---

# D08 — DMA Architecture

**배치 및 레퍼런스:** 1-B-3; R01, R06, R08

## 그림에 포함
- External DMEM ↔ DMA(외곽 경계) ↔ Internal SRAM Interface 구조. 아래 세 가지 핵심 동작이 명확히 드러나도록 최대한 단순하게 표현한다.
- **상단 — 주소 생성부(권장 배치):**
  - `src`, `dst`, `len`을 저장하는 레지스터(내부에는 이름만 표기하고 `"Register"` 텍스트와 비트 수는 생략)와 이를 기반으로 주소를 생성하는 `Address Generation` 블록.
  - `LOAD / STORE` 설정 신호에 따라 DMEM 주소와 SRAM 주소의 Source(Read)/Destination(Write) 역할이 서로 바뀌는 구조가 드러나도록 연결.
- **하단 — 데이터 전달 경로(권장 배치):**
  - External DMEM과 Internal SRAM의 Data Port가 연결되어 있으며, 그 사이에 32-bit `Data`(또는 `Write Data`) 레지스터가 존재하는 단일 경로.
  - 데이터 경로는 양방향 화살표 또는 방향 표시 없는 연결선으로 표현하며, 비트 폭 `32b`는 레지스터 내부가 아닌 연결선 위에 표기.
  - `LOAD / STORE` 설정에 따라 Source와 Destination이 전환되어(LOAD: DMEM→SRAM, STORE: SRAM→DMEM) 동일 데이터 경로를 재사용함이 이해되도록 표시.

## 제작 참고 (그림에 넣지 않아도 됨)
- 실제 DMA는 Source/Destination Cursor를 읽기 요청마다 +4 증가시키고 남은 Word 수를 감소시킨다. Destination Cursor는 Response Address Register에 먼저 보존한 뒤 다음 cycle에 Write Address Register와 Write Data Register를 함께 저장한다(Read Request R → Capture R+1 → Write R+2). 방향 설정(LOAD/STORE)으로 같은 32b 경로를 양방향 전송에 재사용하며, 마지막 Write 이후 Done을 출력한다. 주소와 Length는 Byte 단위다. 이 정보는 실제 구현과 모순되는 연결을 피하기 위한 배경지식이며, 도식에는 그리지 않는다.

## 배치 및 생략
- 주소 생성부는 상단, 데이터 전달 경로는 하단에 배치하고 좌우 여백과 밀도의 균형을 맞춘다. 세부 MUX(Read Data MUX 등), 주소 지연 Register(Response/Write Address Register), FSM, 개별 +4 회로, Counter, Valid 신호, AXI, Burst, FIFO, 성능 수치는 동작 이해에 필수적이지 않으므로 생략한다. 단, 실제 구현과 모순되는 가상의 데이터/주소 연결이나 존재하지 않는 저장 단계는 만들지 않는다.

## 최종 확인
- 공통 가이드에 맞는 최소한의 라벨, `src/dst/len` 기반 주소 생성, 32-bit Data 레지스터 중심의 양방향 데이터 경로, `LOAD / STORE`에 따른 Source/Destination 전환이 간결하고 모순 없이 드러나는지 검토. 제작 참고의 정보를 모두 그림에 넣지 않는다.

---

# D09 — GEMM Controller

**배치 및 레퍼런스:** 1-B-4; R01, R03, R06

## 그림에 포함
- GEMM Controller 외곽 경계 내부를 **상위 구조 중심의 4개 핵심 블록**과 간결한 블록 간 연결만으로 표현한다. 레지스터 영역에만 연한 파란색(`#CDE5F4`)을 적용하고, 블록 내부에 `"Register"` 텍스트와 비트 수는 표기하지 않는다.
- **1. Configuration** (하나의 큰 레지스터 블록 또는 영역 — 연한 파란색 `#CDE5F4` 적용, 개별 작은 레지스터로 세세히 분리하지 않음):
  - 저장 항목: `Input / Output Size`, `Input Base Address`, `Weight Base Address`, `Bias Base Address`, `Output Base Address`, `Bias Shift`, `Output Shift`, `ReLU Enable`, `Buffer Select`
- **2. Loop Counters** (하나의 영역 안에 두 Counter 블록과 최소한의 관계 화살표만 간결히 배치):
  - `Input Word Counter`
  - `Output Group Counter`
  - 두 Counter 사이의 간단한 화살표와 `end`, `next group`, `reset` 정도의 최소 표기로 반복 관계 표현(한 Output Group 내 Input Word Counter 반복 → 완료 시 Output Group Counter 증가 → Group 전환 시 Input Word Counter 초기화).
  - Counter 값이 `Address Generation`과 `Control Signal Generation`으로 전달됨이 보이게 연결.
- **3. Address Generation** (하나의 블록 또는 영역):
  - Base Address와 Counter를 이용해 4개 주소를 생성하여 `Memory Wrapper`로 전달.
  - 우측 출력: `Input Address`, `Weight Address`, `Bias Address`, `Output Address` (4개 출력으로 간결히 표시).
- **4. Control Signal Generation** (하나의 블록 또는 영역):
  - GEMM 진행 상태에 따라 주요 제어 신호(`SRAM Control`, `MAC Input Valid`, `Bias Load`, `Result Load`, `Output Write`, `Done`)를 생성.
  - 제어 신호를 하나씩 길게 뽑지 않고 연결 대상별(`to Memory Wrapper`, `to MAC Array`, `to Accumulator & Postprocess`, `Done`)로 묶어서 간결하게 출력.
- **블록 간 연결 관계 ("설정값 + 반복 정보 → 주소 / 제어 신호 생성"의 전체 흐름):**
  - `Configuration` → `Loop Counters`
  - `Configuration` → `Address Generation`
  - `Configuration` → `Control Signal Generation`
  - `Loop Counters` → `Address Generation`
  - `Loop Counters` → `Control Signal Generation`
  - `Address Generation` → `Memory Wrapper`
  - `Control Signal Generation` → 각 대상 모듈 (`to Memory Wrapper`, `to MAC Array`, `to Accumulator & Postprocess`, `Done`)

## 제작 참고 (그림에 넣지 않아도 됨)
- Input Word 반복 횟수는 `K/4`(0 ~ `K/4−1`), Output Group 수는 `ceil(N/4)`(0 ~ `ceil(N/4)−1`)이다. Input 주소는 Output Group마다 시작점(`Input Base`)으로 복귀하고, Weight 주소는 `Weight Base`부터 연속 증가하며 4개 Weight Bank(`W0~W3`)에 공통 공급된다. Bias와 Output 주소는 Output Group마다 1 Word씩 증가하며 Output 주소는 저장 시점에 맞게 지연 적용된다. 실제 Word 주소 폭은 Input/Output/Bias 8b, Weight 15b이다. 타이밍 관계는 Read +1 cycle MAC Input Valid, 그룹 마지막 Read +5 cycle Result Load, +6 cycle Output Write이며, 다음 그룹 Bias Load는 이전 결과 저장과 중첩되고 그룹 전환 시 Read gap 1 cycle을 둔다. 마지막 Output 저장 완료 후 Done을 출력한다. 외부에서 GEMM Controller를 별도 시작시키며, GEMM Controller는 DMA나 ARGMAX를 직접 실행하거나 제어하지 않는다.

## 배치 및 생략
- 권장 배치(둘 중 더 단순하고 읽기 쉬운 구성을 선택):
  - 배치 A: 왼쪽 `Configuration` / 가운데 위 `Loop Counters` / 가운데 아래 `Address Generation` / 오른쪽 `Control Signal Generation`
  - 배치 B: 왼쪽 `Configuration` / 가운데 `Loop Counters` / 오른쪽 위 `Address Generation` / 오른쪽 아래 `Control Signal Generation`
- 텍스트를 최소화하고 블록과 연결만으로 핵심 구조가 전달되게 구성하며, 좌우 여백과 밀도의 균형을 맞춘다.
- **명시적 생략 항목:** 개별 작은 Configuration 레지스터 분리, Counter의 세부 범위·종료 조건·비교 회로 및 상세 제어 신호, 개별 Adder·Cursor·Delay Register, 주소 계산 수식과 연산식, 내부 Read/Issue Control·Pipeline Delay 및 구체적 파이프라인 타이밍 구조, 개별 FSM 상태, 모듈 내부 조합회로, 모든 출력 신호의 개별 연결선, 긴 설명 문장, DMA/ARGMAX 제어, 외부 ISA/Instruction Controller.

## 최종 확인
- 공통 가이드에 맞는 최소한의 라벨, 4개 핵심 블록(`Configuration`, `Loop Counters`, `Address Generation`, `Control Signal Generation`)과 블록 간 연결 및 대상 모듈별 출력 묶음이 단순하고 명확하게 드러나는지 검토. GEMM Controller가 DMA/ARGMAX를 제어하는 것처럼 표현하지 않았는지 확인하고, 제작 참고의 세부 구현을 그림에 넣지 않는다.

---

# D10 — MNIST MLP Architecture

**배치 및 레퍼런스:** 2-A; R01, R02

## 그림에 포함
- 전체 처리 흐름: `MNIST Image` → `Flatten` → `FC1` → `FC2` → `FC3` → `ARGMAX` → `Class 0–9` (Class Index).
- 기존의 Flatten·FC·ReLU를 각각 독립된 사각형으로 나열하는 방식 대신, **`FC1`, `FC2`, `FC3` 세 개의 Layer를 중심으로** 시각적 비중을 높여 구성한다. 각 FC 블록은 일관된 크기와 내부 구성을 유지한다:
  - **FC1**: `784 → 512` (Input 784, Output 512), **`ReLU`를 FC1 블록 내부에 포함**
  - **FC2**: `512 → 128` (Input 512, Output 128), **`ReLU`를 FC2 블록 내부에 포함**
  - **FC3**: `128 → 10` (Input 128, Output 10), **ReLU 없음**
- **입력 및 출력:**
  - 입력은 단순한 빈 격자가 아니라 **손글씨 숫자가 포함된 28×28 MNIST 형태의 이미지**로 표현한다.
  - `Flatten` 결과는 `784`개 원소임을 간결하게 표시한다.
  - `ARGMAX`는 `10`개 출력 중 최댓값의 Index를 선택하는 구조로 간결하게 표현한다.
  - 최종 출력은 `Class 0–9`로 표시한다.

## 제작 참고 (그림에 넣지 않아도 됨)
- 실제 모델의 FC3 출력 크기는 10이며, 하드웨어 구현에서는 4-Lane 정렬을 위해 12로 Padding하지만 모델 구조도에는 10으로 표기한다. FC3 이후에는 ReLU나 Softmax가 없다. 특정 예측 숫자 값 확정이나 Accuracy 수치는 포함하지 않는다.

## 배치 및 생략
- 다른 Block Diagram과 동일하게 흰색 배경과 검은색 선을 사용한다.
- `FC1`, `FC2`, `FC3`의 시각적 비중을 높이고 크기·내부 배치를 통일하여 전체 처리 순서, 각 Layer의 입출력 크기(`784 → 512`, `512 → 128`, `128 → 10`) 및 활성화 함수 유무가 한눈에 들어오도록 구성한다.
- **불필요한 외곽 테두리와 전체 제목은 제거**한다. 별도의 독립된 큰 `ReLU` 블록을 만들지 않는다. 단순한 빈 격자 입력, 모든 뉴런과 연결선을 그리는 복잡한 신경망 구조, Quantization 표, SRAM/PE, 학습 과정은 제외한다.

## 최종 확인
- 손글씨 숫자가 포함된 28×28 MNIST 입력, Flatten(784), ReLU가 내장된 FC1/FC2와 ReLU 없는 FC3(128→10), ARGMAX 및 `Class 0–9` 출력이 외곽 테두리·제목 없이 간결하고 균형 있게 표현되는지 검토. 제작 참고의 정보를 모두 그림에 넣지 않는다.

---

# D11 — Memory Map

**배치 및 레퍼런스:** 2-C; R01, R07(배치 참고). 1장 검증 환경의 주소 Map. 아래 수치는 기존 보고서 Notes의 값이며 임의 변경 금지.

## 그림에 포함
- External DMEM과 Internal SRAM의 두 세로 열, 각 영역 이름 및 Base Address를 전체 영역 단일 칸 레이아웃으로 통일하여 표시. 각 FC Layer별 상세 Offset 수치는 생략한다.
- `Weight W0~W3`는 하나의 실선 외곽 박스로 묶고, 내부 경계(`W0`/`W1`/`W2`/`W3` 사이)만 점선으로 구분하여 한 묶음임을 표시한다. External DMEM에서도 `Weight W0~W3`와 나머지 영역 사이, 그리고 `Result` 영역 앞에 빈 간격을 두어 Internal SRAM과 균형 있게 구분한다.
- 주소가 핵심이므로 14개 Base Address 숫자는 정확히 표시하되, 용량/깊이는 가독성에 따라 간결하게 병기하거나 생략할 수 있다.

## 제작 참고 (주소와 용량 데이터)

## 외부 DMEM (Byte Address)
낮은 주소에서 높은 주소 순서로 7개 영역을 세로 배열한다. 실제 용량에 비례하지 않는 주소 Map.

| Region | Base Address | Size |
|---|---|---|
| Weight W0 | 0x10000000 | 117,120 B |
| Weight W1 | 0x1001C980 | 117,120 B |
| Weight W2 | 0x10039300 | 117,120 B |
| Weight W3 | 0x10055C80 | 117,120 B |
| Bias | 0x10072600 | 652 B |
| Input | 0x1007288C | 784 B |
| Result | 0x10072B9C | 656 B |

- W0~W3 각 영역의 FC1/FC2/FC3 Byte Offset: 0x00000 / 0x18800 / 0x1C800. 네 Bank 동일 (그림에는 생략).
- Bias 영역의 FC1/FC2/FC3 Offset: 0x000 / 0x200 / 0x280 (그림에는 생략).
- Result 영역의 FC1/FC2/FC3/ARGMAX Offset: 0 / 512 / 640 / 652 B. 마지막은 32b Word 하나 (그림에는 생략).

## 내부 SRAM (Byte Address)
| Bank | Base Address | Word Depth (32b) |
|---|---|---:|
| A | 0x80000000 | 196 |
| B | 0x80020000 | 128 |
| W0 | 0x80040000 | 29,280 |
| W1 | 0x80060000 | 29,280 |
| W2 | 0x80080000 | 29,280 |
| W3 | 0x800A0000 | 29,280 |
| Bias | 0x800C0000 | 163 |

## 배치 및 생략
- 외부 DMEM과 내부 SRAM을 좌우 두 열로 균형 있게 배치하고 주소 라벨을 명확하게 표시. `Weight W0`, `Bias`, `Result`만 좌우 두 칸으로 분할하지 않고 전체 영역을 단일 칸 레이아웃으로 통일한다. 각 FC Layer별 상세 Offset 수치는 생략하고, `Weight W0~W3`는 실선 외곽 박스로 묶어 내부만 점선으로 구분한다. Base Address는 생략하지 않는다. 작은 `Not to scale` 라벨 허용.
- 내부 SRAM 주소 슬롯 간격 0x20000이 실제 Bank 용량이라는 오해를 만들지 않는다. 내부 Result 전용 Bank를 추가하지 않는다(Output은 A/B). 외부 Result 영역은 검증용 결과 회수 공간.
- DMA의 회로 상세, 주소 계산식, ISA/IMEM, 모델 학습 관련 영역, 가상 주소 범위 끝값, FC Layer별 Offset 수치 생략. 주소와 물리 SRAM 깊이를 정확히 구분.
- 검토: 외부·내부 Base Address 14개가 모두 정확한가? 전체 영역이 단일 칸으로 통일되고 FC Offset이 생략되었는가? Weight W0~W3가 실선 외곽 + 내부 점선 경계로 묶였는가? Output은 내부 A/B에 저장되는가?

---

# D12 — Memory Access Architecture

**배치 및 레퍼런스:** 2-C; R01, R07, R08

## 그림에 포함
- 최외곽 `TB` 모듈 박스를 추가하여 `External DMEM`, `Top Module`, `External Control` 전체를 감싸도록 구성한다.
- `TB` 내부: `External DMEM` ↔ `Top Module`(내부 `DMA` ↔ `Memory Wrapper` / 7 Banks: A, B, W0~W3, Bias). 공통 32b 데이터, LOAD/STORE 방향이 보이게 표시. `External Control` → `Top Module` 내부 `DMA`는 짧은 제어 점선으로 연결.
- `TB` 외부에서 `dmem.hex`가 들어오는 요소는 제외하고 `External DMEM`만 표시한다.

## 제작 참고 (그림에 넣지 않아도 됨)
- 외부 DMEM만 파일로 초기화(단 그림에는 `dmem.hex` 입력을 표시하지 않음). DMA는 7 Bank 모두 읽기/쓰기 가능. A/B에 저장된 출력은 STORE로 외부 Result 영역에 회수. 레이어별 결과 회수는 검증용이며 중간 Activation 외부 전송은 일반 추론 필수 아님. 외부 설정은 src/dst/len/direction/start, 완료 Done. Golden 비교는 외부 검증 경로이며 필요할 경우에만 별도 작게 표현.

## 배치 및 생략
- 가속기 경계 이름은 `Accelerator` 대신 `Top Module`로 표기하고, 최외곽 `TB` 모듈 경계 내부에 `External DMEM`, `Top Module`, `External Control`을 균형 있게 배치한다. `TB` 외부 `dmem.hex` 입력 요소는 제외. 주소 숫자는 D11, DMA 내부는 D08에서 설명하므로 반복하지 않음. Tester/IC, ISA, 별도 외부 DRAM protocol, 모든 제어 신호, Resident/Layer-wise 일정표 제외. 내부 SRAM 직접 초기화, DMEM→SRAM DMA 우회, A LOAD 전용/B STORE 전용 표현 금지.

## 최종 확인
- 공통 가이드에 맞는 최소한의 라벨, 실제 데이터 방향 및 저장/연산 경계인지 검토. 제작 참고의 정보를 모두 그림에 넣지 않는다.

---

# Reference Index

원본 PDF에서 실제 페이지를 렌더링한 참고 이미지 및 사용자가 올린 ARGMAX 원본을 수록한다. 이 파일들은 제작할 MLP 그림이 아니라 참조용이다. PDF 페이지는 파일 내 1-based 페이지 번호이며 교수님 슬라이드는 총 62쪽 표기 중 제공본 39쪽이다.

| ID | 출처 | 적용 기준 | 가져오지 않을 내용 |
|---|---|---|---|
| R01 | 교수님 공지 p.15 | **최우선**. 포트·회로 기호·비트 폭·전체 및 IP별 내부 구조 | 예시 행렬 연산의 실제 구성, 강조용 박스 |
| R02 | ViT_X p.4 | 모델 흐름을 간단히 연결하는 방식 | DeiT 모델, 색 분류 |
| R03 | ViT_X p.9 | 주요 모듈의 배치, 공유 데이터 경로 | ViT의 Descriptor/DDR/Softmax 등 |
| R04 | ViT_X p.22 | 반복 Array 및 대표 연산 단위 표현 | 8×8, Skew, systolic 연결 |
| R05 | ViT_X p.23 | 전체→대표 내부 상세 및 연산 기호 | Shadow Register, DSP cascade, ViT의 색 |
| R06 | ViT_X p.25 | 데이터 경로와 필요한 제어의 분리 | Weight Loader의 실제 구조/개별 Counter |
| R07 | ViT_X p.45 | Top 경계와 모듈 연결 | RISC-V/Host/AXI |
| R08 | ViT_X p.46 | 메모리 전달 경로를 기능 블록으로 묶는 방식 | DDR/AXI/MIG 및 실제 폭 |
| R09 | 사용자 ARGMAX 이미지 | **정보 밀도만**. Byte Select–Compare–Best Record | 디자인, 제목 및 잘못된/모호한 배선 |

R09의 비교기는 Candidate와 Max Value를 비교해야 한다. Update는 저장 제어이며 D 입력 데이터가 아니다. Index는 선택/저장용, Prediction은 Best Index의 출력이다. 이 관계는 D05 명세를 따른다.

원본 PDF는 `Sources/`에 함께 보존한다. 참고 이미지는 페이지 전체를 그대로 렌더링한 것으로, 필요할 때 해당 그림 영역만 참고한다. 색상/기호/글꼴은 공통 가이드의 규칙을 적용한다.

---

## R01 Professor p15

![R01_Professor_p15 — AISSD_project-1(5).pdf p.15](<../assets/references/R01_Professor_p15.png>)

---

## R02 ViT model p04

![R02_ViT_model_p04 — ViT_X_v2.pdf p.4](<../assets/references/R02_ViT_model_p04.png>)

---

## R03 ViT overview p09

![R03_ViT_overview_p09 — ViT_X_v2.pdf p.9](<../assets/references/R03_ViT_overview_p09.png>)

---

## R04 ViT array p22

![R04_ViT_array_p22 — ViT_X_v2.pdf p.22](<../assets/references/R04_ViT_array_p22.png>)

---

## R05 ViT cell p23

![R05_ViT_cell_p23 — ViT_X_v2.pdf p.23](<../assets/references/R05_ViT_cell_p23.png>)

---

## R06 ViT weight loader p25

![R06_ViT_weight_loader_p25 — ViT_X_v2.pdf p.25](<../assets/references/R06_ViT_weight_loader_p25.png>)

---

## R07 ViT top p45

![R07_ViT_top_p45 — ViT_X_v2.pdf p.45](<../assets/references/R07_ViT_top_p45.png>)

---

## R08 ViT memory path p46

![R08_ViT_memory_path_p46 — ViT_X_v2.pdf p.46](<../assets/references/R08_ViT_memory_path_p46.png>)

---

## R09 — ARGMAX 정보 밀도 참고

![ARGMAX — 정보 밀도만 참고](<../assets/references/R09_ARGMAX_information_reference.png>)
