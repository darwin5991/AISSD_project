# D11 — Memory Map

**배치 및 레퍼런스:** 2-C; R01, R07(배치 참고). 1장 검증 환경의 주소 Map. 아래 수치는 기존 보고서 Notes의 값이며 임의 변경 금지.

## 그림에 포함
- External DMEM과 Internal SRAM의 두 세로 열, 각 영역 이름 및 Base Address를 전체 영역 단일 칸 레이아웃으로 통일하여 표시. 각 FC Layer별 상세 Offset 수치는 생략한다.
- `Weight W0~W3`는 하나의 실선 외곽 박스로 묶고, 내부 경계(`W0`/`W1`/`W2`/`W3` 사이)만 점선으로 구분하여 한 묶음임을 표시한다. External DMEM에서도 `Weight W0~W3`와 나머지 영역 사이, 그리고 `Result` 영역 앞에 빈 간격을 두어 Internal SRAM과 균형 있게 구분한다.
- 주소가 핵심이므로 14개 Base Address 숫자는 정확히 표시하되, 용량/깊이는 가독성에 따라 간결하게 병기하거나 생략할 수 있다.

## 제작 참고 (주소와 용량 데이터)

## 외부 DMEM (Byte Address)
낮은 주소에서 높은 주소 순서로 7개 영역을 세로 배열한다. 실제 용량에 비례하지 않는 주소 Map.

| Region | Base Address | Size |
|---|---|---|
| Weight W0 | 0x10000000 | 117,120 B |
| Weight W1 | 0x1001C980 | 117,120 B |
| Weight W2 | 0x10039300 | 117,120 B |
| Weight W3 | 0x10055C80 | 117,120 B |
| Bias | 0x10072600 | 652 B |
| Input | 0x1007288C | 784 B |
| Result | 0x10072B9C | 656 B |

- W0~W3 각 영역의 FC1/FC2/FC3 Byte Offset: 0x00000 / 0x18800 / 0x1C800. 네 Bank 동일 (그림에는 생략).
- Bias 영역의 FC1/FC2/FC3 Offset: 0x000 / 0x200 / 0x280 (그림에는 생략).
- Result 영역의 FC1/FC2/FC3/ARGMAX Offset: 0 / 512 / 640 / 652 B. 마지막은 32b Word 하나 (그림에는 생략).

## 내부 SRAM (Byte Address)
| Bank | Base Address | Word Depth (32b) |
|---|---|---:|
| A | 0x80000000 | 196 |
| B | 0x80020000 | 128 |
| W0 | 0x80040000 | 29,280 |
| W1 | 0x80060000 | 29,280 |
| W2 | 0x80080000 | 29,280 |
| W3 | 0x800A0000 | 29,280 |
| Bias | 0x800C0000 | 163 |

## 배치 및 생략
- 외부 DMEM과 내부 SRAM을 좌우 두 열로 균형 있게 배치하고 주소 라벨을 명확하게 표시. `Weight W0`, `Bias`, `Result`만 좌우 두 칸으로 분할하지 않고 전체 영역을 단일 칸 레이아웃으로 통일한다. 각 FC Layer별 상세 Offset 수치는 생략하고, `Weight W0~W3`는 실선 외곽 박스로 묶어 내부만 점선으로 구분한다. Base Address는 생략하지 않는다. 작은 `Not to scale` 라벨 허용.
- 내부 SRAM 주소 슬롯 간격 0x20000이 실제 Bank 용량이라는 오해를 만들지 않는다. 내부 Result 전용 Bank를 추가하지 않는다(Output은 A/B). 외부 Result 영역은 검증용 결과 회수 공간.
- DMA의 회로 상세, 주소 계산식, ISA/IMEM, 모델 학습 관련 영역, 가상 주소 범위 끝값, FC Layer별 Offset 수치 생략. 주소와 물리 SRAM 깊이를 정확히 구분.
- 검토: 외부·내부 Base Address 14개가 모두 정확한가? 전체 영역이 단일 칸으로 통일되고 FC Offset이 생략되었는가? Weight W0~W3가 실선 외곽 + 내부 점선 경계로 묶였는가? Output은 내부 A/B에 저장되는가?
