# 1차 Figure 준비 및 기술 검토

2026-12-07. 최신 `FINAL_REPORT.md`의 **52개 Figure 번호**를 모두 목록에 유지한다. 원본 캡처·보고서·RTL/TB·공동 DOCX는 수정하지 않는다. 기존 파형·Schematic PNG는 byte 그대로 복사한다. 상세 파일명·유형·원본·검토 결과·미확보 사유는 [이미지 검토 목록](<IMAGE_REVIEW_candidate.md>), HTML, JSON에 기록한다.

## 실제 수행 범위

- 기존 캡처 및 원본 리포트 탐색·SHA 대조, 가이드 PDF 실제 페이지 렌더/검토.
- 모델·분석·메모리·제어 관계의 단순 도식 초안 11종(PNG/SVG). 기존에 적합한 Accumulator/ARGMAX/MAC 병렬 도식 4종은 재사용.
- 기존 실제 Vivado 파형·routed Schematic 캡처 재사용. 기존 PDF export도 원본 그대로 보존하고 PNG로 렌더.
- 기존 모델·MNIST test **ID0 한 장**만으로 데이터 및 독립 Python integer Golden 재생성. 대규모 추론·Accuracy 계산 없음.
- 실제 Windows 콘솔에서 Python 출력을 캡처. 3-A~C Terminal은 **2026-12-03 기존 XSim 로그를 재표시/출력 형식만 변환**한 화면이며, 새 시뮬레이션 결과가 아니다.
- 실제 `.hex`/XDC/리포트는 설치된 **Vim 편집기**의 읽기 전용 화면을 추가 캡처했다. 실제 파일을 여는 Terminal 기반 편집기이며 전용 binary HEX Editor 또는 Vivado 전용 결과 패널과 구분한다.
- 새 시뮬레이션·합성·배치배선·RTL 변경·최종 DOCX 편집은 수행하지 않았다.

## 가이드와 Figure 대응

실제 확인한 파일은 `00_docs/reference/AISSD_project-1.pdf`이다. SHA-256 `578eeb4e0e64dd29bbc2b457149fa15bc24b85b2a7d5fa196f0638ce9f5b7754`로 기존 `reference_inventory.json`의 `AISSD_project-1(2).pdf`와 일치한다. PDF는 실제 39페이지이며, 슬라이드 하단은 `15 of 62` 등으로 표기되어 있다. 요청한 `(3).pdf`라는 별도 파일은 현재 저장소에서 확보하지 못했으므로 그 파일과 동일 버전이라고 단정하지 않는다. 기존 Markdown 전사본이 아닌 **실제 PDF 이미지**를 기준으로 다음 페이지를 확인했다.

| PDF 실제 페이지 | 실제 요구·예시 | 대응 Figure / 판단 |
|---|---|---|
| 15 | 전체 Processor 및 학생별 IP의 별도 상세 Block Diagram | 1-A, 1-B. Top 내부 6개 블록 중심, 팀원별 담당, 주요 폭·데이터/제어 경로 |
| 17 | Ground Truth와 실제 Output 비교 방법·진행 증빙 | 2-B-3, 2-Cb, 3-A-6/B-5/C-5. 실제 로그 출처 유지 |
| 19 | SRAM에서 데이터 읽기/쓰기 각각 확인할 전송 파형 | 3-A/B/C-1/2. 현재 캡처에 빠진 SRAM 측 신호와 동일 주소 대응을 별도 표시 |
| 20 | Computing 시작·종료 확대 파형 2개 | 3-A/B/C-3/4. 기존 실제 GUI 캡처 사용 |
| 22~24 | Implementation 이후 Schematic, Processor 전체+주요 부분 확대, IP별 전체+확대 | 4-A 전체. routed.dcp title/manifest/export_status 연결 확인. 부족한 확대 화면은 완료로 간주하지 않음 |
| 28 | Device 탭 배치·배선 자원 분포 캡처 | 4-B-1 미확보. Utilization 수치표로 대체하지 않음 |
| 30 | Design Runs의 완료된 synth/impl 행 예시 | 4-B-2. non-project OOC라 해당 완료 행 없음. 실제 routed utilization report를 대체 후보로 보존 |
| 33 | XDC create_clock, period 10ns / 100MHz | 4-B-3a. 실제 XDC 파일 확보 |
| 37 | Design Timing Summary, WNS/WHS 음수 불가 | 4-B-3b. 원본 routed report와 수치 확인. GUI 패널 미확보 |
| 39 | Power Summary 및 On-Chip Components breakdown | 4-B-4a/b. 원본 routed report 및 기존 표 확보. 실제 Vivado Power GUI 미확보 |

