# Reference Index

원본 PDF에서 실제 페이지를 렌더링한 참고 이미지 및 사용자가 올린 ARGMAX 원본을 수록한다. 이 파일들은 제작할 MLP 그림이 아니라 참조용이다. PDF 페이지는 파일 내 1-based 페이지 번호이며 교수님 슬라이드는 총 62쪽 표기 중 제공본 39쪽이다.

| ID | 출처 | 적용 기준 | 가져오지 않을 내용 |
|---|---|---|---|
| R01 | 교수님 공지 p.15 | **최우선**. 포트·회로 기호·비트 폭·전체 및 IP별 내부 구조 | 예시 행렬 연산의 실제 구성, 강조용 박스 |
| R02 | ViT_X p.4 | 모델 흐름을 간단히 연결하는 방식 | DeiT 모델, 색 분류 |
| R03 | ViT_X p.9 | 주요 모듈의 배치, 공유 데이터 경로 | ViT의 Descriptor/DDR/Softmax 등 |
| R04 | ViT_X p.22 | 반복 Array 및 대표 연산 단위 표현 | 8×8, Skew, systolic 연결 |
| R05 | ViT_X p.23 | 전체→대표 내부 상세 및 연산 기호 | Shadow Register, DSP cascade, ViT의 색 |
| R06 | ViT_X p.25 | 데이터 경로와 필요한 제어의 분리 | Weight Loader의 실제 구조/개별 Counter |
| R07 | ViT_X p.45 | Top 경계와 모듈 연결 | RISC-V/Host/AXI |
| R08 | ViT_X p.46 | 메모리 전달 경로를 기능 블록으로 묶는 방식 | DDR/AXI/MIG 및 실제 폭 |
| R09 | 사용자 ARGMAX 이미지 | **정보 밀도만**. Byte Select–Compare–Best Record | 디자인, 제목 및 잘못된/모호한 배선 |

R09의 비교기는 Candidate와 Max Value를 비교해야 한다. Update는 저장 제어이며 D 입력 데이터가 아니다. Index는 선택/저장용, Prediction은 Best Index의 출력이다. 이 관계는 D05 명세를 따른다.

원본 PDF는 `Sources/`에 함께 보존한다. 참고 이미지는 페이지 전체를 그대로 렌더링한 것으로, 필요할 때 해당 그림 영역만 참고한다. 색상/기호/글꼴은 공통 가이드의 규칙을 적용한다.
