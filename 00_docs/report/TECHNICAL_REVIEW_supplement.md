# 복구 자료 기반 추가 캡처 검토

2026-12-07. 이번 산출물은 **부분 보완본**이다. 기존 준비 폴더와 원본 이관 폴더를 유지하고 새 폴더에만 검토·캡처 파일을 작성했다. 최종 DOCX는 편집하지 않았다.

## 확보 및 교체

- 실제 신규 이미지: **Figure3-C-5 Terminal 1장**. 실제 Windows console의 unedited PrintWindow 캡처.
- 실제 신규 Vivado Waveform/Implementation 캡처: **0장**. 아래 호환성·GUI 시작 오류로 미확보를 명시한다.
- 3-C-5의 기존 첫8개 비교 Terminal을 새 전체10개+padding2개+ARGMAX 화면으로 교체 권장. 이전 파일 자체는 수정하지 않았다.
- 공식 양식 영역에 대응하는 49개 기존 Figure 항목을 추적한다. 새 화면이 충분하지 않은 항목은 완료 처리하지 않는다. 5-A/5-C 분석 이미지는 제외했다.

## 원본 검증·복원

- 이관 패키지 MANIFEST **441개 파일**의 크기/SHA-256 검증.
- `07_runs/`와 `99_build/`의 필요한 원본·alias **448개 경로 복원**, 기존 파일 충돌 **0건**. 새 파일은 exclusive create로 복사했고 서로 다른 기존 파일은 덮어쓰지 않도록 처리했다.
- 현재 RTL32/32, 최종 routed raw report10/10 및 원본 DCP/WDB/WCFG SHA 일치. 원본 docs·RTL/TB·scripts는 이관본으로 덮어쓰지 않았다.
- 현재 HEAD `ce853a7d9fbb00f7c36ff7f46ea7fa55b0a2e2c7`. 이관 run/build manifest의 과거 HEAD와 구분한다. 실제 사용 RTL bytes가 맞는지는 해시로 확인했다.
- DCP SHA `b73449f9f44107de9a83eb535742717e0cb2c0832e423b36c4b96f8b690e35b9`, WDB SHA `ba41b3019331ded22febabf840d5a734b5436bdeb8d687ad50d8d1f274098a90`.
- 근거: `checks/RESTORATION_AUDIT.json`, `checks/ROUTED_REPORT_CHECKS.json`, 원본 패키지 README/Manifest/ENVIRONMENT.

## 공식 양식 및 가이드

실제 `08_submission/AISSD_project_report_template-1.docx`의 문단/표 텍스트를 ZIP/XML로 읽었다. 1-A/B, 2-A/B/C, 3-A/B/C/D, 4-A/B에 Figure 영역이 있고 5-A/C에는 지정된 Figure 영역이 없다. 이번에는 5-A Reuse/Roofline 및 5-C 개선 도식을 전혀 준비하지 않았다. 기존 Block Diagram도 수정하지 않았다.

공식 DOCX SHA `ddca149861c17991ec7063ed92192a9a0d2990cf0c1d89769ffb2ca620f8655a`. 공식 PDF SHA `578eeb4e0e64dd29bbc2b457149fa15bc24b85b2a7d5fa196f0638ce9f5b7754`는 앞선 준비에서 확인한 실제39페이지 가이드와 동일하다. 따라서 이미 보존된 가이드19~20페이지(전송 read/write, Compute start/end),22~24페이지(Implementation 후 Schematic 전체/확대),28/30/33/37/39페이지(Device/Resource/XDC/Timing/Power) 요구를 그대로 적용했다. DOCX 레이아웃 편집이나 새 PDF 작성은 하지 않았다.

## Vivado 호환성과 GUI 실패

원본 결과는 **Vivado2025.2 build6299465**, 현재 설치/실행 확인은 **Vivado2025.1 build6140274**이다.

1. `open_checkpoint` 실패: `[Runs 36-378] ... was created with 'Vivado v2025.2 (64-bit)', and cannot be opened in this version.` 지원되지 않는 flag나 DCP 수정으로 우회하지 않았다.
2. `open_wave_database`는 **정적 열기 성공**. WDB의 HDL object metadata5597개가 보였지만 이는 로깅된 데이터 이력 수가 아니다. 원래 capture.tcl이 명시한57개 로그 신호와 구분한다.
3. GUI 시도1: `XILINX_LOCAL_USER_DATA=no`, process-local APPDATA/TEMP/TMP를 저장소 안에 지정했지만 `C:/Users/darwin5991/AppData/Roaming/Xilinx/Vivado/2025.1` 쓰기 권한 오류로 종료.
4. GUI 시도2: 저장소 안 Java user.home/tmp를 지정했지만 같은 오류로 종료.
5. GUI 시도3: process-local APPDATA/LOCALAPPDATA와 사전 생성 폴더를 사용했으나 `[Common 17-356] Failed to install all user apps`, `load_features ... tclstore ...` 오류로 GUI 이전에 종료.

세 번의 GUI 시도 후 같은 환경의 재시도를 중단했다. 전역 설정·설치된 도구·사용자 프로필을 변경하지 않았고, 2025.2 설치/다운로드나 외부 경로 권한 변경도 하지 않았다. 실제 GUI가 없으므로 재구성한 이미지로 대체하지 않았다. 원시 실패 로그는 `evidence/static_compatibility.log`, `gui_attempt01~03.log`다. 2025.2 GUI가 정상 시작되는 환경이 필요하다.

## 2-B 원본 대응

