# Figure 선택 및 검토표

> 이 표는 `f5c4421`까지의 기존 이미지 선택 기록이다. 이후 실제 BMEM 증빙 재캡처를 반영한 현재 구성과 미완료 사항은 재캡처 작업 기록 및 새 이미지 검토 모음을 기준으로 확인한다.

이 문서는 보고서 본문이 아닌 사용자 선택 기록이다. [선택 반영 MD](<FINAL_REPORT.md>)에는 선택한 구성만 표시한다. 1-A B, 1-B-1 B, 1-B-2 B, 1-B-3 A, 1-B-4 A를 반영했고, 나머지는 사용자 지시에 따라 기본 추천 A를 적용했다. 적절한 후보가 없는 3-D와 4-B-1은 비웠다.

미선택 후보는 전체 후보 비교본에 기존 A/B/C 구성 그대로 보존했다. 후보본에서 열린 A는 최초 추천 표시이며 현재 선택을 뜻하지 않는다. [전체 이미지 카탈로그](<FIGURE_IMAGE_CATALOG.md>)에는 본문 후보 밖의 이미지와 중복 파일 경로도 남아 있다. 원본 이미지 파일은 수정하거나 삭제하지 않았다.

같은 구성의 여러 패널은 함께 선택한 것이다. 선택 변경 시 Figure 번호와 A/B/C 또는 패널 번호를 지정하면 된다. 이번 선택은 이미지 수정·신규 제작·DOCX 변경 승인을 의미하지 않는다.

## 전체33칸 분류

분류는 이번에 선택한 구성을 기준으로 한 판단이다. 1-B-2는 B 선택으로 Accumulator & Postprocess가 빠져 있어 기존 이미지 수정 필요로 변경했다. 다른 미선택 후보까지 모두 그대로 쓸 수 있다는 뜻은 아니다. 여기서 신규 제작에는 기존 결과를 이용한 새 GUI 캡처도 포함하며, 이번에는 수행하지 않았다.

| 분류 | Figure 수 |
|---|---:|
| 그대로 사용 가능 | 3 |
| 기존 이미지 수정 필요 | 25 |
| 신규 이미지 제작 필요 | 5 |

**신규 필요** 중3-D와4-B-1은 적절한 기존 결과 이미지가 없어 비웠다. 4-B-2/4-B-3b/4-B-4에는 내용상 적절한 기존 report 후보를 임시로 두었지만, 원본 요구의 실제 GUI 화면은 확보되지 않았다. Terminal/재작성 표를 GUI라고 표기하지 않는다. 이번 작업에서는 새 캡처·그림·검증을 만들지 않았다.

