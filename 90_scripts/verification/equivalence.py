"""Assert byte-exact programs/data/output/control trace across memory variants."""
import sys,json
from pathlib import Path
import numpy as np
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'90_scripts/scenarios'))
from run_layerwise import DOC,save,sha
r=json.loads((ROOT/'09_results/provenance/RUNS.json').read_text());pairs=[]
for mode in ('layerwise','resident','production_layerwise','production_resident'):
    a=ROOT/r['inferred_'+mode];b=ROOT/r['bmem_'+mode];files=[]
    for name in ('input/program.asm','input/imem.hex','input/dmem.hex','input/golden.hex','output/results.hex','output/timers.hex','logs/events.csv'):
        ha,hb=sha(a/name),sha(b/name)
        if ha!=hb:raise AssertionError('memory equivalence mismatch '+mode+' '+name)
        files.append(dict(file=name,sha256=ha,passed=True))
    for name in ('reference.npz','quantized.npz'):
        with np.load(a/name,allow_pickle=False) as x,np.load(b/name,allow_pickle=False) as y:
            assert x.files==y.files
            for key in x.files:np.testing.assert_array_equal(x[key],y[key])
    pairs.append(dict(mode=mode,inferred=str(a.relative_to(ROOT)),bmem=str(b.relative_to(ROOT)),files=files,arrays_equal=True))
save(DOC/'results/MEMORY_EQUIVALENCE.json',dict(passed=True,pairs=pairs))
print('MEMORY_EQUIVALENCE_PASS schedules=4 byte-identical-files=28 reference/quantized arrays identical')
