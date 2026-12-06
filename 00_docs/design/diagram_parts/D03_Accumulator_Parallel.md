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