| Figure 위치 | 분류 | 검토 후보 (이미지 ID) | 사용자 선택 | 수정·제작 이유와 방향 |
|---|---|---|---|---|
| 1-A 가속기 전체 구조 | 기존 이미지 수정 필요 | A: 확정 역할이 표시된 전체 구조 (I051); B: 이전 전체 연결도 — Tester/IC 제외·역할 표시 필요 (I147) | B · 개별 지정 | B를 선택했다. 외부 Tester/IC를 제외하고 학생별 담당 블록을 표시할 필요가 있다. 제어선과 데이터선의 구분, 교차 연결과 작은 글씨도 정리한다. |
| 1-B-1 Memory Wrapper | 기존 이미지 수정 필요 | A: Banking·Packing·Ping-pong 중심 (I052); B: 이전 Bank access / read MUX 중심 (I152) | B · 개별 지정 | B를 선택했다. Bank access와 read MUX는 보이지만 Banking/Packing 설명과 확정 본문의 대응을 보완하고, 양방향 데이터와 제어선을 구분해 표기·배치를 정리한다. |
| 1-B-2 Accumulator & Postprocess, ARGMAX | 기존 이미지 수정 필요 | A: 병렬·단일 Lane·ARGMAX의 세 패널 (I053, I054, I055); B: 이전 ARGMAX 간략안 — A의 ARGMAX보다 정보 부족 (I137) | B · 개별 지정 | B를 선택했다. 현재 이미지는 ARGMAX만 있어 이 칸이 요구하는 Accumulator & Postprocess가 빠져 있다. 해당 구조를 보완하고 ARGMAX의 signed 비교, 초기화·갱신 조건을 명확히 해야 한다. 미선택 A의 Accumulator 패널은 전체 후보본에 보존했다. |
| 1-B-3 MAC Array, DMA | 그대로 사용 가능 | A: 병렬 Array·상세 Lane·간략 DMA (I056, I151, I058); B: 간략 Lane·상세 DMA — 필요 패널 교체용 (I057, I148) | A · 개별 지정 | 병렬 Array와 단일 Lane의 Register/Adder Tree, DMA의 공통 LOAD/STORE 및 N+2 경로가 맞는다. B는 같은 내용을 다른 상세도로 설명하는 보완 후보이다. |
| 1-B-4 GEMM Controller 및 Top 제어 | 그대로 사용 가능 | A: 확정 본문의 설정·주소·지연 제어 (I059); B: 이전 FSM/Parameter Register 상세안 — 단순화 필요 (I149) | A · 개별 지정 | A에 설정 수락, 주소 Counter, R+1/R+5/R+6, 그룹 공백과 Done이 있다. footer의 Weight 15-bit는 주소 폭이며 데이터 폭이 아니다. B의 FSM 세부는 Notes의 제외 방침에 맞게 단순화가 필요하다. |
| 2-A Target AI 모델 | 그대로 사용 가능 | A: MNIST MLP 구조 (I060) | A · 기본 선택 | 784→512→128→10, ReLU2개, ARGMAX 및 유효10/물리12 출력이 본문과 일치한다. |
| 2-B-1 Weight/Bias 추출과 HEX | 기존 이미지 수정 필요 | A: Weight·Packing·Bias Terminal과 네 Bank/Bias HEX (I003, I002, I001, I006, I008, I010, I012, I004); B: 각 Bank의 다음 출력 행(row4~7) — 추가 확인용 (I005, I007, I009, I011) | A · 기본 선택 | 실제 FP32/FXP8×8, Packed Word와 네 Bank/Bias 편집기 화면이 있다. 큰 검은 여백을 줄이고 Word 대응·행 번호를 강조한다. 파일 목록 화면은 없으며 행렬/HEX 값은 편집하지 않는다. |
| 2-B-2 Input 추출과 HEX | 기존 이미지 수정 필요 | A: Input Terminal·시작 HEX·비영 구간 HEX (I013, I015, I014); B: 실제 ID0 입력 이미지 — 선택 부가 패널 (I129) | A · 기본 선택 | 정규화/F5/Packing 및 실제 dmem.hex가 있다. 첫8픽셀은0이므로 비영(非零) 구간도 함께 고를 수 있게 두었다. 검은 여백 축소·구간 표시·파일 목록 보완이 필요하다. |
| 2-B-3 Golden Output 추출과 HEX | 기존 이미지 수정 필요 | A: Golden Terminal과 FC1·FC2·FC3/ARGMAX HEX (I016, I018, I019, I017) | A · 기본 선택 | FC1/2 일부와 FC3 전체10개·ARGMAX를 표시한 Python Golden, 실제 golden.hex가 있다. 여백과 반복 구간을 줄이고 레이어 경계/파일 목록을 표시한다. RTL 비교 화면은 이 칸에 넣지 않는다. |
| 2-C 메모리 접근과 결과 회수 | 기존 이미지 수정 필요 | A: 주소 Map·DMA 적재/회수의 두 패널 (I061, I062) | A · 기본 선택 | Map과 DMA 양방향 접근은 적절하다. 현재 그림의 Layer-wise/Resident 설명 및 별도 SW 기록 같은 구현 상세는 Notes에서 제외하도록 했으므로 후속 편집 시 정리한다. 주소·단위는 유지한다. |
| 3-A-1 FC1 Input 전송 | 기존 이미지 수정 필요 | A: Input LOAD 시작·종료 확대 (I064, I063); B: Input LOAD 전체 구간 (I173) | A · 기본 선택 | 실제 Vivado WDB 캡처이다. 보고서 크기에 맞게 UI/검은 여백을 줄이고 read/write·Start/Done·지연의 대응 지점을 표시한다. 값/전이/시간축은 바꾸지 않는다. A는 시작/종료 확대, B는 전체 구간 보완이다. |
| 3-A-2 FC1 Weight 전송 | 기존 이미지 수정 필요 | A: W0 LOAD 시작·종료 확대 (I066, I065); B: 네 Weight Bank·Bias 전체 구간 (I174, I171) | A · 기본 선택 | 실제 Vivado WDB 캡처이다. 보고서 크기에 맞게 UI/검은 여백을 줄이고 read/write·Start/Done·지연의 대응 지점을 표시한다. 값/전이/시간축은 바꾸지 않는다. W0 시작/끝으로 같은 Word의 전송을 표시하고 필요하면 W0~W3/Bias 전체 구간을 보완한다. |
| 3-A-3 FC1 Computing | 기존 이미지 수정 필요 | A: GEMM 시작·종료 확대 (I067, I068); B: GEMM 전체 구간 (I172); C: 첫 Output 그룹 전환 (I069) | A · 기본 선택 | 실제 Vivado WDB 캡처이다. 보고서 크기에 맞게 UI/검은 여백을 줄이고 read/write·Start/Done·지연의 대응 지점을 표시한다. 값/전이/시간축은 바꾸지 않는다. Start와 End를 같은 Figure에 배치한다. 전체 구간/그룹 경계는 보완 선택이다. |
| 3-A-4 FC1 실제/Golden 비교 | 기존 이미지 수정 필요 | A: FC1 기존 비교 결과 Terminal (I020) | A · 기본 선택 | 기존 ID0 실행 로그/외부 DMEM 결과를 Python Terminal에서 다시 표시한 이미지이며 새 XSim 실행 화면은 아니다. 큰 검은 여백을 줄이고 원래 결과 출처가 유지되도록 정리한다. 첫8개와512개 전체 일치 요약이 있다. |
| 3-B-1 FC2 Input 재사용 | 기존 이미지 수정 필요 | A: B[0] 첫 저장 / 다음 레이어 첫 읽기 (I069, I070); B: FC1 마지막 저장 — 종료 시점 보완이며 같은 Word 비교용 아님 (I071) | A · 기본 선택 | A는 FC1 첫 Output Word의 B[0] write(0x00000000)와 FC2 첫 B[0] read를 잇는 후보이다. B의 이전 마지막 write는 B[0x7f]여서 FC2 첫 read와 같은 Word가 아니다. 주소·buf_sel·1-cycle 읽기 지연을 표시해야 하며 외부 재LOAD로 표현하면 안 된다. |
| 3-B-2 FC2 Weight 전송 | 기존 이미지 수정 필요 | A: W0 LOAD 시작·종료 확대 (I073, I072); B: 네 Weight Bank·Bias 전체 구간 (I178, I175) | A · 기본 선택 | 실제 Vivado WDB 캡처이다. 보고서 크기에 맞게 UI/검은 여백을 줄이고 read/write·Start/Done·지연의 대응 지점을 표시한다. 값/전이/시간축은 바꾸지 않는다. |
| 3-B-3 FC2 Computing | 기존 이미지 수정 필요 | A: GEMM 시작·종료 확대 (I070, I074); B: GEMM 전체 구간 (I176); C: 첫 Output 그룹 전환 (I177) | A · 기본 선택 | 실제 Vivado WDB 캡처이다. 보고서 크기에 맞게 UI/검은 여백을 줄이고 read/write·Start/Done·지연의 대응 지점을 표시한다. 값/전이/시간축은 바꾸지 않는다. |
| 3-B-4 FC2 실제/Golden 비교 | 기존 이미지 수정 필요 | A: FC2 기존 비교 결과 Terminal (I021) | A · 기본 선택 | 기존 ID0 실행 로그/외부 DMEM 결과를 Python Terminal에서 다시 표시한 이미지이며 새 XSim 실행 화면은 아니다. 큰 검은 여백을 줄이고 원래 결과 출처가 유지되도록 정리한다. 첫8개와128개 전체 일치 요약이 있다. |
| 3-C-1 FC3 Input 재사용 | 기존 이미지 수정 필요 | A: A[0] 첫 저장 / 다음 레이어 첫 읽기 (I177, I075); B: FC2 마지막 저장 — 종료 시점 보완이며 같은 Word 비교용 아님 (I076) | A · 기본 선택 | A는 FC2 첫 Output Word의 A[0] write(0x00003e17)와 FC3 첫 A[0] read를 잇는 후보이다. B는 A[0x1f]의 마지막 write이므로 같은 Word의 증명이 아니다. A의 주소/데이터가 표시되는 cycle은 sync read 지연을 고려해 연결한다. 외부 재LOAD로 표시하지 않는다. |
| 3-C-2 FC3 Weight 전송 | 기존 이미지 수정 필요 | A: W0 LOAD 시작·종료 확대 (I078, I077); B: 네 Weight Bank·Bias 전체 구간 (I182, I179) | A · 기본 선택 | 실제 Vivado WDB 캡처이다. 보고서 크기에 맞게 UI/검은 여백을 줄이고 read/write·Start/Done·지연의 대응 지점을 표시한다. 값/전이/시간축은 바꾸지 않는다. |
| 3-C-3 FC3 Computing | 기존 이미지 수정 필요 | A: GEMM 시작·종료 확대 (I075, I079); B: GEMM 전체 구간 (I180); C: 그룹 경계 확대 재캡처본 (I050) | A · 기본 선택 | 실제 Vivado WDB 캡처이다. 보고서 크기에 맞게 UI/검은 여백을 줄이고 read/write·Start/Done·지연의 대응 지점을 표시한다. 값/전이/시간축은 바꾸지 않는다. 그룹 경계 C는 기존 재캡처본이고 원래 evidence/gui 판과 확대 범위가 다르다. |
| 3-C-4 FC3 실제/Golden 비교·ARGMAX | 기존 이미지 수정 필요 | A: 전체10개·Padding·ARGMAX 기존 결과 (I080); B: 이전 간략 비교 화면 — 전체10개 미표시 (I022) | A · 기본 선택 | 기존 ID0 실행 로그/외부 DMEM 결과를 Python Terminal에서 다시 표시한 이미지이며 새 XSim 실행 화면은 아니다. 큰 검은 여백을 줄이고 원래 결과 출처가 유지되도록 정리한다. A는 유효10개+Padding2개+ARGMAX 및164/164 Word 요약이 있다. B는8개만 표시한 이전판이다. |
| 3-D MNIST Test Accuracy | 신규 이미지 제작 필요 | 없음 — 빈자리 | 빈자리 유지 | 동일10,000장 GPU FP32/FXP 및 RTL 결과 화면이 없다. ID0 한 장 비교나 과거1000장 결과를 전체 Accuracy로 대체하지 않고 빈자리로 유지한다. |
| 4-A-1 전체 Schematic | 기존 이미지 수정 필요 | A: 실제 routed Vivado 전체 화면 (I081); B: 같은 회로의 PDF export PNG (I082) | A · 기본 선택 | 실제 routed netlist 전체 연결이다. 회로가 조밀해 주요6개 블록 식별과 연결 강조/크롭이 필요하다. B는 동일 회로 PDF export의 여백이 큰 판이며 별도 구현 결과가 아니다. |
| 4-A-2 Memory Wrapper Schematic | 기존 이미지 수정 필요 | A: 전체 Bank·BMEM A 확대 (I084, I083); B: 전체 내부 PDF export (I086) | A · 기본 선택 | A는 전체 Bank와 BMG A/read_seen 확대, B는 전체 내부 export이다. 글씨·배선이 조밀하므로 Bank/선택 경로 중심으로 범위와 강조를 정리한다. 단순 포트 박스 context 단독은 내부 회로 증빙으로 부족하다. |
| 4-A-3 Accumulator/Postprocess·ARGMAX Schematic | 기존 이미지 수정 필요 | A: 병렬·단일 Lane·후처리·ARGMAX 실제 GUI (I088, I087, I089, I092); B: Accumulator와 ARGMAX 전체 내부 export (I091, I094); C: 단일 Lane PDF export 확대 (I167) | A · 기본 선택 | 두 담당 모듈을 모두 포함했다. 전체/단일 Lane/후처리/ARGMAX 중 패널을 고른 뒤 여백과 계층·연결 표시를 정리한다. 포트 박스만으로 대체하지 않는다. |
| 4-A-4 MAC Array·DMA Schematic | 기존 이미지 수정 필요 | A: MAC 전체·Product 확대·DMA 전체/valid 확대 (I096, I097, I102, I100); B: MAC 전체 내부·Lane 확대 교체용 (I099, I095) | A · 기본 선택 | MAC 전체와 곱셈/Register 확대, DMA 전체 내부와 valid FF 확대를 조합했다. DMA valid FF2개만으로 DMA 전체를 대표하지 않는다. 조밀한 배선·작은 글자와 필요 패널 수를 정리한다. |
| 4-A-5 GEMM Controller 및 Top Schematic | 기존 이미지 수정 필요 | A: Top·GEMM 전체 내부·State 확대 (I081, I105, I103) | A · 기본 선택 | Top 연결과 GEMM 전체 내부·State/비교기 일부를 함께 둔다. state FF 일부만 단독으로 제출하기에는 주소·제어 회로 범위가 부족하다. 담당 부분을 식별해 크롭/강조한다. |
| 4-B-1 Device Utilization Diagram | 신규 이미지 제작 필요 | 없음 — 빈자리 | 빈자리 유지 | 현재 설계의 실제 Device View 캡처가 없다. guide_28의 교수님 예시는 다른 설계이므로 넣지 않고 빈자리로 유지한다. |
| 4-B-2 Resource Usage / Design Runs | 신규 이미지 제작 필요 | A: 참고 후보: 실제 utilization report의 Logic·Memory Terminal (I023, I024); B: 참고 후보: 원본 utilization report 편집기 (I025); C: 참고 후보: Inferred/BMEM 비교 재작성 표 — GUI 아님 (I106) | A · 기본 선택 | 내용상 유용한 실제 report 재표시 후보는 삽입했다. 그러나 원본 양식이 지정한 완료된 Design Runs tab 화면은 non-project OOC 기록에 없다. 기존 이미지를 편집해 GUI 증빙으로 만들 수 없으며, 다음 단계에서 대체 허용 여부 또는 실제 GUI 캡처 확보가 필요하다. |
| 4-B-3a XDC Clock 설정 | 기존 이미지 수정 필요 | A: 실제 XDC 파일 편집기 (I027); B: 같은 XDC 내용의 Terminal 재표시 (I026) | A · 기본 선택 | 실제 XDC 파일의 create_clock -period 10.000이 보인다. 원문 편집기 후보를 우선하고 여백을 줄여 10ns=100MHz 조건과 대상 포트를 읽기 쉽게 한다. 제약을 변경하지 않는다. |
| 4-B-3b Design Timing Summary | 신규 이미지 제작 필요 | A: 참고 후보: 실제 report Timing·Clock Summary Terminal (I028); B: 참고 후보: 원본 Timing report 편집기 (I029); C: 참고 후보: 요약 재작성 표 — GUI 아님 (I107) | A · 기본 선택 | 기존0.470ns WNS/0.161ns WHS 요약과 원본 report 화면은 적절한 참고 후보이다. 교수님 예시와 같은 실제 Vivado Design Timing Summary GUI 캡처는 없으므로 새 캡처가 필요하다. 현재 양수 Slack을 Negative Slack 문제로 표시하지 않는다. |
| 4-B-4 Power Summary·Breakdown | 신규 이미지 제작 필요 | A: 참고 후보: 실제 report Summary·Breakdown Terminal (I030, I032); B: 참고 후보: 원본 Power report 편집기 (I031, I033); C: 참고 후보: Summary·Breakdown 재작성 표 — GUI 아님 (I108, I109) | A · 기본 선택 | 0.127W total/0.038W dynamic/0.089W static 및 breakdown의 report 후보는 있다. 원본 요구의 실제 Vivado Power GUI 화면은 없어 새 캡처가 필요하다. Vectorless estimate를 보드 측정 전력으로 표시하지 않는다. |