해당 페이지의 원본 렌더는 `reference_pages/guide_*.png`에 있다. 강의 Reuse 참고 PNG 2종과 공동 DOCX의 기존 내장 도식도 비교했다. DOCX는 ZIP/XML 및 내장 이미지만 읽었으며 최종 페이지 편집·레이아웃 변경은 하지 않았다.

## 최신 RTL / 기존 결과의 연결

검사 결과는 source_checks.json에 보존한다.

- 최종 BMEM `source_hashes.json`에 기록된 RTL **32/32**가 현재 파일과 일치.
- 최종 routed raw report **10/10**, 기존 GUI manifest PNG **41/41**가 저장 SHA와 일치.
- 체크포인트 SHA `aaa85326d75d57f3ebe964e3cb75cff8e07a213e12fc967bf6f8b2988e3133bd` 일치. 원본 모델과 데이터셋 변경 없음.
- 현재 작업 기준 HEAD `afd807572fb1f17620b9e6b38d9d84c9c0ab20ba`, branch `final-project/m0-m8-20261203`. 과거 도구 실행 HEAD는 원본 manifest에 별도 보존되어 있다. 새 실행 결과로 날짜/도구 버전을 바꾸지 않음.
- 실제 사용 Python: `C:/Users/darwin5991/.conda/envs/aissd/python.exe`. 모든 Python 호출은 기존 Conda `aissd` 사용. 패키지 설치·업그레이드 없음.

## 2-B: 실제 데이터 및 HEX 대응

재생성 원본 경로:

`07_runs/npu/final_layerwise_20261207_000315_4db609/`

실행 명령:

```powershell
& 'C:/ProgramData/anaconda3/Scripts/conda.exe' run --no-capture-output -n aissd python 90_scripts/final_project/run.py prepare --mode layerwise
```

검증: `dmem.hex`, `golden.hex`, `program.asm`, `imem.hex` 4개 및 레이어별 추출 HEX 21개, **총 25/25개**의 SHA가 2026-12-03 보존 기록과 일치했다. NPZ는 ZIP 메타데이터 영향이 있으므로 NPZ 파일의 byte 동일성을 주장하지 않는다. 실제 HEX 검사는 regenerated_hex_checks.json에 있다. 앞선 작업 중간 안내의 “28개”는 집계 오기이며 최종 집계는 25개다.

| 대상 | 실제 파일의 1-based line | 확인 내용 |
|---|---:|---|
| FC2 W0 첫 두 Word / Row4 첫 두 Word | 25089~25090 / 25217~25218 | Row0, Row4 / offset0,1,128,129 |
| FC2 W1 / Row5 | 54369~54370 / 54497~54498 | 첫 Word01010F02, Bank base+0x18800 |
| FC2 W2 / Row6 | 83649~83650 / 83777~83778 | Row2, Row6와 같은 packing 규칙 |
| FC2 W3 / Row7 | 112929~112930 / 113057~113058 | Row3, Row7와 같은 packing 규칙 |
| FC2 Bias 첫8개 | 117249~117250 | F8, 4개/Word, 첫 Word10DED2BE |
| Input ID0 첫8개 | 117284~117285 | F5, pixel0→normalized−0.424213→code−14/HEX F2, Word F2F2F2F2 |
| Input 첫 nonzero 부근 추가 출력 | 117334~117335 | Input[200:208], 실제 packed Words3E15F2F2 / 010B3033 |
| Golden FC1 | 1~128 | 512개, Terminal 일부와 일치 |
| Golden FC2 | 129~160 | 128개, 첫 Word00003E17 |
| Golden FC3 | 161~163 | FFFAECC2 / 35C4DFFB / 000002EF, 마지막 두 byte zero padding |
| ARGMAX | 164 | 00000007 |

FC2 Weight Terminal은 실제 FP32 8×8, decoded FXP+8-bit HEX 8×8, Bank별 두 Row의 32-bit packing을 분리해 모두 보존한다. Bias는 별도 Terminal, Input은 첫8개와 첫 nonzero 부근 추가 예시, Golden은 FC1/FC2 일부·FC3 전체10개·padding·ARGMAX를 표시한다. 실제 출력 텍스트는 `terminal_text/`, 실제 HEX 파일 복사본은 `data/`에 있다. HEX를 이미지로 재구성하지 않는다.

