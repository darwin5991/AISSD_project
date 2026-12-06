# D12 — Memory Access Architecture

**배치 및 레퍼런스:** 2-C; R01, R07, R08

## 그림에 포함
- 최외곽 `TB` 모듈 박스를 추가하여 `External DMEM`, `Top Module`, `External Control` 전체를 감싸도록 구성한다.
- `TB` 내부: `External DMEM` ↔ `Top Module`(내부 `DMA` ↔ `Memory Wrapper` / 7 Banks: A, B, W0~W3, Bias). 공통 32b 데이터, LOAD/STORE 방향이 보이게 표시. `External Control` → `Top Module` 내부 `DMA`는 짧은 제어 점선으로 연결.
- `TB` 외부에서 `dmem.hex`가 들어오는 요소는 제외하고 `External DMEM`만 표시한다.

## 제작 참고 (그림에 넣지 않아도 됨)
- 외부 DMEM만 파일로 초기화(단 그림에는 `dmem.hex` 입력을 표시하지 않음). DMA는 7 Bank 모두 읽기/쓰기 가능. A/B에 저장된 출력은 STORE로 외부 Result 영역에 회수. 레이어별 결과 회수는 검증용이며 중간 Activation 외부 전송은 일반 추론 필수 아님. 외부 설정은 src/dst/len/direction/start, 완료 Done. Golden 비교는 외부 검증 경로이며 필요할 경우에만 별도 작게 표현.

## 배치 및 생략
- 가속기 경계 이름은 `Accelerator` 대신 `Top Module`로 표기하고, 최외곽 `TB` 모듈 경계 내부에 `External DMEM`, `Top Module`, `External Control`을 균형 있게 배치한다. `TB` 외부 `dmem.hex` 입력 요소는 제외. 주소 숫자는 D11, DMA 내부는 D08에서 설명하므로 반복하지 않음. Tester/IC, ISA, 별도 외부 DRAM protocol, 모든 제어 신호, Resident/Layer-wise 일정표 제외. 내부 SRAM 직접 초기화, DMEM→SRAM DMA 우회, A LOAD 전용/B STORE 전용 표현 금지.

## 최종 확인
- 공통 가이드에 맞는 최소한의 라벨, 실제 데이터 방향 및 저장/연산 경계인지 검토. 제작 참고의 정보를 모두 그림에 넣지 않는다.