## 선택 후에도 보완할 부분

- FC2/FC3 Input: 이전 레이어의 **첫 Output 저장과 다음 첫 Input 읽기**를 A에 배치했다. 기존 `input_previous_write`는 마지막 주소를 보여주므로 같은 Word의 전후 비교로 연결하면 안 된다. FC3 후보 A에서는 `0x00003e17`의 재사용을 볼 수 있다. 표시 주소와 데이터 유효 시점에는1-cycle sync read 지연이 있다.
- 4-A의 `context` PDF 일부는 포트 박스만 있다. 확대된 실제 내부 회로와 함께 쓰는 경우 외에는 내부 설계 증빙으로 부족하다. `full_inside`는 실제 회로이나 작은 글씨/조밀한 선의 가독성 보정이 필요하다.
- 2-B/3번 Terminal은 기존 파일/로그의 재표시다. 특히 비교 화면을 새 XSim 실행이나 GPU 결과로 읽지 않는다. 3-C A는10개 유효 출력과2개 Padding을 모두 보여준다.
- 4-B의 `.rpt`/Terminal/요약 표는 실제 수치를 보존하지만 실제 Vivado 결과 GUI와는 다르다. 완료된 Design Runs 행의 대체 허용은 후속 결정 사항이다.
- 5-A Reuse/Roofline과5-C 개선 그림은 존재해도 원본에 Figure 칸이 없으므로 넣지 않았다. `guide_*`는 교수님 예시여서 실제 설계 결과로 넣지 않았다.

