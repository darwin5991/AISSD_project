# 최종 발표 구상 — 6개 필수 항목 / 7분30초

- 실제 PPTX 제작 없음; 한국어 키워드·표·그림 초안
- 스타일: 제공 중간발표의 흰 배경, 작은 제목, 단일 그림/표 중심; 긴 문장·낭독 대본 없음
- 공지: 2026-12-08(화) / 12-10(목), 수업시간·교실, 화요일 우선; 발표 당일12:50까지 강의실PC, 파일명 `조번호.pptx`
- 팀 번호/이름/학번 최종 확인; 기본 발표6장, 총450초 (8분 이내)

| Slide | 제목 / 필수 공지 항목 | 핵심 키워드 (2–3) | 그림·표 | 구두 설명 포인트 (대본 아님) | 시간 |
|---|---|---|---|---|---:|
| 1 | 전체 아키텍처 / 설계 가정·Dataflow·PE·memory | 4×4 GEMV / broadcast·stationary / 7-bank BMEM | [전체](<../assets/report/evidence/01_architecture/architecture.png>), [Memory](<../assets/report/evidence/01_architecture/memory_detail.png>) | M1/K·N 범위, logical470428B vs physical109.5tiles, Tester 외부 | 95초 |
| 2 | 팀원별 역할 | MAC / Accumulator / Memory·통합 | 보고서6절 역할 표 (이름 공란 확인) | 3인 핵심IP + 본인 GEMM/DMA/ARGMAX/Top/Tester/SW검증, 사실 근거만 | 40초 |
| 3 | MNIST 연산 수행 과정 / data load·tiling | Layer-wise LOAD / A↔B / Golden compare | [실행순서](<../assets/diagrams/png/layerwise_schedule.png>), [FC3 파형](<../assets/report_figures/fc3_compute.png>), [결과](<../assets/report_figures/comparison.png>) | input1회, W4bank/Bias 재사용, output group G×input tile Q, FC3 10→12 padding, sample0만 기능검증 | 110초 |
| 4 | 설계 결과 / timing·resource·accuracy | 100MHz / WNS+0.470 / BRAM81.11% | 자원, Timing, Power | LUT3502/FF1179/DSP0, vectorless0.127W, GEMM25222/4134/105, Accuracy 빈칸 | 105초 |
| 5 | 장단점 | 높은 활용률 / memory capacity / blocking DMA | [Cycle partition](<../assets/report_figures/cycle_partition.png>), 강점·제약 2열 표 | FC1/2 99%대 MAC활용, FC3padding, SRAM재읽기·BRAM지배, 향후개선은 계획만 | 55초 |
| 6 | 설계 스케줄 및 어려움 극복 | 기존성공→BMEM / 파형근거 / 재현·기록 | [DESIGN_HISTORY](<../design/DESIGN_HISTORY.md>), M0–M8 gate timeline | 실제 실패와 수정, 외부Golden+sourcehash 동등성, GUI캡처잔여 명시 | 45초 |

## Slide4 Accuracy 자리

- **미측정 — 최종 별도 작업**

| FP32 | INT8 | RTL |
|---|---|---|
|  |  |  |

> terminal 이미지 자리: ____________________

- 이전 발표의 dataset Accuracy 수치 가져오지 않음; 1장 기능 일치와 구분

## 선택 자료 (기본 발표 제외)

- [Roofline](<../analysis/ROOFLINE_ANALYSIS.md>) / ISA 상세 / [향후 실험 계획](<../analysis/FUTURE_EXPERIMENT_PLAN.md>)
- 추가 operator·다른 모델·Convolution·Batch 실험 결과 없음
- 실제 GUI 이미지41종 확보: MAC product/BMEM + FC1~FC3 group/start/end 확대 사용
- 최종 제출 전 잔여 캡처: Device / Timing·Power / terminal / XDC
