"""Measured event analysis; no expected output alteration or inference execution."""

# Resolve shared tooling by repository role when this file is invoked directly.
import sys as _sys
from pathlib import Path as _Path
_repo = next(p for p in _Path(__file__).resolve().parents if (p / '04_rtl').is_dir())
for _role in ('program', 'simulation', 'scenarios', 'verification', 'analysis', 'fpga'):
    _sys.path.insert(0, str(_repo / '90_scripts' / _role))
import argparse,csv,json,sys
from pathlib import Path
import numpy as np
ROOT=_repo
sys.path.insert(0,str(Path(__file__).parent))
from run_layerwise import save,sha,DOC

def trace(run):
    with (run/'logs/events.csv').open() as f:
        r=csv.reader(f);names=next(r)
        a=np.array([[int(v) if v.isdigit() else -1 for v in row] for row in r],dtype=np.int64)
    return {k:a[:,i] for i,k in enumerate(names)}

def analyze(run):
    run=Path(run).resolve();m=json.loads((run/'manifest.json').read_text());d=trace(run);c=d['cycle']
    measurements=json.loads((run/'measurements.json').read_text());gemm=[];dmas=[]
    for j,s in enumerate(np.flatnonzero(d['gemm_start']==1)):
        done=np.flatnonzero((d['gemm_done']==1)&(c>c[s]))[0];e=done-1
        section=(c>c[s])&(c<=c[e]);reads=np.flatnonzero(section&(d['read_en']==1))
        bias=np.flatnonzero(section&(d['bias_load']==1));results=np.flatnonzero(section&(d['result_load']==1));writes=np.flatnonzero(section&(d['out_we']==1))
        psums=np.flatnonzero(section&(d['psum_valid']==1));mac=np.flatnonzero(section&(d['mac_valid']==1))
        k=int(d['dim'][s]&1023);n=int((d['dim'][s]>>10)&1023);g=(n+3)//4;q=k//4;cycles=int(c[e]-c[s])
        gaps=int(np.sum(np.diff(c[reads])-1));prep=int(c[reads[0]]-c[s]-1);tail=int(c[e]-c[reads[-1]])
        lastreads=reads[q-1::q];firstreads=reads[::q]
        assert len(reads)==q*g and len(bias)==len(results)==len(writes)==g
        assert np.array_equal(c[mac],c[reads]+1) and np.array_equal(c[psums],c[reads]+4)
        assert np.array_equal(c[results],c[lastreads]+5) and np.array_equal(c[writes],c[lastreads]+6)
        assert np.array_equal(c[bias],np.r_[c[firstreads[0]]+1,c[lastreads[:-1]]+5])
        overlap=int(np.sum(section&(d['bias_load']==1)&(d['psum_valid']==1)))
        assert overlap==0 and prep+len(reads)+gaps+tail==cycles
        if measurements:
            timer=next(t['cycles'] for t in measurements if t['name']==f'fc{j+1}_gemm');assert timer==cycles
        item=dict(layer=f'fc{j+1}',k=k,n=n,q=q,g=g,start=int(c[s]),end=int(c[e]),done_observed=int(c[done]),
            first_read=int(c[reads[0]]),last_read=int(c[reads[-1]]),cycles=cycles,useful_macs=k*n,issued_macs=g*q*16,
            useful_ideal_cycles=(k*n+15)//16,padded_issue_cycles=g*q,prep=prep,read_issue=len(reads),group_gaps=gaps,tail=tail,residual=cycles-prep-len(reads)-gaps-tail,
            bias_load=len(bias),bias_psum_overlap=overlap,mac_valid=len(mac),psum_valid=len(psums),result_load=len(results),output_writes=len(writes),
            useful_utilization=k*n/(16*cycles),physical_issue_utilization=len(reads)/cycles,effective_gops=2*k*n/(cycles*10),
            first_group_end_read=int(c[lastreads[0]]),second_group_first_read=int(c[firstreads[1]]) if g>1 else None,
            first_next_bias=int(c[bias[1]]) if g>1 else None)
        gemm.append(item)
    dma_timers=[t for t in measurements if not t['name'].endswith('_gemm')]
    for j,s in enumerate(np.flatnonzero(d['dma_start']==1)):
        done=np.flatnonzero((d['dma_done']==1)&(c>c[s]))[0];e=done-1;words=int(d['dma_len'][s]//4);cycles=int(c[e]-c[s]);direction=int(d['dma_store'][s])
        window=(c>c[s])&(c<=c[e]);requests=window&(d['dmem_en']==1)&(d['dmem_we']==direction)
        assert int(np.sum(requests))==words and cycles==words+2
        if dma_timers:assert cycles==dma_timers[j]['cycles']
        dmas.append(dict(name=dma_timers[j]['name'] if dma_timers else f'dma_{j}',start=int(c[s]),end=int(c[e]),store=direction,bytes=words*4,words=words,cycles=cycles,
            min_cycles=words,overhead=cycles-words,effective_MBps=words*4/(cycles*10)*1000,src=int(d['dma_src'][s]),dst=int(d['dma_dst'][s])))
    a=np.flatnonzero(d['arg_start']==1)[0];end=np.flatnonzero((d['arg_done']==1)&(c>c[a]))[0]-1
    aw=(c>c[a])&(c<=c[end]);arg=dict(start=int(c[a]),end=int(c[end]),cycles=int(c[end]-c[a]),reads=int(np.sum(aw&(d['arg_read']==1))),compares=int(np.sum(aw&(d['arg_compare']==1))))
    assert arg['cycles']==13 and arg['reads']==3 and arg['compares']==10
    # E2E definitions are edge differences, with non-overlapping engine activity.
    start=int(c[np.flatnonzero(d['start']==1)[0]]);finish=int(c[np.flatnonzero(d['done']==1)[0]]-1)
    engine=sum(t['cycles'] for t in dmas+gemm)+arg['cycles'];validation=sum(t['cycles'] for t in measurements if 'validation_store' in t['name'])
    first_dma=dmas[0]['start'];inference_end=arg['end'];interval_engine=engine
    report=dict(run=run.relative_to(ROOT).as_posix(),schedule=m['schedule'],production=m.get('production',False),source_commit=m['git_head'],events_sha256=sha(run/'logs/events.csv'),
        gemm=gemm,dma=dmas,argmax=arg,program=dict(start=start,end=finish,total_cycles=finish-start,
        engine_cycles=engine,nonengine_cycles=finish-start-engine,validation_store_cycles=validation,
        validation_store_bytes=sum(t['bytes'] for t in measurements if 'validation_store' in t['name']),
        command_interval_start=first_dma,command_interval_end=inference_end,command_interval_cycles=inference_end-first_dma,
        command_interval_nonengine=inference_end-first_dma-interval_engine))
    save(run/'cycle_analysis.json',report)
    for key in ('gemm','dma'):
        with (run/f'{key}_analysis.csv').open('w',newline='',encoding='utf-8') as f:
            w=csv.DictWriter(f,fieldnames=list(report[key][0]));w.writeheader();w.writerows(report[key])
    print(json.dumps(report,indent=2));return report

def write_docs(reports):
    folder=DOC/'analysis';folder.mkdir(parents=True,exist_ok=True)
    layer=next(r for r in reports if r['schedule']=='layerwise');resident=next((r for r in reports if r['schedule']=='resident'),None)
    rows=['| Layer | K/N | 유효 MAC | issue MAC | 이상 최소 | padded issue | PREP | 그룹 공백 | tail | 실측 | 유효 활용률 | 물리 발행률 | GOPS |',
          '|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|']
    for v in layer['gemm']:
        rows.append(f'| {v["layer"]} | {v["k"]}/{v["n"]} | {v["useful_macs"]} | {v["issued_macs"]} | {v["useful_ideal_cycles"]} | {v["padded_issue_cycles"]} | {v["prep"]} | {v["group_gaps"]} | {v["tail"]} | {v["cycles"]} | {v["useful_utilization"]:.4%} | {v["physical_issue_utilization"]:.4%} | {v["effective_gops"]:.4f} |')
    md=['# Cycle 분석: 실제 RTL 이벤트 / PERF_COUNT',
        '- 100 MHz (10 ns); 1 MAC = 2 OP. 엔진 start 수락 S 제외, 최종 write E 포함; cycle = E−S.',
        '- CSV는 posedge 직전 신호 샘플. done=1 관측은 E+1; E=done 관측−1. time_ns 열의 `$time %t` 값은 ps 단위이므로 /1000하여 ns 변환.',
        '- 근거: `04_rtl/controller/gemm_controller.sv` read_en/last_input/next_bias 및 delay_line 1/5/6; `mac_array` valid 3단, accumulator는 유효 psum을 다음 edge에 소비.',
        '- 외부 PERF_COUNT 값과 event E−S 전부 일치. 기능 결과는 외부 DMEM Golden/Python으로 별도 검증.',
        '\n## GEMM 배타적 issue 기준 partition\n',*rows,
        '\n- G=ceil(N/4), Q=K/4; E−S = PREP 1 + GQ issue + (G−1) read 공백 + tail 6 = GQ+G+6; residual=0.',
        '- 첫 read=S+2; last read=S+GQ+G; 마지막 output write=last read+6.',
        '- R read → R+1 MAC 입력 → R+3 뒤 psum valid → R+4 accumulator 소비 → last R+5 result capture/next bias → last R+6 output write.',
        '- MAC/accumulation/result write는 issue와 중첩: 별도 cycle로 중복 합산하지 않음.',
        '- 그룹 사이 read 공백은 G−1개; bias load는 G개. 최초 bias load는 첫 MAC 입력과 겹침. `bias마다 추가 1-cycle stall` 주장은 부정확.',
        '- 후속 bias load=이전 그룹 last read+5; 이 edge의 psum_valid=0. 모든 layer bias/psum 겹침=0. 첫/마지막/연속 그룹 경계 이벤트를 직접 확인.',
        '- FC3: useful ideal 80 vs padded issue 96, padding 환산 16 cycle; 실제 stall로 부르지 않음. 실제 nonissue는 1+2+6=9 cycle.',
        '\n## DMA 측정\n',
        '- 고정 32-bit/edge; N words read S+1..S+N, capture R+1, write R+2, E=S+N+2. 정상 양방향 N+2, command별 overhead 2.',
        '| 명령 | bytes | 최소 cycles | 실측 | overhead | MB/s |','|---|---:|---:|---:|---:|---:|']
    for t in layer['dma']:md.append(f'| {t["name"]} | {t["bytes"]} | {t["min_cycles"]} | {t["cycles"]} | {t["overhead"]} | {t["effective_MBps"]:.3f} |')
    md+=['\n## 전체 프로그램 및 측정 구간\n','- ARGMAX: 3 word read + 10 byte compare = 13 cycles; PERF timer 제외.',
        '- 아래 프로그램은 Golden 검증 STORE 3개와 명령별 timer 기록 포함. 순수 추론 latency로 오인 금지.',
        '| 스케줄 | Start→END | engine 합 (ARGMAX 포함) | 비엔진 (scalar/CSR/timer/IC) | 검증 STORE | 순수 엔진 합 (검증 STORE 제외) |',
        '|---|---:|---:|---:|---:|---:|']
    for r in reports:
        p=r['program'];label=r['schedule']+(' 순수 추론' if r.get('production') else ' 검증/계측');md.append(f'| {label} | {p["total_cycles"]} | {p["engine_cycles"]} | {p["nonengine_cycles"]} | {p["validation_store_cycles"]} | {p["engine_cycles"]-p["validation_store_cycles"]} |')
    md += ['- 위 순수 엔진 합에는 모델 LOAD 포함; resident warm input+GEMM+ARGMAX 엔진 합=198+29461+13=29672 cycle.',
        '- 순수 추론 프로그램은 validation STORE/TSTART/TSTOP/CSRR/timer SW 제거, ARGMAX SW만 수행. 별도 실제 실행/ARGMAX 비교 통과.',
        '- 순수 cold E2E: layerwise147676 cycle=1.47676 ms (engine146985+control691), resident147406=1.47406 ms (engine146965+control441). 검증/계측 추가 overhead 각각917/607 cycle.',
        '- resident 모델 적재 이후 관측 구간: input LOAD 수락→ARGMAX 마지막 비교29915 cycle, →END29928 cycle. 별도 warm reset 실행이 아닌 실제 cold 프로그램 내 segment.',
        '- layer-wise는 동일 총 파라미터 bytes를 15 DMA로 전송, resident는 5 DMA. 같은 1장 cold 실행에서 명령 overhead 차이 20 engine cycle.',
        '\n## 파형 / 원시 수치\n']
    for r in reports:md.append(f'- `{r["run"]}`: logs/events.csv, logs/wave.wdb, wave.wcfg, wave.vcd, cycle_analysis.json, gemm_analysis.csv, dma_analysis.csv; source `{r["source_commit"]}`.')
    (folder/'CYCLE_ANALYSIS.md').write_text('\n'.join(md)+'\n',encoding='utf-8')

def main():
    p=argparse.ArgumentParser();p.add_argument('runs',nargs='+');p.add_argument('--write-docs',action='store_true');a=p.parse_args()
    results=[analyze(Path(r)) for r in a.runs]
    if a.write_docs:write_docs(results)
if __name__=='__main__':main()