## 전체 이미지 조사 범위와 중복 처리

- `report_images/`: PNG149, SVG11, PDF13. `evidence/`: PNG79, PDF23. PNG228개를 decode하고 동일 픽셀 기준182종의 내용을 모두 시각 확인했다. SVG11개는XML와 같은 이름의 기존PNG를 확인했고, PDF36개36페이지는 별도 렌더로 모두 확인했다.
- 보존 기록에서 찾은 `99_build/final_project/`의 실제 검증/GUI 이미지29개도 추가 확인했다. 이 중 앞선 PNG와 같은 픽셀2개를 제외한27종을 확인했다. 이들 중 더 나은 본문 후보가 없어 main MD는 추적된 두 폴더의 경로만 참조한다. 이 추가 범위에는 과제/발표자료의 임시 렌더 `references/`는 포함하지 않는다.
- 동일 픽셀46개 중복 사본은 선택지로 반복하지 않았다. 대표 경로와 모든 중복 경로는 [전체 이미지 카탈로그](<FIGURE_IMAGE_CATALOG.md>)에 있다. 해상도나 crop이 다른 이전판은 픽셀 중복으로 처리하지 않고 별도 비교했다.
- 보고서 MD에 모두 넣으면 적절하지 않은 과제 예시·모음·이전판·파형 재구성은 카탈로그에 남겼다. 원본 파일을 삭제하거나 고치지 않았다.
- 검토용 축소 모음/기존PDF 렌더는 ignored `99_build/figure_review_20261207/`에만 있다. 보고서용 신규 Figure를 제작한 것이 아니며 이 파일들은 본문에 참조하지 않는다.

