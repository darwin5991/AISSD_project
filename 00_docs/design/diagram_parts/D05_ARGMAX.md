# D05 — ARGMAX Datapath

**배치 및 레퍼런스:** 1-B-2; R01, R09(정보 밀도만)

## 그림에 포함
- 왼쪽 Word 32b → Byte Select → Candidate 8b. Candidate를 signed Comparator(>)와 Best Record의 값 입력으로 분기.
- Index 4b → Byte Select의 선택 입력(하위 2b 사용) 및 Best Record의 Index 입력.
- Best Record에는 `Max Value`와 `Best Index`가 저장됨. 두 레지스터를 한 개 D/Q 묶음으로 표현 가능하며, 레지스터 내부에는 이름만 적고 `"Register"` 텍스트와 비트 수는 생략(비트 폭 8b, 4b는 연결선 위에 표기).
- Max Value Q 8b → Comparator의 두 번째 입력으로 피드백. Best Index Q 4b → Prediction 4b.
- Comparator의 Update는 Best Record의 갱신 제어(점선)로 연결. 초기화는 생략하거나 짧은 Init 라벨만 표시.

## 제작 참고 (그림에 넣지 않아도 됨)
- SRAM의 synchronous read-data가 Word를 유지하며, 내부 별도 32b Word Register 없음. Index는 순차 증가하고 첫 비교에서 초기화, 이후 signed 값이 엄격히 클 때만 갱신(동점은 먼저 나온 Index 유지). Word당 최대 4개 Byte 비교, 설정된 Length에서 종료. FC3 유효 10개만 비교, Padding 제외. 제어 Counter/Word Read scheduling/Length/13 cycles는 실제 사실이지만 그림에 표시할 필요 없음.

## 배치 및 생략
- R09처럼 Byte Select–Compare–Best Record만으로 간단하게. 단 R09의 배선을 그대로 복제하지 않는다: Comparator 출력은 저장할 값이 아니라 Update 제어, Index는 signed 비교의 데이터 입력이 아님, Prediction을 Comparator에 피드백하지 않음. Max Value를 피드백하고 Candidate 및 Index를 실제 저장 입력으로 전달. Counter, FSM, 주소 생성, SRAM 내부, Sort/Softmax, 4개 Comparator 제외.

## 최종 확인
- 공통 가이드에 맞는 최소한의 라벨, 실제 데이터 방향 및 저장/연산 경계인지 검토. 제작 참고의 정보를 모두 그림에 넣지 않는다.
