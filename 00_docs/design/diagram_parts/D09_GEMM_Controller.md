# D09 — GEMM Controller

**배치 및 레퍼런스:** 1-B-4; R01, R03, R06

## 그림에 포함
- GEMM Controller 외곽 경계 내부에 Start / Configuration → `Configuration` 레지스터 → Loop / Address Control 및 Timing Control. 세 가지 기능이 보이는 간단한 제어 구조. 레지스터 블록 내부에는 이름(`Configuration`)만 적고 `"Register"` 텍스트는 생략.
- Address Control → Memory Wrapper: Input/Weight/Bias/Output Address 및 Buffer Select.
- Timing Control → Memory Wrapper/MAC/Accumulator: Read/Write, Valid, Bias/Result 제어. Done → 외부.
- 설정값은 K/N, Base Address, Postprocess Config 정도의 짧은 그룹 라벨만.

## 제작 참고 (그림에 넣지 않아도 됨)
- Input Word 반복 K/4, Output Group ceil(N/4); Input 주소는 그룹마다 시작점으로 복귀, Weight 주소는 연속 증가하고 4 Bank 공통. Bias/Output은 그룹마다 1 Word 증가. Output Group은 저장 시점에 맞게 지연. 실제 Word 주소 Input/Output/Bias 8b, Weight 15b. Read +1 MAC Valid, 그룹 마지막 Read +5 Result Load, +6 Output Write, 다음 Bias 초기화는 이전 결과 저장과 중첩, 그룹 전환 Read gap 1 cycle. 마지막 저장 후 Done. 이 시간·폭·수식은 화면에 반드시 넣을 정보가 아님.

## 배치 및 생략
- 개별 Counter 대신 Loop/Address Control 블록으로 묶기. 상세 FSM, delay flop, 주소 수식, 내부 필드 폭, 모든 Enable 이름, DMA/ARGMAX 제어, 외부 ISA/Instruction Controller 제외. 제어도이므로 기능적 출력 방향만 명확히.

## 최종 확인
- 공통 가이드에 맞는 최소한의 라벨, 실제 데이터 방향 및 저장/연산 경계인지 검토. 제작 참고의 정보를 모두 그림에 넣지 않는다.