- 복구 원본의 `input/dmem.hex`, `input/golden.hex`, `input/imem.hex`, `input/program.asm`은 이전 ID0 재생성본과 SHA가 모두 동일하다.
- `quantized.npz`의8개 배열 및 `reference.npz`의6개 배열이 모두 정확히 같다.
- `original_fp32.npz`의 Input 및 FC1~3 Weight/Bias는 정확히 같다. 따라서 기존 Weight/Bias FP32·FXP·packing, Input normalization/packing 및 integer Golden 화면은 그대로 재사용한다.
- 보조 `original_fp32.npz`의 FC1/2/3 **FP32 Output**에는 최대3.814697265625e-6 / 2.86102294921875e-6 / 2.86102294921875e-6의 차이가 있다. 부동소수점 실행 환경 차이로 추정하지만 원인은 확정하지 않았다. 이 배열은 기존2-B integer Golden 캡처의 출처가 아니며, 실제 FXP Reference/HEX/RTL 비교는 bit-exact 일치한다. 이 차이를 Accuracy로 해석하거나 결과를 바꾸지 않았다.

## 실제 RTL Output 비교

복구 run: `07_runs/npu/final_layerwise_20261203_074932_230104/`.

`output/results.hex`와 `input/golden.hex`는 모두164 Words이며 전체 SHA가 `8e71fc33587037bcd14178c6fb76b38f604355a0bcf0902aa75148ad3936ef52`로 동일하다. Reference NPZ도 독립적으로 대조했다. FC1 512/512, FC2 128/128, FC3 10/10+padding2/2, ARGMAX7이 일치했다. 이는 **기존 실행의 외부 DMEM dump를 다시 확인한 결과**이며 새 시뮬레이션 PASS가 아니다. FC3 index8=-17(EF), index9=2(02)를 실제 Output에서 읽었고 Golden에서 actual 값을 보충하지 않았다.

실제 Console은 이 비교 결과 텍스트를 Python stdout으로 표시한 뒤 캡처했다. 결과 내용/비교 방식은 원본의 exact match와 같다. TB/RTL은 수정하지 않았다. 원본 dump와 Golden의 byte-identical 복사본을 `evidence/`에 동봉했다.

## 추가 파형용 구간과 미완료 상태

| 대상 | 동일 SRAM 주소 | 이전 write / 다음 read cycle | 실제 external Output Word |
|---|---|---|---|
| FC1→FC2 | B Word3 / 0x8002000C | 101930 / 143360 | 07000000 |
| FC2→FC3 | A Word0 / 0x80000000 | 143490 / 148363 | 00003E17 |

write/read 시각과 주소는 복구 CSV, 값은 실제 external dump에서 확인했다. **WDB 파형에서 두 시점의 데이터가 대응하는지 실제 화면으로 확인한 것은 아니다.** 이를 캡처 완료로 처리하지 않았다. 8개 WCFG는 별도의 runtime 초안이며 이미지가 아니다. DMA se/sw/sa/sd는 원래57개 로깅 목록에 없으므로 metadata에 이름이 있어도 이력이 보존되었다고 가정하지 않는다. GUI에서 이력을 먼저 확인해야 한다.

기존 Start→마지막 SRAM output write 정의를 복구 CSV로 대조:

| Layer | Start | 마지막 write | GEMM cycles |
|---|---:|---:|---:|
| FC1 | 101136 | 126358 | 25222 |
| FC2 | 143355 | 147489 | 4134 |
| FC3 | 148361 | 148466 | 105 |

기존 Computing Start/End와 FC1 그룹 전환 캡처는 충분한 것으로 유지한다. 이를 위해 재시뮬레이션하지 않았다. raw CSV의 `time_ns` 값은 ps 단위이므로 위에서는 cycle counter를 사용했다. 파형 rising edge는10*c+5ns, 새 WCFG cursor는 필요 요청/쓰기 edge 직전10*c+4ns에 계획했다.

## 최종 구현 결과 및 대체 가능성

현재 RTL과 일치하는 최종 BMEM 원본은 `accelerator_top`, `xc7a100tcsg324-1`, OOC100MHz/10.000ns다. LUT3502, FF1179, RAMB36=104/RAMB18=11(BRAM109.5 tiles), DSP0, WNS+0.470ns/WHS+0.161ns, TNS/THS0, vectorless Power0.127W를 원본 보고서와 대조했다. 새 timing/power 계산이나 Implementation을 수행하지 않았다.

- 기존 실제 routed Schematic들은 유지한다. Processor 주요 영역의 추가 확대, Device, 실제 Vivado XDC/Timing/Power 패널은 미확보다.
- non-project flow에는 완료된 synth_1/impl_1 Design Runs 행이 원래 없다. `routed_utilization.rpt`가 실제 Resource 증빙 대체 후보다. 공식30페이지 예시와 UI 형식은 다르며, 수치 요약표·Vim 화면을 완료된 Design Runs 화면으로 표시하지 않는다.
- OOC 내부 경로 타이밍과 보드 I/O 타이밍은 다르다. 기존 Power는 simulation activity 없는 vectorless/default 추정이며 실측 전력이 아니다.

## 수행하지 않은 작업

새 시뮬레이션·합성·opt/place/route·Power 분석·Accuracy·RTL/TB 변경·Block Diagram 디자인·5-A/5-C 이미지·DOCX 편집·commit/push 없음. WDB는 정적으로 읽히며 GUI 문제는 새 시뮬레이션으로 해결되지 않으므로 허용된 단일 이미지 시뮬레이션도 실행하지 않았다.
