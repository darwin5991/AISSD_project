# 실제 기능 검증 결과

- 검증일: 2026-12-03; MNIST test **유일한 ID0 / label7**, 동일 이미지 반복 실행
- 전체 MNIST Accuracy / 3장 이상 이미지 / 새로운 operator·모델 실험: 실행 없음
- 최종 RTL logic commit `52edf1a`; [source manifest](<../../09_results/provenance/bmem_source_hashes.json>)
- 전체 경로: [RUNS.json](<../../09_results/provenance/RUNS.json>); raw artifacts는 ignored run/build에 보존

## 단계별 실제 실행 / 수량

| 단계 | 실제 검사 | 결과 | 세부 증빙 |
|---|---|---|---|
| M0 | main sample0: FC1 512 + FC2 128 + FC3 12 + ARGMAX1 =653값 | PASS / mismatch0 | baseline registry run |
| M0 | scalar19 / DMA24 / GEMM8 / ARGMAX12 / chain14 =77 words | 5 cases PASS | PROGRESS M0 run IDs |
| M1 | Tester 분리 후 같은653값, 같은 엔진 timer 계약 | PASS | `mnist_1_fc1_fc2_fc3_argmax_20261203_073249_438279` |
| M1 | 5 smoke cases /77 words | PASS | PROGRESS M1 IDs |
| M2 | layerwise653값, 이전 RTL layer 출력 연결 | PASS | `final_layerwise_20261203_073531_80593e` |
| M3 | TB readmemh + 외부 DMEM strict compare: logical650bytes+pad2bytes+arg word1 | PASS | inferred_layerwise registry |
| M3 | Python foundation 3 tests: encoding/pseudo/packing·wrap | PASS | test_foundations.py 선택3개만 |
| M4 | resident653값 + 실제 waveform/PERF_COUNT 분석 | PASS | inferred_resident registry |
| M5 | 순수 추론2 schedules: ARGMAX 각각1word | PASS | inferred_production_* registry |
| M6 | BMEM memory 4depth ×15 checkpoints =60 | PASS | memory_contract_31d9c7fc |
| M6 | BMEM2 schedules 각각653값 | PASS | bmem_layerwise / bmem_resident registry |
| M6 | BMEM5 smoke cases /77 words | PASS | registry bmem_smoke 5개 |
| M6 | BMEM 순수 추론2 schedules 각각ARGMAX1word | PASS | bmem_production_* registry |
| M6 | 4 schedules ×7files =28 byte comparisons + NPZ 모든 array | PASS | [MEMORY_EQUIVALENCE](<../../09_results/provenance/MEMORY_EQUIVALENCE.json>) |
| M8 | 최종 port/control-only waveform 재기록2 schedules; 동일 combined readback / CSV SHA | PASS (최종 audit 참조) | 각 BMEM run/logs/controls_capture_final/ |

- Smoke 전체 실제 실행: 3회 ×5cases =15cases /231word comparisons. 기능 반복 수를 이미지 정확도로 표현하지 않음.
- M8 waveform capture: 2회 예비 선별 +2회 최종 선별 =4회 실행, 모두 같은 sample0 및 동일 output/event SHA. 최종판은 외부 DMA read payload도 포함.
- Foundation 실행: `conda run -n aissd python 90_scripts/npu/tests/test_foundations.py Foundations.test_independent_vectors Foundations.test_pseudos Foundations.test_pack_wrap` (exit0, 3tests).
- 기존 3-image foundation 모델 test / V5/V20/V100/V200/V200F: 이번 요청 범위 밖, 미실행.
- Golden 변조 / 의도적 mismatch 주입 / invalid-input exhaustive tests: 없음.

## 최종 정상 비교

| Field | Logical | Padding | Match | Mismatch | X/Z |
|---|---:|---:|---:|---:|---|
| FC1 | 512 bytes | 0 | 512 | 0 | 없음 |
| FC2 | 128 bytes | 0 | 128 | 0 | 없음 |
| FC3 | 10 bytes | 2 bytes | 12 | 0 | 없음 |
| ARGMAX | 1×32bit | 0 | 1 | 0 | 없음 |

- FC3 logits: [−62,−20,−6,−1,−5,−33,−60,53,−17,2], padding[0,0], ARGMAX7.
- 실제 결과는 ISA STORE/SW로 external DMEM에 저장; 각 dump word write count 정확히1.
- 내부 SRAM/GPR/CSR dump 또는 내부 arithmetic result 비교로 정답 판정하지 않음.
- Waveform은 진단용 ports/control만 최종 선별; `controls_capture_final`은 외부 transfer payload와 engine signal 포함, architectural array 없음.

## 실제 발견·수정한 문제

| 문제 | 실제 실패/발견 근거 | 수정 / 재검증 |
|---|---|---|
| SV 변수 matches 예약어 충돌 | sim_inferred_cc985eb4/compile.log, compile FAIL | match_count로 변경 / compile·실제 inference PASS |
| TB ARGMAX word index162 오기 | 첫 instrumentation 표시751, full Python ARGMAX 비교는 독립 PASS | index163/164word로 수정; 새run TB expected7=actual7 |
| create_ip target directory 없음 | bmem_ip/console.log, IP 생성 FAIL | mkdir 추가 / bmem_ip_v2에서 4IP 생성·검증·구현 PASS |

- 주소 오기 전 TB ARGMAX 화면은 최종 증빙 제외; failing/invalid instrumentation 기록 보존.
- Reference 수학/Golden 기대값 변경·mask 완화 없음.

## 재현 명령

아래 명령은 새 run 생성; sample0만 실행:

```powershell
conda run -n aissd python 90_scripts/final_project/run.py verify --mode layerwise --memory bmem --ip 99_build/final_project/bmem_ip_v2
conda run -n aissd python 90_scripts/final_project/run.py verify --mode resident --build 99_build/final_project/sim_bmem_dfab80bc
conda run -n aissd python 90_scripts/final_project/run.py verify --mode layerwise --production --build 99_build/final_project/sim_bmem_dfab80bc
conda run -n aissd python 90_scripts/final_project/run.py verify --mode resident --production --build 99_build/final_project/sim_bmem_dfab80bc
conda run -n aissd python 90_scripts/final_project/memory_contract.py 99_build/final_project/bmem_ip_v2
conda run -n aissd python 90_scripts/npu/smoke.py all --build 99_build/final_project/sim_bmem_dfab80bc
conda run -n aissd python 90_scripts/final_project/equivalence.py
```

- raw logs/XSim commands/exit codes: simulator build `*.log.command.json` 및 run/logs/.
- compiled snapshot 재사용 전 source hash 검사; RTL 변경 시 새 compile 필수.
- 원본 checkpoint SHA `aaa85326d75d57f3ebe964e3cb75cff8e07a213e12fc967bf6f8b2988e3133bd`; original dataset hashes 각 manifest에 동일 보존.
- Accuracy: **미측정 — 최종 별도 작업**.
