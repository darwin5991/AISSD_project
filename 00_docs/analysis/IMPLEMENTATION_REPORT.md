# 최종 FPGA 구현 결과

- Vivado2025.2 / xc7a100tcsg324-1 / OOC accelerator_top / 10.000ns / 100MHz
- flatten rebuilt / threads6 / opt→place→phys_opt→route; timing 예외·clock 완화 없음
- 논리 RTL commit `52edf1a`; simulation 및 route source SHA-256 일치
- [실측 JSON](<../../09_results/provenance/implementation_metrics.json>) / [BMEM source bytes](<../../09_results/provenance/bmem_source_hashes.json>)

| 항목 | M5 inferred memory | M6 최종 BMEM |
|---|---:|---:|
| LUT | 3812 | 3502 |
| FF | 1177 | 1179 |
| RAMB36 / RAMB18 | 104 / 11 | 104 / 11 |
| BRAM tile /135 | 109.5 /81.11% | 109.5 /81.11% |
| DSP /240 | 0 | 0 |
| WNS /TNS ns | +0.396 /0 | +0.470 /0 |
| WHS /THS ns | +0.122 /0 | +0.161 /0 |
| Setup /hold failing paths | 0 /0 | 0 /0 |
| Fully routed /routable nets | 6156 /6156 | 5494 /5494 |
| Routing errors | 0 | 0 |
| Routed total power W | 0.117 | 0.127 |
| Dynamic /static W | 0.028 /0.089 | 0.038 /0.089 |

- SRAM logical470428B와 물리109.5tiles 구분. 두 방식 모두 BRAM, FF SRAM 가정 없음.
- BMEM은 과제 BMEM 요구 충족 및 explicit IP 설정·재현 목적; 전력 감소로 홍보하지 않음.
- power는 routed 이후 / functional source gate 이후, vectorless/default activity, confidence Medium. Simulation Activity File `---`.
- final breakdown W: clocks0.009 / slice logic0.009 / signals0.013 / blockRAM0.007 / static0.089.

## 실제 timing 범위와 한계

- final constrained endpoints4367; WNS+0.470/WHS+0.161; WPWS4.020/TPWS0.
- no_clock0 / unconstrained_internal_endpoints0 / loops0 / multiple_clock0.
- no_input_delay216 / no_output_delay75: OOC 외부 command·DMEM·reset board timing 미검증.
- Critical setup: `u_gemm/output_shift_reg[3]` → A BMEM `DIBDI[15]`; path8.709ns (logic2.455 / route6.254), logic levels9.
- no negative slack. Worst path 상세: raw, schematic.

## DRC / 도구 경고

- 최종 default DRC: Warning43건 (도구 rule limit 적용): CFGBVS-1 1 / CHECK-3 2 / REQP-1839 20 / REQP-1840 20.
- async-reset control이 BRAM address/enable 등에 연결: reset 전환 시 physical memory corruption 가능성은 기본 STA 분석 범위 밖. RTL reset access suppress 및 포트 계약 테스트와 별개 한계.
- 외부 board configuration voltage/pins 미지정. OOC라 connectivity DRC 전체 검사를 수행하지 않음.
- 위 warning을 숨기기 위한 XDC exception/DRC severity 변경 없음.
- IP generation에서 synth_ip project-mode critical warning 발생; 도구는 4IP 실제 OOC synth_design/DCP 생성을 완료했고 최종 core routing 성공. 원본 log 보존.

## Raw 결과물

| 대상 | 실제 로컬 경로 |
|---|---|
| 마지막 정상 inferred anchor | local commit `a553943` |
| inferred logs/reports/synth+routed DCP | `99_build/final_project/inferred_m5/` |
| 최종 BMEM logs/reports/synth+routed DCP | `99_build/final_project/bmem_m6/` |
| 최종 BMG XCI/simulation/synthesis/IP DCP | `99_build/final_project/bmem_ip_v2/ip/bmem_{196,128,29280,163}/` |
| 최종 source-review GUI project | `99_build/final_project/bmem_m6/gui_project/final_accelerator.xpr` |
| 실제 tool export | `00_docs/final_project/evidence/04_implementation/schematics/` |
| tracked compact raw reports | `00_docs/final_project/evidence/04_implementation/{inferred,bmem}/` |

- GUI project는 source review/reproduction용; 확정 구현은 non-project routed DCP. Design Runs 완료 row 없음.
- 실제 GUI 캡처: schematic12종·waveform29종, source SHA와 재현 설정 확보.
- 잔여 캡처 가이드: Device / Timing·Power / XDC / terminal. Design Runs 완료 row는 non-project flow에서 없음.

## 재현 (현재 source, 새 출력 디렉터리)

```powershell
conda run -n aissd python 90_scripts/final_project/generate_bmem.py bmem_ip_reproduce
conda run -n aissd python 90_scripts/final_project/build_fpga.py all --run 99_build/final_project/bmem_reproduce --memory bmem --ip 99_build/final_project/bmem_ip_v2 --functional-runs 07_runs/npu/final_layerwise_20261203_074932_230104 07_runs/npu/final_resident_20261203_075031_dccd5f --timeout 1800
```

- 두 번째 명령은 확정 IP 및 확정 functional runs 사용; 새 IP 경로를 사용하면 동일 설정/source 검증 및 새 functional evidence 갱신.
- `all`은 synth/implement/power/project 순서; 실패 시 해당 stage만 실행, out directory 재생성/삭제 금지.
- inferred 원형 재현은 `a553943` 별도 checkout에서 기존 M5 명령; 현재 USE_BMEM 미정의도 inferred body 보존.
