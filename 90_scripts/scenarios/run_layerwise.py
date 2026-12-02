"""Final-project sample-0 evidence, no accuracy or additional-operator execution."""

# Resolve shared tooling by repository role when this file is invoked directly.
import sys as _sys
from pathlib import Path as _Path
_repo = next(p for p in _Path(__file__).resolve().parents if (p / '04_rtl').is_dir())
for _role in ('program', 'simulation', 'scenarios', 'verification', 'analysis', 'fpga'):
    _sys.path.insert(0, str(_repo / '90_scripts' / _role))
import argparse,copy,csv,json,subprocess,sys,uuid
from pathlib import Path
from datetime import datetime
import numpy as np
ROOT=_repo
from scenario import Scenario
from model_loader import load,sha,LayerViewer
from reference import generate as reference
from memory_builder import build,BANKS,pack8
from assembly_generator import ASSEMBLY_OPS
from assembler import assemble,write_hex
from simulator import sources,command,BIN,simulate
from comparator import compare
DOC=ROOT/'07_runs/report'

def save(p,v):
    Path(p).write_text(json.dumps(v,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')

def wave_objects():
    # Explicit interface/control signals only; no SRAM/GPR/CSR array logging.
    top='clk rst_n start done owner dmem_en dmem_we dmem_addr dmem_wdata dmem_rdata dma_start dma_store dma_src dma_dst dma_len dma_active dma_done gemm_start gemm_active gemm_done src0 src1 dst bias dim cfg arg_start arg_src arg_len arg_done arg_result de dw da dd'
    core='read_en bias_en mac_input_valid psum_valid bias_load result_load out_we in_addr out_addr weight_addr bias_addr buf_sel in_word out_word bias_word ae aa ab'
    return ['/tb_npu_top/dut/'+n for n in top.split()]+['/tb_npu_top/dut/u_core/'+n for n in core.split()]+['/tb_npu_top/dut/u_core/u_dma/'+n for n in ('issue','read_valid','write_valid')]+['/tb_npu_top/dut/u_core/u_arg/compare']

def prepare(mode,production=False):
    # Deliberately fixed one sample; this entry point cannot launch dataset accuracy.
    s=Scenario('final_'+mode+('_inference' if production else ''),[0],['argmax'] if production else ['fc1','fc2','fc3','argmax']).validate()
    run=ROOT/'07_runs/npu'/f'{s.name}_{datetime.now():%Y%m%d_%H%M%S}_{uuid.uuid4().hex[:6]}'
    for sub in ('input','output','logs','extracted'):(run/sub).mkdir(parents=True)
    data,hashes=load(s);ref=reference(s,data);words,m=build(s,data)
    s.save(run/'scenario.json');np.savez_compressed(run/'quantized.npz',**data)
    np.savez_compressed(run/'reference.npz',**ref)
    # FP32 inspection is one image only, with no label/accuracy calculation.
    import torch
    viewer=LayerViewer();pixels,label=viewer._read_sample(0)
    x=(pixels/255-viewer.mean)/viewer.std;original={'input':x.numpy()}
    with torch.inference_mode():
        for i in range(1,4):
            l=getattr(viewer.model,f'fc{i}');original[f'fc{i}_w']=l.weight.detach().numpy()
            original[f'fc{i}_b']=l.bias.detach().numpy();x=l(x)
            if i<3:x=torch.relu(x)
            original[f'fc{i}_out']=x.numpy()
    np.savez_compressed(run/'extracted/original_fp32.npz',**original)
    golden=np.concatenate([pack8(ref[k][0]) for k in ('fc1','fc2','fc3')]+[ref['argmax'].astype('<u4')])
    write_hex(run/'input/golden.hex',golden)
    packing=[];files=[]
    for i,o in enumerate(s.ops[:3]):
        key=o['id'];g=(o['n']+3)//4;wp=np.pad(data[key+'_w'],((0,4*g-o['n']),(0,0)))
        values={'input':data['input'][0] if i==0 else ref[f'fc{i}'][0][:o['k']],
                'golden':ref[key][0],'bias':np.pad(data[key+'_b'],(0,4*g-o['n']))}
        for j in range(4):values[f'w{j}']=wp[j::4].reshape(-1)
        for name,array in values.items():
            p=run/'extracted'/f'{key}_{name}.hex';packed=pack8(array);write_hex(p,packed)
            files.append(dict(file=str(p.relative_to(run)),words=len(packed),sha256=sha(p),source='independent Python quantization/reference'))
            packing.append([key,name,','.join(str(int(v)) for v in array[:4]),f'{int(packed[0]):08x}'])
    with (run/'extracted/packing_examples.csv').open('w',newline='',encoding='utf-8') as f:
        w=csv.writer(f);w.writerow(['layer','kind','signed_bytes_0_to_3','packed_word']);w.writerows(packing)
    save(run/'extracted/files.json',files)
    timer_base=0x10000000+words.nbytes;timers=[];lines=[f'LI x6,{m["regions"]["results"]["base"]}']
    def timed(cmd,name,byte_count=0):
        if production:return [cmd]
        slot=len(timers);timers.append(dict(name=name,bytes=byte_count,address=timer_base+4*slot))
        return ['TSTART',cmd,'TSTOP','CSRR x4,PERF_COUNT',f'LI x1,{timer_base+4*slot}','SW x4,0(x1)']
    def loads(layer=None):
        code=[]
        for bank in ('W0','W1','W2','W3','Bias'):
            r=m['regions'][bank];off=0;size=r['bytes']
            if layer is not None:
                p=m['ops'][layer['id']];is_bias=bank=='Bias'
                off=4*p['bias_word' if is_bias else 'weight_word']
                size=4*((layer['n']+3)//4)*(1 if is_bias else layer['k']//4)
            # Source layer slice; destination reused at word zero in layerwise mode.
            code += [f'LI x1,{r["base"]+off}',f'LI x2,{BANKS[bank]}',f'LI x3,{size}']
            code += timed('LOAD x1,x2,x3',f'{layer["id"] if layer else "model"}_{bank}_load',size)
        return code
    if mode=='resident':lines+=loads()
    lines += [f'LI x1,{m["regions"]["images"]["base"]}',f'LI x2,{BANKS["A"]}','LI x3,784']
    lines += timed('LOAD x1,x2,x3','input_load',784)
    for o in s.ops:
        if mode=='layerwise' and o['op']=='gemm':lines+=loads(o)
        em=copy.deepcopy(m)
        if mode=='layerwise' and o['op']=='gemm':em['ops'][o['id']].update(weight_word=0,bias_word=0)
        code=ASSEMBLY_OPS[o['op']](o,em)
        if o['op']=='gemm':
            lines+=code[:-1]+timed(code[-1],o['id']+'_gemm')
            if not production:
                f=m['fields'][o['id']]
                lines += [f'LI x1,{BANKS[o["dst"]]}',f'ADDI x2,x6,{f["offset"]}',f'LI x3,{f["bytes"]}']
                lines += timed('STORE x1,x2,x3',o['id']+'_validation_store',f['bytes'])
        else:lines+=code+[f'SW x1,{m["fields"][o["id"]]["offset"]}(x6)']
    source='\n'.join(['# Final project: sample ID 0, '+mode+' schedule']+lines+['END'])+'\n'
    program=assemble(source);words=np.concatenate([words,np.full(len(timers),0xa5a5a5a5,dtype='<u4')])
    (run/'input/program.asm').write_text(source);write_hex(run/'input/imem.hex',program);write_hex(run/'input/dmem.hex',words)
    m.update(hashes,scenario=json.loads((run/'scenario.json').read_text()),schedule=mode,timers=timers,production=production,
        initial_words=len(words),imem_words=len(program),git_head=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip())
    m['files_sha256']={str(p.relative_to(run)).replace('\\','/'):sha(p) for p in [run/'reference.npz',run/'quantized.npz',run/'input/program.asm',run/'input/imem.hex',run/'input/dmem.hex',run/'input/golden.hex',run/'scenario.json']}
    save(run/'manifest.json',m);print('GENERATED',run,flush=True);return run

def compile_final(memory='inferred',ip=None):
    out=ROOT/'99_build/final_project'/('sim_'+memory+'_'+uuid.uuid4().hex[:8]);out.mkdir(parents=True)
    files=sources()+[ROOT/p for p in ('05_tb/common/external_imem.sv','05_tb/common/external_dmem.sv','05_tb/system/tb_npu_top.sv')]
    defines=['-d','FINAL_PROJECT'];libs=[]
    if memory=='bmem':
        if not ip:raise ValueError('BMEM generated directory required')
        defines+=['-d','USE_BMEM'];files+=[ROOT/'04_rtl/memory/bmem_single_port.sv']
        ip=Path(ip).resolve();files += [ip/'ip/bmem_196/simulation/blk_mem_gen_v8_4.v']
        files += [ip/f'ip/bmem_{depth}/sim/bmem_{depth}.v' for depth in (196,128,29280,163)]
    files += [ROOT/'05_tb/system/final_project_monitor.svh']
    command([BIN/'xvlog.bat','--sv','-i',(ROOT/'05_tb/system').as_posix()]+defines+[p.as_posix() for p in files if p.suffix in ('.sv','.v')],out,'compile.log')
    command([BIN/'xelab.bat','tb_npu_top','-s','npu_snapshot','--debug','all','--timescale','1ns/1ps']+libs,out,'elaborate.log')
    save(out/'source_hashes.json',{str(p.relative_to(ROOT)):sha(p) for p in files});return out

def run_sim(run,b,wave=True,golden=True):
    run=Path(run).resolve();b=Path(b).resolve();m=json.loads((run/'manifest.json').read_text())
    hashes=json.loads((b/'source_hashes.json').read_text())
    for name,digest in hashes.items():
        if sha(ROOT/name)!=digest:raise ValueError('stale simulation '+name)
    save(run/'logs/simulator_sources.json',dict(build=str(b),sources=hashes))
    values=dict(IMEM=(run/'input/imem.hex').as_posix(),DMEM=(run/'input/dmem.hex').as_posix(),OUTPUT=(run/'output/results.hex').as_posix(),
        IMEM_WORDS=m['imem_words'],DMEM_WORDS=m['initial_words'],DUMP_BASE=m['dump']['base'],DUMP_WORDS=m['dump']['words']+len(m['timers']),LIMIT=300000)
    if golden and not m.get('production'):values['GOLDEN']=(run/'input/golden.hex').as_posix()
    if wave:values['TRACE']=(run/'logs/events.csv').as_posix()
    objects=' '.join(wave_objects())
    script=['log_wave '+objects,
        'add_wave '+objects,
        f'save_wave_config {(run/"logs/wave.wcfg").as_posix()}',
        f'open_vcd {(run/"logs/wave.vcd").as_posix()}',
        'log_vcd '+objects,'run all','close_vcd','quit'] if wave else ['run all','quit']
    (run/'logs/run.tcl').write_text('\n'.join(script)+'\n')
    args=[BIN/'xsim.bat','npu_snapshot','-tclbatch',(run/'logs/run.tcl').as_posix(),'-onerror','quit']
    if wave:args+=['-wdb',(run/'logs/wave.wdb').as_posix()]
    for k,v in values.items():args+=['-testplusarg',f'{k}={v}']
    text=command(args,b,'run_'+run.name+'.log',600);(run/'logs/xsim.log').write_text(text)
    if 'NPU_EXTERNAL_PASS' not in text:raise RuntimeError('missing simulation pass')
    raw=(run/'output/results.hex').read_text();(run/'output/combined_raw.hex').write_text(raw)
    lines=raw.splitlines();count=m['dump']['words']
    (run/'output/results.hex').write_text('\n'.join(lines[:count])+'\n')
    (run/'output/timers.hex').write_text('\n'.join(lines[count:])+'\n')
    cmp=compare(run)
    if not cmp['passed']:raise AssertionError('Python comparison failed')
    timer=[dict(t,cycles=int(v,16)) for t,v in zip(m['timers'],lines[count:])]
    if len(timer)!=len(m['timers']):raise AssertionError('timer count')
    save(run/'measurements.json',timer)
    print('PASS',run,cmp['fields'],flush=True)
    return cmp

def main():
    p=argparse.ArgumentParser();p.add_argument('action',choices=['prepare','verify','simulate','compile']);p.add_argument('--mode',choices=['resident','layerwise'],default='layerwise')
    p.add_argument('--run');p.add_argument('--build');p.add_argument('--memory',choices=['inferred','bmem'],default='inferred');p.add_argument('--ip');p.add_argument('--no-wave',action='store_true');p.add_argument('--no-tb-golden',action='store_true');p.add_argument('--production',action='store_true',help='no validation STORE or timer instrumentation; ARGMAX-only output')
    a=p.parse_args()
    if a.action=='prepare':prepare(a.mode,a.production)
    elif a.action=='compile':print(compile_final(a.memory,a.ip),flush=True)
    else:
        r=prepare(a.mode,a.production) if a.action=='verify' else Path(a.run)
        b=Path(a.build) if a.build else compile_final(a.memory,a.ip)
        run_sim(r,b,not a.no_wave,not a.no_tb_golden)
if __name__=='__main__':main()
