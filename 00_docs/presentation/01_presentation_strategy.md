# 최종 발표 전략 및 구성 개요 (2단계 확정안)

> **문서 목적**: 3단계(슬라이드별 세부 설계서) 및 4단계(최종 PPTX 제작)에 앞서, 최종 발표의 **전체 스토리 흐름, 평가 기준별 우선순위, 포함/제외 기준, 5개 정보 채널 배치 원칙, 기준 수치**를 확정하는 상위 기획 문서입니다.

---

## 1. 제약 조건 및 평가 기준 대응 전략

### 1-1. 발표 운영 제약
* **발표 시간**: **8분 이내 엄수** (목표 **7분 15초 ~ 7분 30초**, 30~45초 안전 마진 확보)
* **Q&A**: 팀당 총 20분 배정 → 발표 이후 약 10~12분 Q&A 진행 (깊은 기술 디테일은 부록으로 분리해 방어)
* **발표 방식**: **대본 읽기 금지** → 슬라이드를 긴 문장이 아닌 **시각적 큐카드(핵심 도식 + 키워드 + 큰 숫자)**로 구성해, 발표자가 화면만 보고 자연스럽게 설명할 수 있도록 설계

### 1-2. 평가 기준(100점)별 핵심 공략 포인트
| 평가 항목 | 배점 | 우리 팀(3조) 핵심 어필 포인트 |
|---|---:|---|
| **설계 난이도** | 25 | **4단위 유기적 정합**(4×4 PE · 4 Weight Banks · 4 Output Lanes · 32b Packing), 3단 MAC + Result Reg 분리 중첩 파이프라인, **Datapath/Control 완전 분리** 기반 단일 재구성 GEMV 코어, 독립 ARGMAX, 외부 파라미터 검증용 ISA 테스트 환경 |
| **설계 완성도** | 25 | **MNIST 10,000장 전체 RTL 99.29%** (FP32 대비 −0.03%p, Python FXP8 100% 일치), **100 MHz OOC Post-Route 위반 0건**, 실측 사이클 수식 `1+GQ+(G−1)+6` 오차 0 증명, FC1·FC2 유효 MAC 활용률 **99%+** |
| **팀원별 역할 분배** | 20 | Top 블록 다이어그램([D01_Accelerator.png](file:///d:/Data/Local/Desktop/programing/AISSD/project/00_docs/assets/diagrams/png/D01_Accelerator.png))에 전원 담당 블록 명시 + 세부 모듈 설명마다 담당자 표기 (전원이 독립 RTL IP 설계·통합) |
| **구두 발표 & 자료 퀄리티** | 20 | 두괄식(차별점·결과 선제시) → 점진적 줌인 구조, 중복 제거, 5개 채널 분리로 깔끔한 화면, 직관적 RTL 코드 스니펫(Postprocess 6줄 등) 및 실제 터미널 검증 화면 활용 |
| **발표 시간 준수** | 10 | 섹션별 엄격한 시간 예산 관리(합계 7:20), 세부 표·전력·자원 수치는 Slide-only로 처리해 구두 발화 시간 절약 |

---

## 2. 핵심 서사 원칙: “두괄식(차별점 선제시) → 점진적 줌인”

1. **공통 내용 최소화**: 9개 팀 모두가 동일한 MNIST MLP(`784→512→128→10`) 가속기를 발표하므로, MNIST/MLP/ReLU 일반 설명과 과제 공통 요구사항(예: BMG IP 사용 자체)은 생략하거나 1줄 전제로만 처리합니다.
2. **오프닝에서 타 조와의 설계 좌표 차이를 즉각 각인**:
   * 다른 조(예: 1×16 / 16×1 PE, 다른 Dataflow, 다른 주파수 등)와 비교했을 때 우리 팀의 설계 좌표가 무엇인지 **첫 30~40초 안에 직관적으로 제시**합니다.
   * **오프닝 핵심 좌표**:
     * **PE Array**: `4 × 4 PE` (16 MAC/cycle — 입력 4 × 출력 4 균형 병렬화)
     * **Dataflow**: `Output Stationary` (32-bit Partial Sum을 Register에 고정)
     * **데이터·메모리**: `INT8 Fixed-Point · 32-bit Word Packing 통일`, `7-Bank On-chip SRAM (전 모델 상주 · A/B Ping-pong)`
     * **제어·주파수**: `단일 재구성 GEMV 코어 (제어/연산 분리)` · `100 MHz` *(통과 여부 강조 없이 동작 주파수 스펙만 제시)*
     * **대표 결과**: `MNIST 10,000장 RTL 99.29% (−0.03%p)` · `FC1·FC2 유효 MAC 활용률 99%+`
3. **본론의 주인공은 오직 “가속기 코어”**:
   * 중간발표 대비 “경량화” 프레이밍은 **완전 제외**합니다.
   * 외부 검증 환경(ISA Tester)은 **Top 모듈 & Control Unit의 Configurable 제어 포트를 먼저 설명한 직후**, *“이 제어 포트를 구동해 10,000장 검증과 실행 순서 변경을 자동화한 외부 테스트 환경”*으로 담백하고 가볍게 연결합니다. (AI로 보조 설계한 CPU/어셈블리 내부는 깊이 다루지 않음)
4. **“구현 수치”보다 “실제 추론 결과 및 성능 정량 분석” 우선**:
   * 설계 결과 구간에서 **실제 추론 결과(FP32 / Python FXP8 / RTL 10,000장 터미널 출력 비교)**와 **사이클·대역폭 정량 분석**을 먼저 제시하고, **타이밍·자원·전력 요약**은 마지막 1장에 종합합니다.
   * **전력(Power)은 발표에서 절대 말하지 않고** 슬라이드 요약표에만 근거로 남기며, 타이밍·자원도 “100 MHz 충족” 정도로만 짧게 짚습니다.

---

## 3. 확정된 전체 구성 흐름 및 시간 예산 (목표 7분 20초)

> 필수 포함 6개 항목을 모두 충족하면서, **두괄식 오프닝 → 아키텍처 개요 → 팀원별 세부 모듈(마지막에 Top/Control) → MNIST 연산 & 검증 환경 → 추론/분석/구현 결과 → 장단점(+1:1 개선안) → 스케줄 & 핵심 난제 2건**으로 자연스럽게 이어집니다.

| 순서 | 섹션 | 핵심 역할 및 다룰 내용 | 목표 시간 |
|---|---|---|---:|
| **0** | **표지 & 두괄식 오프닝** | 팀·주제 소개 + **타 조 대비 우리 팀 설계 좌표**(4×4 PE, Output Stationary, INT8 FXP·32b Packing, 7-Bank 온칩 상주, 단일 재구성 코어, 100 MHz) + **대표 결과**(99.29%, 99%+ MAC 활용률) | **0:45** |
| **1** | **전체 아키텍처 (Overview)** | **Top 블록 다이어그램 중심**으로 하위 인스턴스 구성 및 전체 연결·데이터 흐름만 한눈에 제시 (블록별 팀원 담당 표기 포함) | **0:35** |
| **2** | **팀원별 역할 & 세부 모듈 구조** | 담당자 표기와 함께 모듈별 내부 구조·파이프라인 경계 설명:<br>① **Memory Wrapper** *(권준형)*: 7-Bank 구성, 입력/가중치 크기 기반 **버퍼별 용량 산출 근거**(196/128/29,280/163W), 32-bit Packing<br>② **MAC Array & DMA** *(최우은)*: 4×4 PE 구조도, **3단 파이프라인 레지스터 경계**(Input/Product/Psum Reg), 32b/clk DMA<br>③ **Accumulator/Postprocess & ARGMAX** *(서동민)*: Acc Reg & **Result Reg 분리**, **1사이클 3단 조합 Postprocess(6줄 RTL 스니펫)**, 단일 `relu_en` 토글, 독립 **ARGMAX(13 clk)**<br>④ **[마지막] Top & GEMM Controller** *(홍동의)*: **입출력 제어 포트**(`owner`, `src/dst/bias`, `dim`, `cfg`), Datapath/Control 분리로 레이어별 Programmable 실행 구조 | **2:00** |
| **3** | **MNIST 연산 과정 & 외부 검증 환경** | ① **데이터 적재 순서 & A/B Ping-pong** (DMA LOAD → FC1 A→B → FC2 B→A → FC3 A→B → ARGMAX)<br>② **4×4 Tiling & 4-Bank Weight 패킹 매핑** (FC1 첫 타일 ↔ Word 0~3 배치)<br>③ **외부 검증 환경(ISA Tester)**: Top 제어 포트를 구동하기 위한 IMEM/DMEM 분리 구조(블록도 또는 프로그램 발췌) — 10,000장 자동 검증 & 소프트웨어 수준 확장성 간단 언급 | **1:20** |
| **4** | **설계 결과 & 성능 정량 분석** | ① **실제 추론 결과**: **FP32(99.32%) vs Python FXP8(99.29%) vs RTL XSim(99.29%)** 10,000장 터미널 출력 화면 비교 (+ 레이어별 Golden 0-mismatch)<br>② **성능 정량 분석**: MAC 활용률 & 사이클 오차 분해(`1+GQ+(G−1)+6`, 6-clk 파이프라인 종료, **FC3 이상 80 → 2ch 패딩 96(+16, 마지막 2ch ÷ 8) → 실측 105(+9)**) + **내부 20 B/clk vs 외부 DMA 4 B/clk** 대역폭 분석<br>③ **FPGA 구현 종합 요약 (1장)**: 100 MHz 타이밍·자원·전력 요약표/캡처 *(타이밍만 간략 언급, 전력·세부 자원 미발화)* | **1:25** |
| **5** | **장단점 (+ 1:1 개선 방향)** | **장점**: 유기적 4단위 정합(입출력 포맷 통일·재배치 0), 99%+ MAC 활용률·온칩 상주, 모듈화 & 제어/연산 분리(확장성)<br>**단점 + 항목별 개선안**: ① 20 B/clk 반복 읽기(Temporal Reuse 부재) → Batch 병렬화/입력 캐싱 ② 4-Lane 고정(FC3 패딩) → 가변 Lane/패킹 ③ 외부 4 B/clk & 순차 DMA(오프칩 실시간 연산 한계) → Double Buffering/DMA-GEMM 중첩 ④ LUT 곱셈기(1줄) → DSP48 매핑 | **0:45** |
| **6** | **설계 스케줄 & 어려움 극복** | 전체 일정 타임라인 + **핵심 난제 2건**:<br>① **SRAM→MAC 직결 시 100 MHz Setup 실패(`WNS −0.058 ns`)** → 3단 입력 레지스터 추가 & Control R+5/R+6 정렬(+3 clk만으로 해결)<br>② **Bias 초기화 vs Psum 누산 충돌** → 1-cycle Read Bubble + Result Register 분리(중첩 실행) | **0:30** |
| — | **합계 (본문)** | **Q&A 전환 포함 7분 20초 내외 (8분 이내 안전 완주)** | **7:20** |
| **부록** | **Q&A 방어용 부록** | ① GEMM C0~C6 파이프라인 상세 타이밍 ② Roofline & Resident/Layer-wise 비교 ③ ISA Tester 상세 구조 ④ 양자화 전략 및 실험 근거(`Q4.4` 98.99% vs `FXP` 99.29%, Qm.n 전체 8행) ⑤ 레이어별 Golden/파형 & Vivado Schematic/Design Runs | *(Q&A)* |

---

## 4. 5개 정보 채널 배치 원칙 (1차 기준)

> 3단계 슬라이드별 세부 설계서에서 아래 원칙을 페이지마다 구체적 문장·요소 단위로 확정합니다.

| 채널 | 배치 원칙 | 대표 대상 항목 |
|---|---|---|
| **① 슬라이드 + 발표 모두** *(Core)* | 청중이 반드시 기억해야 할 **핵심 차별점, 아키텍처 원리, 대표 결론 숫자** | 오프닝 설계 좌표(4×4 PE, Output Stationary, 100 MHz 등), 유기적 4단위 정합, 3단 MAC & Result Reg 분리 원리, Top 제어 포트 기반 재구성성, 10,000장 99.29% 3자 일치, FC1·FC2 99%+ vs FC3 76.19%(+16 clk 패딩), 내부 20 vs 외부 4 B/clk, 핵심 난제 2건 |
| **② 슬라이드에만 표시, 발표 미발화** *(Visual Proof)* | 눈으로 확인하면 신뢰가 가지만 읽으면 시간이 늘어지는 **정밀 표·캡처·미니 코드·담당자 라벨** | FPGA **전력(0.129 W)** 및 LUT/FF/BRAM/WNS 세부 수치표, Vivado 캡처(Device/Timing/Power), SRAM 7-Bank 정확한 바이트/KiB 수식, `postprocess_lane.sv` 6줄 코드 스니펫(또는 5초만 언급), 블록/모듈별 팀원 이름 라벨, 설계 스케줄 세부 날짜 |
| **③ 슬라이드 미표기, 발표에서만 말함** *(Narrative Glue)* | 슬라이드를 깨끗하게 유지하면서 **설계 의도·타 조 비교 맥락·섹션 연결**을 구두로 전달 | “다른 조가 1×16 등을 택할 때 우리가 4×4와 32b 패킹으로 단위를 맞춘 이유”, “모듈이 전체 상태를 몰라도 되게 제어/연산을 나눈 설계 철학”, “외부 테스트벤치로 10,000장 검증과 확장성을 확인한 맥락”, 각 단점과 개선안의 연결 멘트 |
| **④ 본문 미발화, 부록에만 배치** *(Q&A Defense)* | 8분 내에는 과하지만 Q&A에서 교수님·타팀 질문에 즉답할 **심화 분석·원본 증거** | C0~C6 파이프라인 상세표, Roofline 수식/그래프, Resident(5 DMA) vs Layer-wise(15 DMA) 비교, 24명령어 ISA·어셈블리 상세, 양자화 탐색 실험(`Q4.4` 98.99% vs `FXP` 99.29%, Qm.n 8행), FC1~FC3 개별 파형·Golden 콘솔 캡처, Vivado Schematic & Design Runs |
| **⑤ 완전 제외** *(Cut)* | 발표 초점을 흐리거나 구버전 혼선을 주는 내용 | MNIST/MLP/ReLU 기본 개념 설명, **중간발표 대비 경량화 서사**, **BMG IP 전환·BRAM `ram_decomp=area` 난제 서사**, 구버전(12/03 32모듈 `WNS +0.470 / LUT 3,502 / 0.127 W`) 수치, 중복 표 |

---

## 5. 기준 수치 및 핵심 자료 목록 (Single Source of Truth)

모든 슬라이드는 **최종 12/07 13모듈 RTL 및 `09_results/` 검증·라우팅 결과**만을 단일 기준으로 사용합니다.

### 5-1. 확정 수치 요약
* **정확도 (MNIST Test 10,000장)**: GPU FP32 `99.32%` (9,932) · Python FXP8 `99.29%` (9,929, −0.03%p) · **RTL XSim `99.29%` (9,929, Python FXP8과 100% 일치)** / 대표 샘플 Golden `FC1 512/512 · FC2 128/128 · FC3 12/12 · ARGMAX 1/1` (0 mismatch)
* **양자화 (Signed 8-bit FXP / 32-bit 누산)**: Input `F5 / F2 / F2`, Weight `F7 / F7 / F7`, Bias `F9 / F8 / F7`, Output `F2 / F2 / F2`
* **On-chip SRAM (7 Single-port BMG Banks, 총 117,607 Words = 459.40 KiB)**:
  * Buffer A: `32b × 196` (784 B) — `max(784/4, 128/4)`
  * Buffer B: `32b × 128` (512 B) — `max(512/4, 12/4)`
  * Weight Bank W0~W3: 각 `32b × 29,280` (114.38 KiB/bank, 합 457.50 KiB) — `25,088 + 4,096 + 96`
  * Bias Bank: `32b × 163` (652 B) — `128 + 32 + 3`
* **사이클 & 활용률 (`Actual = 1 + G·Q + (G−1) + 6`, residual 0)**:
  * FC1 (`784→512`): 이상 `25,088` → 실측 `25,222` (+134 = 1 + 127 + 6), **99.47%** (3.183 GOPS)
  * FC2 (`512→128`): 이상 `4,096` → 실측 `4,134` (+38 = 1 + 31 + 6), **99.08%** (3.171 GOPS)
  * FC3 (`128→10`): 이상 `80` → 패딩 발행 `96` (**+16**: 마지막 그룹 2ch 유효 ÷ 8 = 32 clk) → 실측 `105` (+9 = 1 + 2 + 6), **76.19%** (물리 발행률 91.43%)
  * 전체 GEMM `29,461 clk` + ARGMAX `13 clk` = `29,474 clk` (Warm 추론 Input DMA `198` 포함 `29,672 clk ≈ 296.7 µs`, Cold E2E `147,406 clk ≈ 1.474 ms`)
* **대역폭**: 내부 Operand `20 B/clk` (`2 GB/s @ 100 MHz`, Ridge `1.6 OP/B`) vs 외부 DMA `4 B/clk` (`0.4 GB/s`, `N+2 clk`)
* **FPGA 구현 (Artix-7 `xc7a100tcsg324-1`, 100 MHz OOC Post-Route, 13모듈 최종)**:
  * Timing: `WNS +0.248 ns`, `WHS +0.150 ns`, Failing Endpoints `0`
  * Resource: `LUT 3,291 / 63,400 (5.19%)`, `FF 1,177 / 126,800 (0.93%)`, `BRAM 109.5 / 135 (81.11%)`, `DSP 0 / 240`
  * Power: `Total 0.129 W` (`Dynamic 0.040 W`, `Static 0.089 W`) *(Slide-only)*

### 5-2. 핵심 시각·코드 자산 후보
* **블록 다이어그램 (`00_docs/assets/diagrams/`)**: `D01_Accelerator`, `D02_Memory_Wrapper`, `D03/D04_Accumulator`, `D05_ARGMAX`, `D06/D07_MAC`, `D08_DMA`, `D09_GEMM_Controller`, `D11_Memory_Map`, `D12_Memory_Access` (PNG/SVG 모두 보유)
* **검증 터미널 출력**: [notebook_gpu_accuracy.png](file:///d:/Data/Local/Desktop/programing/AISSD/project/00_docs/assets/verification/notebook_gpu_accuracy.png), [xsim_console_accuracy.png](file:///d:/Data/Local/Desktop/programing/AISSD/project/00_docs/assets/verification/xsim_console_accuracy.png), [notebook_golden.png](file:///d:/Data/Local/Desktop/programing/AISSD/project/00_docs/assets/report_figures/notebook_golden.png), [tb_fc1_ready.png](file:///d:/Data/Local/Desktop/programing/AISSD/project/00_docs/assets/report_figures/tb_fc1_ready.png)
* **FPGA 구현 캡처**: `4-B-1` (Device), `4-B-2` (Design Runs), `4-B-3b` (Timing Summary), `4-B-4` (Power)
* **직관적 RTL 코드 스니펫 후보**:
  * **1순위 (본문 강력 추천)**: [postprocess_lane.sv](file:///d:/Data/Local/Desktop/programing/AISSD/project/04_rtl/accumulator_postprocess/postprocess_lane.sv#L20-L29) — ReLU → Shift → Saturation 3단계 1사이클 조합논리 **6줄**
  * **2순위 (난제 #2 또는 부록)**: [accumulator32.sv](file:///d:/Data/Local/Desktop/programing/AISSD/project/04_rtl/accumulator_postprocess/accumulator32.sv#L29-L36) — `{bias_load, psum_valid}` 배타 제어 **6줄**
  * **3순위 (선택/부록)**: [argmax_unit.sv](file:///d:/Data/Local/Desktop/programing/AISSD/project/04_rtl/controller/argmax_unit.sv#L28-L32) — 바이트 선택 및 순차 비교 **4줄**

---

## 6. 다음 단계 (3단계 진행 예정)
본 문서가 확정되면, `00_docs/presentation/02_slide_blueprint.md`에 **슬라이드 1장 단위의 세부 설계서**(정확한 장수, 페이지별 레이아웃·이미지/코드 배치, **① 슬라이드+말 / ② 슬라이드만 / ③ 말만 / ④ 부록**의 확정 분배, 슬라이드당 초 단위 시간표)를 작성합니다.
