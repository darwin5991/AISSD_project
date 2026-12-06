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
