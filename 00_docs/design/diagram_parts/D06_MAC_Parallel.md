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