HEX 파일은 binary가 아니라 32-bit HEX Word를 한 줄에 하나씩 기록한 ASCII 파일이다. Vim에서 실제 줄 번호와 실제 파일 내용을 표시했다. 전용 binary HEX Editor 화면은 확보하지 않았으며, HxD 같은 전용 앱을 설치하지 않았다. VS Code의 분리된 GUI 실행은 시간초과, IDLE은 Tcl 초기화 실패로 중단하고 설치된 Vim을 사용했다. 실패 로그와 생성된 프로필은 repository의 ignored `99_build/report_figure_capture_20261207/` 안에만 남겼다.

## 3-A~C: 기존 파형의 정확한 사용 범위

- 원본 실제 GUI PNG는 수정·합성·crop 없이 복사했다. `.wcfg`를 `presets/`에 보존했다. 설정 파일만으로 새로운 파형 데이터가 생기는 것은 아니다.
- FC1 Input: DMEM base0x1007288C→SRAM A base0x80000000, 첫 WordF2F2F2F2. Weight W0 첫 Word는 FC1 00060201, FC2 1E020F0C, FC3 FDD2DEFC이다. 현재 DMA 캡처는 source 주소/데이터와 destination base·write_valid 중심이다. **SRAM 측 실제 write enable/address/data 전부의 동시 대응은 추가 캡처 필요**하다.
- FC2 Input 후보는 FC1 마지막 B Word127 write와 FC2 첫 B Word0 read를 보여준다. FC3 Input 후보는 FC2 마지막 A Word31 write와 FC3 첫 A Word0 read이다. 같은 Bank 재사용 근거로는 유효하지만 **동일 주소·Word 대응 증빙으로 완료 처리하지 않는다.**
- FC1 group: last read c101333, gap c101334, next read c101335, Bias/Result c101338, output write c101339. 같은 edge의 Result capture와 다음 Bias load가 별도 Register를 사용한다는 RTL과 일치한다.
- 최종 read→write: FC1 c126352→c126358, FC2 c147483→c147489, FC3 c148460→c148466. 기존 25222/4134/105 cycles 자료와 연결.
- 기존 XSim 로그에는 FC1/FC2/FC3 **각 첫8개** expected/actual만 있다. 전체 비교 요약은 512/512, 128/128, FC3 logical10/10+pad2/2, ARGMAX7 일치이다. FC3 index8/9와 padding 개별 actual 값을 Golden에서 가져와 채우지 않았다. 따라서 3-C-5는 전체10개 개별 비교표 요건이 남는다.
- `NPU_EXTERNAL_PASS`는 과거 실행 결과다. 현재 재생성 자료와 동일한 HEX SHA는 확인했지만 새 RTL 시뮬레이션 PASS로 표시하지 않는다.

## 4-A/B: 실제 구현 결과와 남은 GUI

- 최종 대상: Vivado **2025.2**, `accelerator_top`, `xc7a100tcsg324-1`, BMEM M6, OOC, 10.000ns/100MHz.
- LUT3502, FF1179, RAMB36=104, RAMB18=11, BRAM=109.5/135 tiles, DSP0.
- WNS **+0.470ns**, WHS **+0.161ns**, TNS/THS0. 원본 report는 `Design State: Routed`. OOC 내부 경로 기준이며 입력216/출력75개 I/O delay 미설정이므로 보드 타이밍 완료를 뜻하지 않는다.
- Power0.127W=dynamic0.038+static0.089W. Clocks0.009/Logic0.009/Signals0.013/BRAM0.007W, confidence Medium, simulation activity 없음. routed vectorless/default activity 추정이며 보드 측정값이 아니다.
- Schematic GUI title과 manifest는 최종 `routed.dcp`를 지정한다. IP 외곽 심볼 PDF(`*_context`)와 IP 내부 full-view/GUI 확대를 함께 넣었다. 외곽 심볼 한 개만으로 IP 내부 회로 전체를 보여준 것으로 취급하지 않는다.
- 실제 Device 캡처 없음. 전체 Processor의 특정 영역 추가 확대도 부족하다.
- 기존 resource/timing/power PNG는 **실제 리포트를 다시 그린 요약표**다. 실제 GUI 화면으로 사용하지 않고 별도 후보로 명확히 표시한다. 원본 `.rpt`/XDC는 `source_reports/`에 그대로 복사했다. 파일 편집기 화면은 실제 파일 GUI 증빙이지만 Vivado의 Design Timing Summary/Power 패널과는 구별한다.
- non-project OOC 실행에는 완료된 Design Runs 행이 없다. 실제 utilization report의 편집기 화면은 대체 후보이며, 가이드30페이지 예시와 형식이 다르다. 없는 Design Runs 행을 만들지 않았다.
- 기존 공동 DOCX 내장 PNG17개도 원본 그대로 확인했다. Memory/MAC/Accumulator 도식은 보존 evidence와 같거나 유사하다. DOCX의 추가 Schematic 일부는 창 제목이 없고 inferred 메모리 심볼을 포함해 final BMEM Implementation 이후 결과임을 확정할 수 없어 최종 routed 캡처 대신 채택하지 않았다. 비교 contact sheet와 원문 텍스트는 `checks/docx_*`에 있다.

