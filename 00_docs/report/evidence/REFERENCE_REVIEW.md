# 참고자료 및 필수 증빙 매핑 (M0)

- 원본: `D:/Data/AI-Workspace/CODEX_final_project_kit/references/` (수정 없음)
- 전 파일 SHA-256/크기/페이지: `99_build/final_project/references/inventory.json`
- PDF 39+22+11쪽 전부 text 추출 및 contact sheet 시각 검토; DOCX native XML 295개 문단/표 추출 검토
- 추출/렌더: `conda run -n aissd python 90_scripts/final_project/inspect_references.py` (exit 0)
- 과제 PDF 실제 39쪽, 슬라이드 footer는 62쪽 기준: 제공 파일 범위만 확인

| 원본 | 확인 결과 | 최종 반영 |
|---|---|---|
| report_template DOCX | 1-A/B, 2-A/B/C, 3-A/B/C/D, 4-A/B, 5-A/B/C, 6 번호 | 번호/제목 유지; 코드 설명 본문 제외 |
| guideline PDF p4–12 | Tester 밖 readmemh/initial 금지, Single Port BMEM, primitive output register disabled | M1 경계, M6 1-cycle read 보존 |
| guideline p13–39 | layer 비교/파형, Schematic full+zoom, Device, resource, timing, power breakdown | EVIDENCE_INDEX 및 수동 재현 가이드 |
| 회로도 PDF 22쪽 | 제안된 Tester 분리, 7 banks, 16 multiplier, R+1/5/6, DMA N+2, ARGMAX 13 | 실제 RTL·waveform 대조 후 최종 경계 적용 |
| 중간발표 11쪽 | 흰 배경/표 중심, 역할 이름 및 과거 결과 | 디자인 참고; 과거 Accuracy/자원/타이밍 최종값 전용 금지 |

## 알려진 차이 및 주의

- 회로도 첫 3쪽 `Proposed controller split`: main 구현은 아직 IC가 npu_top 내부; M1에서 실제 분리 필요.
- MAC 상세도 product register 32b: RTL은 signed 16b 곱을 32b sign extend하여 저장; 산술과 일치.
- 회로도 ARGMAX 13 cycles 및 FC2 4134: 최종 실측 전에는 가설/참고값.
- 중간발표 p4 `mlp_top`/Control Unit 그림과 p9 programmable 그림의 경계 상이: 최종은 accelerator_top + 외부 Tester.
- 중간발표 3조/4인 이름은 확인 가능; 학번·모듈별 이름 연결은 근거 부족, 빈칸 유지.
- Accuracy 요구와 최신 요청 충돌: 최신 요청 우선, 3-D 미측정 빈자리만.

## M0 실제 검증

- baseline sample ID 0: `07_runs/npu/mnist_1_fc1_fc2_fc3_argmax_20261203_072918_3f3d78/`
- FC1 512/512, FC2 128/128, FC3 12/12, ARGMAX 1/1; mismatch 0
- baseline smoke: scalar 19, DMA 24, GEMM 8, ARGMAX 12, chain 14 words PASS (총 77 words)
- smoke run suffixes: `scalar_6a85deb0ed`, `dma_569f39f60f`, `gemm_6888487ce0`, `argmax_452acaf669`, `chain_817070d890`
- simulator: `99_build/npu_model_ff9583bc/`; XSim compile/elaborate/log/source hashes 보존
- Python 3.11.16 aissd; numpy/torch/torchvision/matplotlib/Pillow 사용 가능; PDF는 기존 Poppler 사용; 패키지 설치 없음
- checkpoint SHA-256는 loader가 기존 확정값 검사 후 통과; dataset hashes manifest에 보존
- Vivado 2025.2 build 6299465; D: 가용 공간 약 984 GB
- GUI probe: `99_build/final_project/gui_probe/console.log`; installed `write_schematic` 존재 및 help 확인. 빈 프로젝트 export 시험은 `No open project`로 실패. 프로브 Vivado exit 0, driver는 ERROR 문자열 감지로 exit 1. 실제 GUI/최종 프로젝트 export 가능성은 M6/M7에서 확인; 성공으로 표시하지 않음.
- native desktop automation 비활성, pywinauto/pyautogui 없음; 사용자 무관 화면 캡처 없음.
