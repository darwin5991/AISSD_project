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
