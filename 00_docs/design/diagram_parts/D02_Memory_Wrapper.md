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
