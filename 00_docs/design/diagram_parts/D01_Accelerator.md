# D01 — Accelerator Architecture

**배치 및 레퍼런스:** 1-A; R01, R03, R07

## 그림에 포함
- Top 경계 내부에 Memory Wrapper, MAC Array, Accumulator & Postprocess, ARGMAX, DMA, GEMM Controller의 6개 블록.
- DMEM 인터페이스 ↔ DMA ↔ Memory Wrapper (32b).
- Memory Wrapper → MAC: Input 32b / Weight 128b. Memory Wrapper → Accumulator: Bias 32b. MAC → Accumulator: Partial Sum 4×32b. Accumulator → Memory Wrapper: Output 32b.
- Memory Wrapper → ARGMAX: 32b. ARGMAX → 외부: Index 4b. GEMM Controller에서 Memory Wrapper/MAC/Accumulator로 주요 제어 점선.
- 담당자 작은 라벨: 권준형(Memory Wrapper), 서동민(Accumulator & Postprocess, ARGMAX), 최우은(MAC Array, DMA), 홍동의(GEMM Controller, Top).

## 제작 참고 (그림에 넣지 않아도 됨)
- Input/Weight/Bias Word는 필요한 곳에서 8b 단위로 unpack된다. MAC의 PSUM Valid도 Accumulator에 전달된다. 외부에서 DMA/GEMM/ARGMAX를 개별 시작시키고 Memory Owner를 선택한다. GEMM Controller가 DMA 또는 ARGMAX를 지휘하는 구조는 아니다. ARGMAX 읽기 요청은 Memory Wrapper로 돌아간다. 이 제어는 포트 라벨 또는 생략으로 처리 가능.

## 배치 및 생략
- Memory Wrapper–MAC–Accumulator를 주 흐름으로 배치하고 Output의 복귀선을 명확히 표현. GEMM은 아래, DMA와 ARGMAX는 주변. Tester/Instruction Controller, SRAM 내부, 개별 Register, 주소표, ISA, 성능값 제외. Bias는 MAC이 아니라 Accumulator로 연결.

## 최종 확인
- 공통 가이드에 맞는 최소한의 라벨, 실제 데이터 방향 및 저장/연산 경계인지 검토. 제작 참고의 정보를 모두 그림에 넣지 않는다.
