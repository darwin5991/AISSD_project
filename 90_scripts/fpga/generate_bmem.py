
# Resolve shared tooling by repository role when this file is invoked directly.
import sys as _sys
from pathlib import Path as _Path
_repo = next(p for p in _Path(__file__).resolve().parents if (p / '04_rtl').is_dir())
for _role in ('program', 'simulation', 'scenarios', 'verification', 'analysis', 'fpga'):
    _sys.path.insert(0, str(_repo / '90_scripts' / _role))
from pathlib import Path
import sys
ROOT=_repo
from simulator import command,BIN
out=ROOT/'99_build'/(sys.argv[1] if len(sys.argv)>1 else 'ip_generated');out.mkdir(parents=True,exist_ok=False)
print('BMEM_IP',out,flush=True)
text=command([BIN/'vivado.bat','-mode','batch','-source',(ROOT/'06_fpga/tcl/generate_final_bmem.tcl').as_posix(),'-log','generate.log','-journal','generate.jou','-tclargs',out.as_posix()],out,'console.log',1200)
if 'FINAL_BMEM_IP_COMPLETE' not in text:raise RuntimeError('IP generation incomplete')
print('PASS IP generation',flush=True)
