# AISSD Programmable NPU

MNIST MLP 가속기와 실행 도구입니다.

| 경로 | 내용 |
|---|---|
| `00_docs/` | 설계 명세, 분석, 보고서와 원본 이미지 |
| `01_configs/` | 실행 시나리오 설정 |
| `02_data/` | 보존하는 입력과 모델 파라미터 |
| `03_model/` | 모델, 양자화와 독립 기준 계산 |
| `04_rtl/` | 합성 대상 RTL |
| `05_tb/` | 검증용 테스트벤치와 외부 메모리 모델 |
| `06_fpga/` | IP 정의, 제약과 Vivado 실행 Tcl |
| `08_submission/` | 제출 배포본 |
| `09_results/` | 보존하는 대표 검증 결과와 구현 보고서 |
| `90_scripts/` | 역할별 실행 도구 |

`07_runs/`에는 실행 입력 복사본, 로그와 파형 등 재생성 가능한 실행 자료를, `99_build/`에는 컴파일·Vivado 중간 생성물을 둡니다. 두 경로는 Git 추적 대상에서 제외합니다. 도구는 역할별 원본 경로를 직접 참조합니다.

Python은 기존 Conda 환경 `aissd`를 사용합니다. 원본 체크포인트는 `03_model/checkpoints/MLP_MNIST_GPU_FINAL_BEST.pth`에서 Git으로 보존합니다. MNIST 데이터셋은 별도로 준비합니다.

이 구성은 Block Memory Generator IP를 직접 사용합니다. Vivado 2025.2에서 시뮬레이션 모델을 먼저 생성한 뒤 재사용합니다.

```powershell
conda run -n aissd python 90_scripts/fpga/generate_bmem.py
```

시나리오별 전체 검증 예시:

```powershell
conda run -n aissd python 90_scripts/verification/run_verification.py verify --scenario 01_configs/scenarios/v1.json
```

전체 TB의 실행 순서별 검증:

```powershell
conda run -n aissd python 90_scripts/scenarios/run_layerwise.py verify --mode layerwise --no-wave --memory bmem
conda run -n aissd python 90_scripts/scenarios/run_layerwise.py verify --mode resident --no-wave --memory bmem
```

제출용 고정 2개 입력과 통합 ISA TB:

```powershell
& ./90_scripts/simulation/run_submission.ps1
```

`05_tb/common/npu_isa.sv`는 최종 통합 ISA 구성입니다. `05_tb/system/`과 `05_tb/submission/`의 동명 tester는 각각의 실행 흐름에서 선택하며 함께 컴파일하지 않습니다.

1,000개·10,000개 입력 시나리오는 `01_configs/scenarios/`와 `02_data/scenarios/`에서 관리합니다. 대규모 재검증은 명시적으로 실행합니다.

```powershell
conda run -n aissd python 90_scripts/verification/mnist_accuracy.py --count 10000 --simulate
```

Vivado 프로젝트 생성 및 구현:

```powershell
& D:/AMDDesignTools/2025.2/Vivado/bin/vivado.bat -mode batch -source 06_fpga/tcl/create_project.tcl -tclargs $PWD 1 0
```

[최종 보고서](00_docs/report/FINAL_REPORT.md)와 [설계 명세](00_docs/spec/00_overview.md)를 참고하세요.

보고서 제어 파형은 32모듈 구성에서 얻은 캡처이며 원본 source manifest를 함께 보존합니다. `09_results/fpga/route/`의 구현 자료는 13모듈 구성의 기록입니다. 저장된 결과는 각 기록의 소스와 입력에 대한 증거이므로, 다른 구성의 검증 결과로 사용하지 않습니다.
