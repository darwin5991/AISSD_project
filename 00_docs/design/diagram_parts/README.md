# Diagram Design Package — v3

## 사용법
- `DIAGRAM_DESIGN_SPECIFICATIONS.md`는 공통 규칙, 제작 목록, D01~D12의 상세 명세와 레퍼런스 이미지 링크를 합친 통합 Markdown이다. ZIP 전체를 풀면 상대경로 이미지도 표시된다.
- 한 장을 제작할 때는 `DIAGRAM_GUIDELINES.md` + 해당 `Specifications/` 명세 + `References/`의 R01 및 해당 보조 이미지만 전달하면 된다. 원격 저장소 접근 불필요.
- `그림에 포함`만 그리며 `제작 참고`는 기술 오류 방지용이다. 후자는 반드시 모두 표기할 필요가 없다.
- 레퍼런스 우선순위: 교수님 p.15 → ViT_X의 표현 방식 → ARGMAX 이미지의 정보 밀도(디자인 아님).

## 변경사항
- 제어·Counter·주소 bit slicing·FSM 등의 표시 의무를 줄이고 실제 데이터 경로 중심으로 개별 명세를 정리했다.
- D05는 Word Register를 추가하지 않고 Candidate/Index 저장, Max Value 피드백, Update 제어를 정확히 구분했다.
- D08/D09는 주소/반복/타이밍을 기능 블록으로 묶되 실제 구현의 기술 정보는 보존했다.
- D11 주소값 및 나머지 핵심 수치와 12개 제작 대상은 유지했다. D03의 세부 회로 반복은 제거할 수 있다.
- 공통 시각 규칙 보강: 외곽 모듈·내부 하위 모듈 경계 박스 명시, 레지스터 내부에 이름만 직접 표기(`"Register"` 라벨 생략), 블록 내부 비트 수 제외 및 연결선 위 비트 폭 표기, 좌우 밀도 및 블록 크기 균형 유지.
- 개별 명세 반영: D02 32b Word Packing 예시 제외, D04 `ReLU En` 제어 점선 추가, D06 각 Lane 내부 간략 블록·레지스터(Multiplier, Product, Adder Tree, PSUM) 시각화, D07 `Input` 라벨 단순화(`Shared` 제거)·`Sign Extend` 블록 명시·Adder Tree 축소 균형, D08 단일 양방향 데이터 경로 및 `LOAD / STORE` 역할 전환 주소 경로 단순화, D11 전체 단일 칸 레이아웃 통일·FC Offset 생략·`Weight W0~W3` 실선 외곽+점선 내부 경계 묶음, D12 최외곽 `TB` 추가·`Top Module` 명칭 변경·`dmem.hex` 제외.

- v3 변경: D01에 Top 외부 입출력 인터페이스(Clock/Reset, Control/Configuration Input, External DMEM Interface, Done/Status/Prediction Output) 및 내부 모듈 연결 명시(Tester/IC 제외), D08을 `src/dst/len` 기반 상단 주소 생성 + 하단 32b 양방향 Data 레지스터 경로 + `LOAD/STORE` 전환 구조로 단순화, D09에 Configuration·Input Word/Output Group Counter·Address Generation(Input/Weight/Bias/Output)·Control Signal Generation(Read/Write, MAC Valid, Bias 초기화, Result 저장, Output 저장, Done)의 구체적 내부 제어 구조를 반영했다.

기술 기준: 기존 v1에서 최종 보고서 브랜치 `final-report/restart-20261207`, 커밋 `f5c4421240326ae388466fc0c7e48daebaf58563`의 RTL 및 Notes를 대조하여 정리한 내용을 사용한다. 이번 변경은 명세 문서 수정 및 v3 패키지 정리이며, RTL 재검증/신규 그림 생성은 하지 않았다. 색상 HEX 및 해상도는 기존 제작 제안이며 필수 과제 규격은 아니다.
