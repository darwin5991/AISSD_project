# 최종 프로젝트 M0–M8 실행 계획

- 요청일: 2026-12-03 (Asia/Seoul)
- 기준: local main `acdec90f4b214bef255b9c19e2201db0ff3ee380`
- 작업 브랜치: `final-project/m0-m8-20261203`; main merge / push 금지
- 지시서: `D:/Data/AI-Workspace/CODEX_final_project_kit/CODEX_TASK.md`
- 원본 참고자료: 위 디렉터리의 `references/` 4개 파일, 읽기 전용
- 실행 환경: 기존 Conda `aissd`; Vivado/XSim 2025.2; xc7a100tcsg324-1; 100 MHz

| 단계 | 필수 결과 | 완료 검증 |
|---|---|---|
| M0 | 환경/참고자료/GUI 점검, 기존 1장 baseline | 외부 DMEM bit-exact 비교 |
| M1 | Accelerator core / ISA Tester 분리 | 기존 프로그램·출력·cycle 동등성 |
| M2 | layer-wise LOAD 옵션 및 원본/양자화/HEX 데이터 | 이전 RTL layer 출력 연결 |
| M3 | TB Golden 비교 | FC1 512, FC2 128, FC3 10+2 padding, ARGMAX |
| M4 | 실제 waveform/event 기반 cycle·메모리 분석 | 이론/실측 및 배타적 partition |
| M5 | 기존 inferred memory core OOC 구현 | synth/route/timing/resource/power/DCP |
| M6 | Block Memory Generator 전환 | 동일 기능·cycle 및 최종 구현 |
| M7 | 실제 데이터 기반 PNG/증빙/수동 캡처 안내 | 양식별 증빙 상태 및 경로 |
| M8 | 한국어 개괄식 보고서/발표/설계 이력 | 링크·수치·최종 Git 상태 점검 |

## 범위 및 충돌 결정

- 최신 사용자 요청 및 CODEX_TASK 우선: 현재 main에서 시작; AGENTS의 과거 pinned baseline에서 다시 시작하지 않음.
- 최신 요청 우선: MNIST test sample 0 (필요 시 1 추가)만; V5/V20/V100/V200 및 전체 Accuracy 실행 금지.
- 최신 요청 우선: IC/CSR/GPR/timer는 Tester로 이동; 종전 programmable_npu 합성 top 계약과 다른 최종 경계 명시.
- 정상 Golden만 사용; Golden 변조/실패 주입 금지.
- 기존 메모리의 기능 및 FPGA 구현 성공 이전 BMEM 전환 금지.
- 팀원 core 내부 연산 유지; 추가 operator/Batch/K tiling/DMA overlap 실험 금지.
- GUI 확보 불가 시 CLI 결과 및 정직한 report-derived figure, 정확한 수동 재현 안내.
- 실제 DOCX/PPTX 제작 없음. Accuracy에는 `미측정 — 최종 별도 작업`과 빈자리.
- 단계마다 검증 후 로컬 commit. 대용량 산출물은 ignored `99_build/final_project/` 및 `07_runs/npu/`에 보존.