## 5-A/5-C: 강의 정의 및 초안 범위

- `reuse_01.png`는 8 iCh×2 oCh 예시에서 Input Spatial2 / Output Spatial8을 사용한다. 따라서 강의의 Output Spatial은 같은 Output/PSUM으로 합쳐지는 동시 reduction 개수이다. 현재는 Input Spatial4 / Weight Spatial1 / Output(PSUM) Spatial4, Temporal1/1/(K/4)이다. **네 최종 Output을 서로 공유한다는 의미가 아니다.**
- `reuse_02.png`의 Output Stationary 설명(PSUM read/write 감소, 같은 누산 상태에 서로 다른 input/weight 수용)과도 대조했다.
- Roofline은 기존 합의 수치만 사용했다. Peak16MACs/cycle, 내부 Operand20B/cycle, ridge0.8MACs/B, AI468224/585600≈0.799563, 기존 처리량468224/29461≈15.8930MACs/cycle. Bias/Output은 별도 경로라 이 공급량에서 제외한다. 외부 DMA 또는 전체 시스템 Roofline과 혼동하지 않는다.
- Batch 예시는 Weight Banks 공유→Batch별 Activation/MAC/Accumulator 복제 구조이며 미구현 제안이다. 새 성능 분석·구조 구현은 하지 않았다.

## 원본 복구가 필요한 항목

1. `99_build/final_project/bmem_m6/routed.dcp` (기록 SHA `b73449f9f44107de9a83eb535742717e0cb2c0832e423b36c4b96f8b690e35b9`): Device, 실제 Timing/Power 패널 및 부족한 Schematic 확대.
2. `07_runs/npu/final_layerwise_20261203_074932_230104/logs/controls_capture_final/wave.wdb` (기록 SHA `ba41b3019331ded22febabf840d5a734b5436bdeb8d687ad50d8d1f274098a90`): SRAM read/write 신호 추가, FC2/3 동일 Word 대응.
3. 같은 run의 `output/results.hex` 또는 `combined_raw.hex`: FC3 전체10개 개별 actual 비교 출력 보강. Golden과 일치한 전체 dump SHA는 원본 비교 JSON에 남아 있으나 파일 자체는 미확보.
4. 요청한 `AISSD_project-1(3).pdf`: 현재 로컬39페이지 가이드와 정확히 같은 버전인지 최종 확인.

현재 과거 실행 경로의 Vivado2025.2/BMEM IP/WDB/DCP가 없다. 로컬에서는 `C:/Xilinx/2025.1/Vivado/bin/vivado.bat`만 별도 확인했다. 최종2025.2 BMEM 결과를 대체하는 재생성이나 새 검증 프로젝트를 만들지 않고 이번 작업을 제한했다. 10,000장 Accuracy는 요청대로 보류한다.

## 재현·검토 명령

```powershell
& 'C:/ProgramData/anaconda3/Scripts/conda.exe' run --no-capture-output -n aissd python 00_docs/final_project/figure_preparation_20261207/scripts/prepare.py --run 07_runs/npu/final_layerwise_20261207_000315_4db609
& 'C:/ProgramData/anaconda3/Scripts/conda.exe' run --no-capture-output -n aissd python 00_docs/final_project/figure_preparation_20261207/scripts/capture_real_windows.py --mode console
& 'C:/ProgramData/anaconda3/Scripts/conda.exe' run --no-capture-output -n aissd python 00_docs/final_project/figure_preparation_20261207/scripts/capture_real_windows.py --mode vim
& 'C:/ProgramData/anaconda3/Scripts/conda.exe' run --no-capture-output -n aissd python 00_docs/final_project/figure_preparation_20261207/scripts/prepare.py --catalogue-only
```

캡처는 이 작업이 연 창만 Win32 PrintWindow로 저장한다. GUI 캡처는 편집·합성하지 않는다. 기존 사용자 창·desktop 전체는 캡처하지 않는다. GUI 실행용 프로필·진단 로그는 ignored `99_build/report_figure_capture_20261207/`에만 남긴다. 생성 패키지 외 기존 사용자 수정·untracked 파일은 유지하고 commit/push는 하지 않는다.
