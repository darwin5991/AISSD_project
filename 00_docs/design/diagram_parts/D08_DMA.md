# D08 — DMA Architecture

**배치 및 레퍼런스:** 1-B-3; R01, R06, R08

## 그림에 포함
- External DMEM ↔ DMA(외곽 경계) ↔ Internal SRAM Interface. 공통 32b 단일 양방향 데이터 경로.
- Read Data MUX와 분리된 단방향 배선 대신, `LOAD / STORE` 신호에 따라 방향만 전환되는 단일 양방향 데이터 경로(`External DMEM ↔ Write Data ↔ Internal SRAM`)로 단순화(양방향 화살표 사용 또는 방향 표시 생략).
- 주소 경로는 `Src / Dst / Len`을 저장해 `Address Generation`에서 주소를 생성하고, `LOAD / STORE` 신호에 따라 DMEM 주소와 SRAM 주소의 Read/Write 역할이 전환되는 구조로 간결하게 표현.
- 레지스터 내부에는 이름(`Write Data`, `Src / Dst / Len` 등)만 직접 표기하고 `"Register"` 라벨과 내부 비트 수는 생략하며, 비트 폭은 연결선 위에 표기.

## 제작 참고 (그림에 넣지 않아도 됨)
- 실제 DMA는 Source/Destination Cursor를 읽기 요청마다 +4 증가, 남은 Word 수 감소. Destination Cursor는 Response Address Register에 먼저 보존; 다음 cycle에 Write Address Register와 Write Data Register를 함께 저장. Read Request R → Capture R+1 → Write R+2. 방향 설정으로 같은 경로를 LOAD/STORE에 재사용. 마지막 Write 이후 Done. 주소와 Length는 Byte 단위. 이 정보는 세부 구현 정확성을 위한 것으로 Cursor별 배선/Remaining Counter/상태/Valid를 모두 그릴 필요 없음.

## 배치 및 생략
- 두 메모리 사이에 단일 양방향 데이터 경로, 아래 또는 위에 주소 경로를 좌우 균형 있게 배치. Read Data MUX 및 분리된 LOAD/STORE 단방향 데이터 루프는 그리지 않는다. 주소 경로에서도 `LOAD / STORE`에 따른 Read/Write 역할 전환만 간결하게 표시하며, 주소 저장을 단순화할 때 추가 지연이나 데이터와 주소가 다른 요청에서 온다는 인상을 주지 않는다. FSM, +4 회로 개별 표시, Counter, AXI, Burst, FIFO, 성능 수치 제외.

## 최종 확인
- 공통 가이드에 맞는 최소한의 라벨, 실제 데이터 방향 및 저장/연산 경계인지 검토. 제작 참고의 정보를 모두 그림에 넣지 않는다.
