"""Owned XSim subprocesses, bounded timeouts, unique build directories."""

# Resolve shared tooling by repository role when this file is invoked directly.
import sys as _sys
from pathlib import Path as _Path
_repo = next(p for p in _Path(__file__).resolve().parents if (p / '04_rtl').is_dir())
for _role in ('program', 'simulation', 'scenarios', 'verification', 'analysis', 'fpga'):
    _sys.path.insert(0, str(_repo / '90_scripts' / _role))
import os,subprocess,json,hashlib
from pathlib import Path
from model_loader import ROOT
BIN=Path('D:/AMDDesignTools/2025.2/Vivado/bin')
def sources(full=True):
    if full is not True:
        raise ValueError('Integrated accelerator uses the complete system testbench')
    files = [ROOT/p for p in ['05_tb/common/isa/npu_isa_pkg.sv', '05_tb/common/isa/csr_file.sv', '05_tb/common/isa/instruction_controller.sv', '05_tb/common/isa/instruction_decoder.sv', '05_tb/common/isa/perf_timer.sv', '05_tb/common/isa/register_file.sv', '05_tb/common/isa/scalar_alu.sv', '04_rtl/accelerator_top.sv', '04_rtl/accumulator_postprocess/accumulator32.sv', '04_rtl/accumulator_postprocess/accumulator_lane.sv', '04_rtl/accumulator_postprocess/accumulator_postprocess.sv', '04_rtl/accumulator_postprocess/accumulator_update.sv', '04_rtl/accumulator_postprocess/arithmetic_rshift32.sv', '04_rtl/accumulator_postprocess/bias_align.sv', '04_rtl/accumulator_postprocess/pack_int8x4.sv', '04_rtl/accumulator_postprocess/postprocess_lane.sv', '04_rtl/accumulator_postprocess/relu32.sv', '04_rtl/accumulator_postprocess/saturate32_to8.sv', '04_rtl/accumulator_postprocess/sign_extend8_to32.sv', '04_rtl/accumulator_postprocess/signed_shifter32.sv', '04_rtl/common/delay_line.sv', '04_rtl/common/register_en.sv', '04_rtl/common/signed_adder32.sv', '04_rtl/controller/argmax_engine.sv', '04_rtl/controller/argmax_tracker.sv', '04_rtl/controller/argmax_unit.sv', '04_rtl/controller/argmax_update.sv', '04_rtl/controller/byte_select4.sv', '04_rtl/controller/dma_controller.sv', '04_rtl/controller/gemm_controller.sv', '04_rtl/controller/signed_compare8.sv', '04_rtl/controller/unpack_int8x4.sv', '04_rtl/mac_array/adder_tree4.sv', '04_rtl/mac_array/dot_product4.sv', '04_rtl/mac_array/mac_array.sv', '04_rtl/mac_array/signed_multiplier8.sv', '04_rtl/memory/bmem_single_port.sv', '04_rtl/memory/npu_memory_wrapper.sv', '04_rtl/memory/single_port_bram.sv', '05_tb/common/dmem_port_mux.sv', '05_tb/system/npu_tester.sv', '05_tb/system/npu_top.sv']]
    return files
def environment(build):
    env=os.environ.copy(); env['XILINX_LOCAL_USER_DATA']='no'
    for key in ('APPDATA','TEMP','TMP'):
        p=build/key.lower();p.mkdir(parents=True,exist_ok=True);env[key]=p.as_posix()
    return env
def command(args,build,log,timeout=600):
    # .bat tools require Windows command processing; list2cmdline quotes local paths.
    with (build/log).open('w') as f:
        cmd=' '.join(('"'+str(a)+'"') if '=' in str(a) else subprocess.list2cmdline([str(a)]) for a in args)
        process=subprocess.Popen(cmd,cwd=build,env=environment(build),stdout=f,stderr=subprocess.STDOUT,creationflags=subprocess.CREATE_NEW_PROCESS_GROUP)
        try:
            code=process.wait(timeout=timeout)
        except subprocess.TimeoutExpired:
            # Terminate only this owned invocation and its child tool processes.
            subprocess.run(['taskkill','/PID',str(process.pid),'/T','/F'],stdout=f,stderr=subprocess.STDOUT,check=False)
            process.wait(timeout=30)
            (build/(log+'.command.json')).write_text(json.dumps(dict(args=[str(a) for a in args],status='TIMEOUT',timeout_seconds=timeout),indent=2))
            raise
    (build/(log+'.command.json')).write_text(json.dumps(dict(args=[str(a) for a in args],exit_code=code),indent=2))
    text=(build/log).read_text(errors='replace')
    if code or any(x in text for x in ('ERROR:','FATAL_ERROR:','Fatal:','FATAL:')): raise RuntimeError(f'tool failed {build/log}')
    return text
def compile_sim(build,full=True):
    build=Path(build).resolve();build.mkdir(parents=True,exist_ok=False)
    files=sources(full)+[ROOT/p for p in ('05_tb/common/external_imem.sv','05_tb/common/external_dmem.sv','05_tb/system/tb_npu_top.sv')]
    args=[BIN/'xvlog.bat','--sv']+([] if full else ['-d','SCALAR_ONLY'])+[p.as_posix() for p in files]
    command(args,build,'compile.log')
    command([BIN/'xelab.bat','tb_npu_top','-s','npu_snapshot','--timescale','1ns/1ps'],build,'elaborate.log')
    (build/'source_hashes.json').write_text(json.dumps({str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in files},indent=2))
    return build
def simulate(build,run,imem_words,dmem_words,dump_base,dump_words,limit=2000000,timeout=600):
    build=Path(build).resolve();run=Path(run).resolve()
    args=[BIN/'xsim.bat','npu_snapshot','-runall','-onerror','quit']
    values=dict(IMEM=(run/'input/imem.hex').as_posix(),DMEM=(run/'input/dmem.hex').as_posix(),OUTPUT=(run/'output/results.hex').as_posix(),IMEM_WORDS=imem_words,DMEM_WORDS=dmem_words,DUMP_BASE=dump_base,DUMP_WORDS=dump_words,LIMIT=limit)
    for k,v in values.items():args+=['-testplusarg',f'{k}={v}']
    log='simulate_'+run.name+'.log';text=command(args,build,log,timeout)
    (run/'logs/xsim.log').write_text(text)
    if 'NPU_EXTERNAL_PASS' not in text:raise RuntimeError('no TB pass '+str(build/log))
