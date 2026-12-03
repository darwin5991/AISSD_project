# 설계 이력 / 근거가 있는 어려움과 해결

| 날짜 | 실제 근거 | 확인된 내용 |
|---|---|---|
| 2026-11-10 | `00_docs/mac_input_pipeline.md` | MAC input register 추가 계약, R→R+6 및 group bubble 기록; 당시 완료 여부는 원본 문서 범위 그대로 |
| 2026-11-25 | `5cf0429`, `0a94cce`, `4384cc2` Git history | 종전 programmable NPU route / power / final evidence 작업; 이번 최종 수치와 구분 |
| 2026-11-26 | `47b3fa8`, `8dbe978`, `49cbc12`, `a0bb962`, main `acdec90` | 이전 성능·추가 검증·발표자료 보존; 과거 Accuracy는 이번 최종값으로 사용하지 않음 |
| 2026-12-03 | `01dbc7e` | main acdec90에서 별도 branch, 실행·재개 계획, 최신 범위 충돌 결정 |
| 2026-12-03 | `028b745` M0 | 4개 원본 참고자료, sample0 baseline653값, smoke77words PASS |
| 2026-12-03 | `734bd5c` M1 | core/Tester 분리, 기존 arithmetic·memory 로직 보존, 출력/timer 계약 동등 |
| 2026-12-03 | `9dc8737` M2 | layer-wise LOAD / W·Bias SRAM재사용 / 원본·양자화·HEX 추출 |
| 2026-12-03 | `3aa3cbd` M3 | external DMEM Golden TB 비교 / control trace / XSim WDB·WCFG·VCD |
| 2026-12-03 | `ae40afb` M4 | read/bias/valid/write event counts, 1+GQ+(G−1)+6, residual0 |
| 2026-12-03 | `a553943` M5 | inferred 먼저 route 성공, WNS0.396/WHS0.122, 정상 anchor 보존 |
| 2026-12-03 | `52edf1a` M6 | BMG 전환,60memory checks+77smoke words, 두 schedule 기능·cycle 일치, route0.470/0.161 |
| 2026-12-03 | `82df686` M7 | 실제 GUI schematic export / report·event PNG / manual capture guide |
| 2026-12-03 | `e93cd417` M8 | 보고서/발표/결과/이력, source·artifact hash와 link 검토, main merge/push 없음 |

## 실제 문제 및 해결 근거

- M3 compile: SV 예약어 `matches` → `match_count`; compile log 보존, 정상 재실행.
- M3 instrumentation 주소: ARGMAX163번째 word index, 잘못된162 표시 수정; 독립 Python 기대값 변경 없음.
- M6 IP directory: create_ip target dir 미존재 → mkdir / 새 bmem_ip_v2; 실패 경로 보존.
- Cycle 설명: 가설 `bias마다 bubble` → 실제 bias G회 vs read gap G−1회, first bias는 stall 아님; waveform 근거.
- GUI: preflight 빈 project export 실패 → routed DCP PDF export → 후속 Windows PrintWindow로 실제 schematic12종·파형29종 캡처 성공. 기존 대체 그림은 별도 유지.
- Raw report packaging: 도구 출력의 trailing spaces/CRLF 때문에 초기 diff --check 지적. raw bytes 보존용 `.gitattributes` 적용; tool report에만 whitespace 예외, source는 CRLF 인식. RTL 의미/시험 기준 변경 없음.
- 이력 근거 없는 일정·고생담·팀원 이름별 기여도 추정 없음.
