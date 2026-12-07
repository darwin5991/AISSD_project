# 프로젝트 데이터

프로젝트 데이터셋은 `raw/`에 보관하고 Git에는 올리지 않습니다. 기존 저장소 루트의 `../../data/`를 재사용할 경우 모델 설정에 실제 경로를 명시합니다.

데이터를 준비하면서 다음을 기록합니다.

- 데이터셋 이름, 공식 출처, 다운로드 방법, 파일 해시
- train·validation·test 구분과 calibration 데이터 선택 기준
- 정규화·flatten 순서 등 입력 전처리
- 평가 샘플 ID, 샘플 수, seed

양자화 보정용 데이터와 최종 정확도 평가용 데이터의 역할을 구분합니다. 검증용 HEX와 기대 출력은 `../07_runs/<실행 ID>/vectors/`에 생성하고, 사용한 샘플과 전처리는 해당 실행 manifest에 기록합니다.

## 보존한 대표 데이터

- `parameters/sample0_fp32.npz`: 원본 FP32 weight·bias, 대표 입력과 레이어별 FP32 출력.
- `scenarios/layerwise/extracted/`: FC1–FC3 입력·weight bank·bias·Golden HEX와 패킹 예시 CSV.
- `scenarios/layerwise/pixels.npy`: 대표 이미지 ID0의 원본 픽셀 값.
- `scenarios/submission/`: 제출 TB의 두 이미지 IMEM·DMEM·Golden.

위 자료는 저장된 원본 파일로, 분석할 때 재생성할 필요가 없습니다. HEX는 32비트 word이며 한 word의 바이트는 little-endian 순서입니다. FC1/FC2 Golden과 다음 레이어 입력은 내용이 같아도 역할별 이름을 유지합니다.
FP32 NPZ는 바이너리 배열 자료입니다. 브라우저에서 읽을 값의 예시와 패킹·비교 결과는 [저장된 노트북 출력](../00_docs/analysis/sample0_values.ipynb)을 참고하세요.
