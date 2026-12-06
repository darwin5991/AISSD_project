"""Final explicit port/control WDB, without architectural arrays; same inputs."""

# Resolve shared tooling by repository role when this file is invoked directly.
import sys as _sys
from pathlib import Path as _Path
_repo = next(p for p in _Path(__file__).resolve().parents if (p / '04_rtl').is_dir())
for _role in ('program', 'simulation', 'scenarios', 'verification', 'analysis', 'fpga'):
    _sys.path.insert(0, str(_repo / '90_scripts' / _role))
import sys,json
from pathlib import Path
ROOT=_repo
sys.path.insert(0,str(Path(__file__).parent))
from run_layerwise import command,BIN,wave_objects,sha
for name in sys.argv[1:]:
    run=Path(name).resolve();m=json.loads((run/'manifest.json').read_text());sim=json.loads((run/'logs/simulator_sources.json').read_text());b=Path(sim['build'])
    for p,h in sim['sources'].items():
        if sha(ROOT/p)!=h:raise ValueError('stale simulation source '+p)
    out=run/'logs/controls_capture_final';out.mkdir(exist_ok=False);objects=' '.join(wave_objects())
    tcl=out/'capture.tcl';tcl.write_text('\n'.join(['log_wave '+objects,'add_wave '+objects,f'save_wave_config {(out/"wave.wcfg").as_posix()}',f'open_vcd {(out/"wave.vcd").as_posix()}','log_vcd '+objects,'run all','close_vcd','quit'])+'\n')
    values=dict(IMEM=(run/'input/imem.hex').as_posix(),DMEM=(run/'input/dmem.hex').as_posix(),GOLDEN=(run/'input/golden.hex').as_posix(),OUTPUT=(out/'results.hex').as_posix(),TRACE=(out/'events.csv').as_posix(),IMEM_WORDS=m['imem_words'],DMEM_WORDS=m['initial_words'],DUMP_BASE=m['dump']['base'],DUMP_WORDS=m['dump']['words']+len(m['timers']),LIMIT=300000)
    args=[BIN/'xsim.bat','npu_snapshot','-tclbatch',tcl.as_posix(),'-wdb',(out/'wave.wdb').as_posix(),'-onerror','quit']
    for k,v in values.items():args+=['-testplusarg',f'{k}={v}']
    text=command(args,b,'controls_'+run.name+'.log',600);(out/'xsim.log').write_text(text)
    assert 'NPU_EXTERNAL_PASS' in text
    assert sha(out/'results.hex')==sha(run/'output/combined_raw.hex')
    assert sha(out/'events.csv')==sha(run/'logs/events.csv')
    print('CONTROL_CAPTURE_PASS',run,flush=True)
