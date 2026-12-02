# M0–M8 진행 및 재개 기록

## 현재 체크포인트

- 상태: M0 완료, M1 시작
- 기준 SHA: `acdec90f4b214bef255b9c19e2201db0ff3ee380`
- 브랜치: `final-project/m0-m8-20261203`
- 시작 tracked worktree: clean; 기존 ignored 모델/데이터/빌드 보존
- 다음 작업: accelerator_top / npu_tester 경계 분리; 기존 메모리·엔진 원본 유지; baseline 1장 및 smoke 비교
- 금지: Accuracy / 3장 이상 MNIST / 추가 연산 실험 / main merge / push

## 실행 이력

| 단계 | 명령/작업 | exit | 결과/로그 | commit |
|---|---|---:|---|---|
| 초기 | git status --short --branch; git rev-parse HEAD | 0 | main clean, acdec90 | baseline |
| 초기 | git switch -c final-project/m0-m8-20261203 main | 0 | 새 작업 브랜치 | 초기 문서 commit 참조 |
| M0 | run_verification.py verify --count 1 --save fc1,fc2,fc3,argmax --timeout 600 | 0 | `07_runs/npu/mnist_1_fc1_fc2_fc3_argmax_20261203_072918_3f3d78` 653 elements PASS | M0 commit |
| M0 | smoke.py all --build 99_build/npu_model_ff9583bc | 0 | 5 cases, 77 words PASS | M0 commit |
| M0 | inspect_references.py | 0 | 4 originals, 72 PDF pages reviewed; inventory.json | M0 commit |
| M0 | run_gui_probe.py | 1 | Vivado exit 0; caught No open project export; console.log retained | M0 commit |

## 재개 방법

1. 이 파일 및 PLAN.md, 최신 git log/status 확인.
2. 기록된 실행 중 프로세스·산출물 확인; 완료 gate 중복 실행 금지.
3. 모든 Python은 `conda run -n aissd python ...`.
4. 긴 명령 전후 상태/명령/로그/exit/다음 단계 갱신.
5. 실패는 FAIL/미실행으로 유지; 마지막 정상 source와 로그 보존.