## 보존 및 검증

- 원래 본문·항목·번호·캡션은 삽입 block을 제거하면 **바이트 단위로 작업 전 MD와 같다**. 원래 Figure33곳에만 block을 추가했고 새로운 Figure 항목은 없다.
- 모든 MD 이미지 링크는 상대경로이고 실제 기존 파일을 가리킨다. `report_images/`와`evidence/` 및 추가 검토 이미지의SHA-256을 작업 전후 대조한다.
- 최초 공식 DOCX와 공지PDF를 읽기 전용으로 대조했다. 이전 단계 DOCX 및 원본 양식·Notes·RTL·TB·검증 스크립트·기존 이미지 변경은 없다.
- 문서/파일 검사 결과와 선택 목록은 Manifest에 보존한다. 새로운 시뮬레이션·합성·MNIST10,000장 검증은 실행하지 않았다.
- 최초 후보 배치 단계의 검사 결과는 639건 통과였다. 당시 이미지111개, 선택 그룹63개, 기본 펼침31개인 구성은 전체 후보 비교본에 보존했다. 현재 선택본의 검사 결과는 아래에 별도로 기록한다.
- 브랜치는 `final-report/restart-20261207`이다. 최초 후보 작업의 시작 커밋은 `ac38a9117b06cf361c6a86eff45afe5604293e92`, 이번 사용자 선택 반영의 시작 커밋은 `156a92cebd154700435d91f3e8b156960c7413d4`이다. Push하지 않는다.

## 이번 선택 반영 검증

- 선택 반영 검증 결과: 450건 통과. 원래 Figure33칸 중31칸에 선택한 이미지66개를 배치했고2칸은 비웠다. 본문·캡션, 전체 후보본의111개 이미지 참조, 원본 이미지 파일304개와 DOCX의 보존을 확인했다. 모든 선택 이미지의 상대경로와 Markdown 표시도 검사했다.
- 선택본에는 수정이 필요한 이미지도 사용자 선택대로 포함했다. 특히 1-B-2 B의 누락 사항은 위 표에 기록했으며 임의로 다른 패널을 추가하지 않았다.
