# D08 — DMA Architecture

**배치 및 레퍼런스:** 1-B-3; R01, R06, R08

## 그림에 포함
- External DMEM ↔ DMA(외곽 경계) ↔ Internal SRAM Interface 구조. 아래 세 가지 핵심 동작이 명확히 드러나도록 최대한 단순하게 표현한다.
- **상단 — 주소 생성부(권장 배치):**
  - `src`, `dst`, `len`을 저장하는 레지스터(내부에는 이름만 표기하고 `"Register"` 텍스트와 비트 수는 생략)와 이를 기반으로 주소를 생성하는 `Address Generation` 블록.
  - `LOAD / STORE` 설정 신호에 따라 DMEM 주소와 SRAM 주소의 Source(Read)/Destination(Write) 역할이 서로 바뀌는 구조가 드러나도록 연결.
- **하단 — 데이터 전달 경로(권장 배치):**
  - External DMEM과 Internal SRAM의 Data Port가 연결되어 있으며, 그 사이에 32-bit `Data`(또는 `Write Data`) 레지스터가 존재하는 단일 경로.
  - 데이터 경로는 양방향 화살표 또는 방향 표시 없는 연결선으로 표현하며, 비트 폭 `32b`는 레지스터 내부가 아닌 연결선 위에 표기.
  - `LOAD / STORE` 설정에 따라 Source와 Destination이 전환되어(LOAD: DMEM→SRAM, STORE: SRAM→DMEM) 동일 데이터 경로를 재사용함이 이해되도록 표시.

## 제작 참고 (그림에 넣지 않아도 됨)
- 실제 DMA는 Source/Destination Cursor를 읽기 요청마다 +4 증가시키고 남은 Word 수를 감소시킨다. Destination Cursor는 Response Address Register에 먼저 보존한 뒤 다음 cycle에 Write Address Register와 Write Data Register를 함께 저장한다(Read Request R → Capture R+1 → Write R+2). 방향 설정(LOAD/STORE)으로 같은 32b 경로를 양방향 전송에 재사용하며, 마지막 Write 이후 Done을 출력한다. 주소와 Length는 Byte 단위다. 이 정보는 실제 구현과 모순되는 연결을 피하기 위한 배경지식이며, 도식에는 그리지 않는다.

## 배치 및 생략
- 주소 생성부는 상단, 데이터 전달 경로는 하단에 배치하고 좌우 여백과 밀도의 균형을 맞춘다. 세부 MUX(Read Data MUX 등), 주소 지연 Register(Response/Write Address Register), FSM, 개별 +4 회로, Counter, Valid 신호, AXI, Burst, FIFO, 성능 수치는 동작 이해에 필수적이지 않으므로 생략한다. 단, 실제 구현과 모순되는 가상의 데이터/주소 연결이나 존재하지 않는 저장 단계는 만들지 않는다.

## 최종 확인
- 공통 가이드에 맞는 최소한의 라벨, `src/dst/len` 기반 주소 생성, 32-bit Data 레지스터 중심의 양방향 데이터 경로, `LOAD / STORE`에 따른 Source/Destination 전환이 간결하고 모순 없이 드러나는지 검토. 제작 참고의 정보를 모두 그림에 넣지 않는다.
