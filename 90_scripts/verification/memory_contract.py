"""Compare inferred and BMG ports for latency/enable/write/reset retention."""

# Resolve shared tooling by repository role when this file is invoked directly.
import sys as _sys
from pathlib import Path as _Path
_repo = next(p for p in _Path(__file__).resolve().parents if (p / '04_rtl').is_dir())
for _role in ('program', 'simulation', 'scenarios', 'verification', 'analysis', 'fpga'):
    _sys.path.insert(0, str(_repo / '90_scripts' / _role))
from pathlib import Path
import sys,uuid
ROOT=_repo
from simulator import command,BIN
ip=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else ROOT/'99_build/final_project/bmem_ip_v2'
out=ROOT/'99_build/final_project'/('memory_contract_'+uuid.uuid4().hex[:8]);out.mkdir(parents=True)
files=[ROOT/'04_rtl/memory'/n for n in ('single_port_bram.sv','bmem_single_port.sv')]
files += [ip/'ip/bmem_196/simulation/blk_mem_gen_v8_4.v']
files += [ip/f'ip/bmem_{d}/sim/bmem_{d}.v' for d in (196,128,29280,163)]
files += [ROOT/'05_tb/system/tb_bmem_contract.sv']
command([BIN/'xvlog.bat','--sv']+[p.as_posix() for p in files],out,'compile.log')
command([BIN/'xelab.bat','tb_bmem_contract','-s','memory_snapshot','--timescale','1ns/1ps'],out,'elaborate.log')
text=command([BIN/'xsim.bat','memory_snapshot','-runall','-onerror','quit'],out,'simulate.log')
if 'BMEM_ALL_CONTRACT_PASS' not in text:raise RuntimeError('memory contract incomplete')
print(text);print('MEMORY_CONTRACT',out)
