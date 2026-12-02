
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
out=ROOT/'99_build/final_project/gui_probe';out.mkdir(parents=True,exist_ok=True)
print(command([BIN/'vivado.bat','-mode','batch','-source',(ROOT/'90_scripts/report/gui_probe.tcl').as_posix(),'-log','probe.log','-journal','probe.jou'],out,'console.log',120))
