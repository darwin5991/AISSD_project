"""Final core-only OOC build with sample-0 functional/source evidence gates."""

# Resolve shared tooling by repository role when this file is invoked directly.
import sys as _sys
from pathlib import Path as _Path
_repo = next(p for p in _Path(__file__).resolve().parents if (p / '04_rtl').is_dir())
for _role in ('program', 'simulation', 'scenarios', 'verification', 'analysis', 'fpga'):
    _sys.path.insert(0, str(_repo / '90_scripts' / _role))
import argparse,json,subprocess,sys,uuid
from pathlib import Path
ROOT=_repo
from simulator import sources,command,BIN
from model_loader import sha
sys.path.insert(0,str(Path(__file__).parent))
from run_layerwise import save

def core_sources(memory):
    files=[p for p in sources() if '/isa/' not in p.as_posix() and p.name not in ('npu_top.sv','npu_tester.sv','dmem_port_mux.sv')]
    if memory=='bmem':files.append(ROOT/'04_rtl/memory/bmem_single_port.sv')
    assert all('/05_tb/' not in p.as_posix() for p in files)
    return files

def execute(stage,out,memory,ip,timeout,functional):
    if stage=='synth':
        out.mkdir(parents=True,exist_ok=False);files=core_sources(memory)
        (out/'sources.txt').write_text('\n'.join(p.as_posix() for p in files)+'\n')
        record=dict(git_head=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),memory=memory,
            part='xc7a100tcsg324-1',period_ns=10,mode='OOC',sources={str(p.relative_to(ROOT)).replace('\\','/'):sha(p) for p in files},
            constraints_sha256=sha(ROOT/'06_fpga/constraints/accelerator_top_ooc.xdc'),tcl_sha256=sha(ROOT/'06_fpga/tcl/build_final_accelerator.tcl'))
        if ip:record['ip_xci_sha256']={str(p.relative_to(ROOT)):sha(p) for p in Path(ip).resolve().glob('ip/*/*.xci')}
        save(out/'source_hashes.json',record)
    else:
        record=json.loads((out/'source_hashes.json').read_text())
        for p,h in record['sources'].items():
            if sha(ROOT/p)!=h:raise ValueError('source changed '+p)
    if stage=='power':
        route=json.loads((out/'routed_gate.json').read_text())
        if route['wns_ns']<0 or route['whs_ns']<0 or route['setup_bad_paths'] or route['hold_bad_paths']:raise ValueError('timing gate')
        checked=[]
        for path in functional:
            path=Path(path).resolve();cmp=json.loads((path/'comparison.json').read_text());m=json.loads((path/'manifest.json').read_text())
            if not cmp['passed'] or m['sample_ids']!=[0]:raise ValueError('one-image functional gate')
            sim=json.loads((path/'logs/simulator_sources.json').read_text())
            hashes={p.replace('\\','/'):h for p,h in sim['sources'].items()}
            for p,h in record['sources'].items():
                if hashes.get(p)!=h:raise ValueError('route/function source mismatch '+p)
            checked.append(dict(run=str(path),comparison_sha256=sha(path/'comparison.json'),schedule=m['schedule']))
        if {r['schedule'] for r in checked}!={'resident','layerwise'}:raise ValueError('both schedules required')
        save(out/'functional_route_gate.json',dict(route=route,functional=checked))
    print('FPGA',stage,out,flush=True)
    args=[BIN/'vivado.bat','-mode','batch','-source',(ROOT/'06_fpga/tcl/build_final_accelerator.tcl').as_posix(),'-log',stage+'.vivado.log','-journal',stage+'.jou',
        '-tclargs',ROOT.as_posix(),out.as_posix(),stage,memory,Path(ip).resolve().as_posix() if ip else '-']
    text=command(args,out,stage+'_console.log',timeout)
    if 'FINAL_'+stage.upper()+'_COMPLETE' not in text:raise RuntimeError('missing stage completion')
    print('PASS',stage,flush=True)

def main():
    p=argparse.ArgumentParser();p.add_argument('stage',choices=['synth','implement','power','project','all']);p.add_argument('--run',required=True)
    p.add_argument('--memory',choices=['inferred','bmem'],default='inferred');p.add_argument('--ip');p.add_argument('--timeout',type=int,default=1800);p.add_argument('--functional-runs',nargs='*',default=[])
    a=p.parse_args();out=Path(a.run).resolve()
    for stage in (['synth','implement','power','project'] if a.stage=='all' else [a.stage]):execute(stage,out,a.memory,a.ip,a.timeout,a.functional_runs)
if __name__=='__main__':main()
