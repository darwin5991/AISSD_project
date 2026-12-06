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
