# 대표 입력의 저장된 분석 결과

[sample0_values.ipynb](sample0_values.ipynb)는 당시 FP32·양자화·패킹·Golden·RTL 결과를 읽고 저장한 노트북입니다. 셀과 실행 출력은 원본 그대로 보존하며, 셀의 로컬 경로는 당시 환경을 가리킵니다. 현재 저장소의 실행 도구로 취급하지 않습니다.

원본 수치 자료는 `02_data/parameters/sample0_fp32.npz`와 `02_data/scenarios/layerwise/extracted/`에 있습니다. 비교에 쓰인 대표 결과와 입력은 `09_results/verification/layerwise/`, `02_data/scenarios/layerwise/`에서 확인할 수 있습니다.

노트북과 BMEM 사이클 분석표는 보고서에 쓰인 32모듈 구성의 기록입니다. 최종 13모듈 구성의 새 측정 결과로 해석하지 않습니다. 양자화 실험표는 `09_results/analysis/quantization/results.csv`에 보존하며 학습·calibration·test 구분은 원래 표의 열을 따릅니다.
