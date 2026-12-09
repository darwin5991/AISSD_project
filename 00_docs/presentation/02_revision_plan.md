# 최종 발표자료 수정 내역

- **전체 구성**: 기존 17장 → **18장** (원본 Slide 10을 **Slide 10 / 11** 2장으로 분리, 이후 페이지 번호 +1)
- **변경 없는 슬라이드 (10장)**: `1, 2, 5, 6, 7, 9`, `14 (Q&A)`, `15~17 (Appendix 3장)` *(페이지 번호만 반영)*

---

## 슬라이드별 수정 내역

| 최종 Slide *(원본)* | 구분 | 변경 전 → 변경 후 | 수정 파일 |
|---:|---|---|---|
| **3** *(3)* | 수정 | • 도식 박스 3: `RTL (XSim)` → **`RTL simulation`**<br>• 캡션 `(a)`: `(XSim)` → **`(Vivado)`** | `final_replica.html`<br>`fig_results.svg` |
| **4** *(4)* | 수정 | • 2번째 불릿에서 ISA 제거: `Control : external control signals configure and start DMA, GEMM Controller and ARGMAX`<br>• 다이어그램: `ISA Controller` 제거 → `IMEM` 아래 단일 **`Control Interface`** 박스(`owner · DMA / Compute · ARGMAX`)로 단순화, `Tester` 쪽 `(홍동의)` 라벨 상단 정렬 | `final_replica.html`<br>`fig_arch.svg` |
| **8** *(8)* | 수정 | • 좌측 다이어그램 단순화: **`Loop Counters`**(`i : 0 … Q` inner → `i = Q` → `g : 0 … G−1` outer) → **`Address Gen`**(`Input / Weight / Bias` 주소식 통합) + **`Pipeline Delay (5 / 6 clk)`**(6칸 FF 1박스로 압축), 우측 SRAM·Acc 유지<br>• 캡션 `(a)`: `Counters i, g and address generation` → **`Loop counters, address generation and pipeline delay`**<br>• 표 `(c)` 위 수식 1줄 추가 (`Ideal clk = KN / 16 · Actual clk = GQ + G + 6`), 표에 **`Ideal clk`** 열(`25,088 / 4,096 / 80 / 29,264`) 추가 및 `Actual clk` 헤더 통일 | `final_replica.html`<br>`fig_gemm.svg` |
| **10** *(신규)* | **신규** | • 원본 Slide 10에서 **Top 제어 인터페이스** 분리 신설 (`Top Interface : Configurable Control`)<br>• 불릿: 파라미터와 `start`의 동일 클럭 엣지 병렬 래치, 파라미터 변경으로 동일 코어에서 FC1–FC3 실행<br>• 좌측: 병렬 입력 4그룹(`owner / DMA / Compute / ARGMAX`) → `Accelerator Top` 구조도 신설 / 우측: 기존 레이어별 설정표 배치 | `final_replica.html`<br>`fig_top_block.svg` |
| **11** *(10)* | 수정 | • 제목 유지 (`Programmable Control : DMA and ISA`), 불릿 3줄 구성: `Tester ISA`(자동화·10,000장 검증), `LOAD`(DMA `N + 2` clk), `EXEC`(CSR 값으로 1개 레이어 실행)<br>• 어셈블리 좌측 중괄호 라벨: `MAC Array` → **`Compute`**<br>• 우측 상단에 1줄 연결 바(`SETADDR/SETI → LOAD/EXEC → Accelerator Top`) 추가, 하단 기존 `im2col` 유지 | `final_replica.html`<br>`fig_isa.svg`<br>`fig_isa_flowbar.svg` |
| **12** *(11)* | 수정 | • Pros 3: `CSR values` → **`control parameters`**<br>• Cons 3: 100 MHz 대역폭 격차 추가 **`(external 0.4 GB/s vs internal 2.0 GB/s)`** | `final_replica.html` |
| **13** *(12)* | 수정 | • Gantt 차트 재구성: `Final presentation` 제거, 8행(`11/2 ~ 11/30`) 축소 및 막대 영역 중앙 정렬<br>• 하단 2행 명칭·기간 정리: **`Implementation & timing closure`**(`11/19~11/26`), **`Final verification`**(`11/26~11/30`) | `final_replica.html`<br>`fig_gantt.svg` |
| **18** *(17)* | 수정 | • 제목: `Implementation : Timing and Utilization` → **`Appendix : Implementation`** | `final_replica.html` |
