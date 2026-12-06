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
