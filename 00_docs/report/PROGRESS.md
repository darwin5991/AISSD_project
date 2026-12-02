# M0–M8 진행 및 재개 기록

## 현재 체크포인트

- 상태: M0 진행 중
- 기준 SHA: `acdec90f4b214bef255b9c19e2201db0ff3ee380`
- 브랜치: `final-project/m0-m8-20261203`
- 시작 tracked worktree: clean; 기존 ignored 모델/데이터/빌드 보존
- 다음 작업: 참고자료 4개 추출/검토, aissd 의존성/모델 확인, baseline sample 0 시뮬레이션
- 금지: Accuracy / 3장 이상 MNIST / 추가 연산 실험 / main merge / push

## 실행 이력

| 단계 | 명령/작업 | exit | 결과/로그 | commit |
|---|---|---:|---|---|
| 초기 | git status --short --branch; git rev-parse HEAD | 0 | main clean, acdec90 | baseline |
| 초기 | git switch -c final-project/m0-m8-20261203 main | 0 | 새 작업 브랜치 | 초기 문서 commit 참조 |

## 재개 방법

1. 이 파일 및 PLAN.md, 최신 git log/status 확인.
2. 기록된 실행 중 프로세스·산출물 확인; 완료 gate 중복 실행 금지.
3. 모든 Python은 `conda run -n aissd python ...`.
4. 긴 명령 전후 상태/명령/로그/exit/다음 단계 갱신.
5. 실패는 FAIL/미실행으로 유지; 마지막 정상 source와 로그 보존.
