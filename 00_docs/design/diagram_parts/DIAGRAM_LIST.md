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
