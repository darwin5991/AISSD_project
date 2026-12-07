"""Generate GPU accuracy artifacts and run the final BMEM-backed MNIST TB."""

# Resolve shared tooling by repository role when this file is invoked directly.
import sys as _sys
from pathlib import Path as _Path
_repo = next(p for p in _Path(__file__).resolve().parents if (p / '04_rtl').is_dir())
for _role in ('program', 'simulation', 'scenarios', 'verification', 'analysis', 'fpga'):
    _sys.path.insert(0, str(_repo / '90_scripts' / _role))
import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
import time
import uuid
from pathlib import Path

import numpy as np
import torch

from model_loader import ROOT, load, sha
from scenario import Scenario
from run_verification import generate
from simulator import BIN, command, environment, sources


def save_json(path, value):
    Path(path).write_text(json.dumps(value, indent=2) + '\n', encoding='utf-8')


def hex_words(path, values):
    Path(path).write_text(''.join(f'{int(v) & 0xffffffff:08x}\n' for v in values), encoding='ascii')


def ensure_dmem_binary(run, word_count):
    run = Path(run)
    source = run/'input/dmem.hex'
    binary = run/'input/dmem.bin'
    with source.open('r', encoding='ascii') as stream:
        values = np.fromiter((int(line.strip(), 16) for line in stream if line.strip()),
                             dtype=np.uint32, count=word_count)
    if len(values) != word_count:
        raise ValueError('DMEM HEX word count')
    values.astype('>u4', copy=False).tofile(binary)
    if binary.stat().st_size != word_count*4:
        raise ValueError('DMEM binary byte count')
    save_json(run/'logs/dmem_binary.json', {
        'source_hex': str(source.relative_to(ROOT)), 'source_hex_sha256': sha(source),
        'binary': str(binary.relative_to(ROOT)), 'binary_sha256': sha(binary),
        'words': word_count, 'byte_order': 'big-endian 32-bit words for $fread into 32-bit elements',
    })
    return binary


def create_scenario(count, label):
    scenario = Scenario(f'mnist_accuracy_{label}_{count}', list(range(count)), ['argmax']).validate()
    run = generate(scenario)
    data = np.load(run/'quantized.npz', allow_pickle=False)
    labels = np.asarray(data['labels'], dtype=np.uint32)
    if len(labels) != count or np.any(labels > 9):
        raise ValueError('invalid labels from the canonical IDX loader')
    hex_words(run/'labels.hex', labels)
    return scenario, run


def evaluate_gpu(run):
    sys.path.insert(0, str(ROOT/'03_model'))
    from src.layer_view import LayerViewer
    from src.quantization import IntegerMLP, make_config

    run = Path(run)
    q = np.load(run/'quantized.npz', allow_pickle=False)
    labels = np.asarray(q['labels'], dtype=np.int64)
    if len(labels) != 10000:
        raise ValueError('GPU accuracy requires exactly 10000 labels')
    viewer = LayerViewer()
    device = torch.device('cuda')
    model = viewer.model.to(device).eval()
    raw = np.fromfile(viewer.data_root/'t10k-images-idx3-ubyte', dtype=np.uint8, offset=16)
    if raw.size != 10000*784:
        raise ValueError('MNIST test image count')
    images = torch.from_numpy(raw.reshape(10000, 784).copy()).to(device=device, dtype=torch.float32)
    images = (images/255.0 - 0.1307)/0.3081
    labels_gpu = torch.as_tensor(labels, device=device, dtype=torch.long)
    fp32_parts = []
    with torch.inference_mode():
        for start in range(0, 10000, 512):
            logits = model(images[start:start+512])
            fp32_parts.append(logits.argmax(dim=1).cpu().numpy())
    fp32 = np.concatenate(fp32_parts).astype(np.uint32)

    params = {f'fc{i}.{suffix}': getattr(model, f'fc{i}').weight.detach().cpu().numpy()
              if suffix == 'weight' else getattr(model, f'fc{i}').bias.detach().cpu().numpy()
              for i in range(1, 4) for suffix in ('weight', 'bias')}
    integer = IntegerMLP(params, device)
    config = make_config(input_frac=5, weight_frac=7, output_frac=2,
                         input_signed=True, hidden_signed=True, output_signed=True,
                         bias_frac=(9, 8, 7), output_rounding='truncate')
    # Reconstruct normalized inputs from the canonical signed F5 image codes;
    # this gives the GPU FXP path exactly the same input integers as RTL.
    fxp_x = torch.as_tensor(q['input'], device=device, dtype=torch.float32)/32.0
    fxp_parts = []
    with torch.inference_mode():
        for start in range(0, 10000, 256):
            logits = integer.forward(fxp_x[start:start+256], config)['logits']
            fxp_parts.append(logits.argmax(dim=1).cpu().numpy())
    fxp = np.concatenate(fxp_parts).astype(np.uint32)

    fp32_correct = int(np.count_nonzero(fp32.astype(np.int64) == labels))
    fxp_correct = int(np.count_nonzero(fxp.astype(np.int64) == labels))
    hex_words(run/'fp32_predictions.hex', fp32)
    hex_words(run/'fxp_predictions.hex', fxp)
    np.savez_compressed(run/'python_accuracy.npz', labels=labels.astype(np.uint8),
                        fp32_predictions=fp32.astype(np.uint8), fxp_predictions=fxp.astype(np.uint8))
    result = {
        'dataset': 'MNIST test', 'total_images': 10000,
        'fp32_correct': fp32_correct, 'fp32_accuracy_percent': 100*fp32_correct/10000,
        'fxp8_correct': fxp_correct, 'fxp8_accuracy_percent': 100*fxp_correct/10000,
        'accuracy_drop_percentage_points': 100*(fp32_correct-fxp_correct)/10000,
        'checkpoint_sha256': sha(ROOT/'03_model/checkpoints/MLP_MNIST_GPU_FINAL_BEST.pth'),
        'dataset_sha256': {p.name: sha(p) for p in viewer.data_root.glob('t10k-*-ubyte')},
        'quantization': {'input': 'signed int8 F5', 'weights': 'signed int8 F7',
                         'biases': ['signed int8 F9', 'signed int8 F8', 'signed int8 F7'],
                         'outputs': 'signed int8 F2', 'rounding': 'arithmetic right shift (truncate)',
                         'activation': 'ReLU after FC1 and FC2; FC3 signed saturate'},
        'device': torch.cuda.get_device_name(0), 'torch': torch.__version__,
    }
    save_json(run/'python_accuracy.json', result)
    return result


def compile_bmem(build):
    build = Path(build).resolve()
    build.mkdir(parents=True, exist_ok=False)
    iproot = ROOT/'99_build/pm_bmem_20261207/ip'
    models = [iproot/'bmem_196/simulation/blk_mem_gen_v8_4.v']
    wrappers = [iproot/f'bmem_{depth}/sim/bmem_{depth}.v'
                for depth in (128, 163, 196, 29280)]
    files = models + wrappers + sources() + [ROOT/'04_rtl/memory/bmem_single_port.sv'] + [
        ROOT/p for p in ('05_tb/common/external_imem.sv', '05_tb/common/external_dmem_accuracy.sv', '05_tb/system/tb_mnist_accuracy.sv')]
    command([BIN/'xvlog.bat', '--sv', '-d', 'USE_BMEM']+[p.as_posix() for p in files], build, 'compile.log', timeout=1200)
    command([BIN/'xelab.bat', 'tb_mnist_accuracy', '-s', 'npu_accuracy_snapshot',
             '--timescale', '1ns/1ps'],
            build, 'elaborate.log', timeout=1200)
    hashes = {str(p.relative_to(ROOT)).replace('\\', '/'): sha(p) for p in files if p.is_relative_to(ROOT)}
    save_json(build/'source_hashes.json', hashes)
    return build


def simulate(run, build, timeout):
    run, build = Path(run).resolve(), Path(build).resolve()
    manifest = json.loads((run/'manifest.json').read_text())
    count = len(manifest['sample_ids'])
    source = (run/'input/program.asm').read_text()
    instructions = [line.strip() for line in source.splitlines()
                    if line.strip() and not line.lstrip().startswith('#')]
    if (manifest['sample_ids'] != list(range(count)) or manifest['record_stride'] != 4 or
        manifest['dump']['words'] != count or instructions.count('END') != 1 or
        instructions.count('LOAD x1,x2,x3') != 6 or
        any(line.startswith(('STORE', 'TSTART', 'TSTOP')) for line in instructions) or
        manifest['scenario']['timer'] or manifest['scenario']['waveform'] or
        not manifest['scenario']['reuse_weights']):
        raise ValueError('single-program, one-time parameter-load, no-waveform contract')
    args = [BIN/'xsim.bat', 'npu_accuracy_snapshot', '-runall', '-onerror', 'quit']
    dmem_binary = ensure_dmem_binary(run, manifest['initial_words'])
    values = {'IMEM': (run/'input/imem.hex').as_posix(), 'DMEM': dmem_binary.as_posix(),
              'OUTPUT': (run/'rtl_predictions.hex').as_posix(), 'LABELS': (run/'labels.hex').as_posix(),
              'IMEM_WORDS': manifest['imem_words'], 'DMEM_WORDS': manifest['initial_words'],
              'DUMP_BASE': manifest['dump']['base'], 'DUMP_WORDS': count,
              'LIMIT': 200000 + count*50000}
    for k, v in values.items():
        args += ['-testplusarg', f'{k}={v}']
    log = build/f'xsim_{run.name}.log'
    cmd = ' '.join(('"'+str(x)+'"') if '=' in str(x) else subprocess.list2cmdline([str(x)]) for x in args)
    with log.open('w', encoding='utf-8', errors='replace') as f:
        proc = subprocess.Popen(cmd, cwd=build, env=environment(build), stdout=subprocess.PIPE,
                                stderr=subprocess.STDOUT, text=True, bufsize=1,
                                creationflags=subprocess.CREATE_NEW_PROCESS_GROUP)
        try:
            start_time = time.monotonic()
            for line in proc.stdout:
                f.write(line); f.flush()
                sys.stdout.write(line); sys.stdout.flush()
                if time.monotonic()-start_time > timeout:
                    raise subprocess.TimeoutExpired(cmd, timeout)
            code = proc.wait(timeout=1)
        except subprocess.TimeoutExpired:
            subprocess.run(['taskkill', '/PID', str(proc.pid), '/T', '/F'], check=False,
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            proc.wait(timeout=30)
            raise TimeoutError(f'XSim incomplete; preserved log at {log}')
    text = log.read_text(errors='replace')
    (run/'logs/xsim.log').write_text(text, encoding='utf-8')
    if code or 'NPU_ACCURACY_PASS' not in text:
        raise RuntimeError(f'XSim failed ({code}); inspect {log}')
    actual = np.asarray([int(x, 16) for x in (run/'rtl_predictions.hex').read_text().split()], dtype=np.uint32)
    if len(actual) != count or np.any(actual > 9):
        raise ValueError('result output count/range validation')
    total_match = re.search(r'^Total Images\s*:\s*(\d+)\s*$', text, re.MULTILINE)
    correct_match = re.search(r'^Correct\s*:\s*(\d+)\s*$', text, re.MULTILINE)
    accuracy_match = re.search(r'^Accuracy\s*:\s*([0-9.]+)%\s*$', text, re.MULTILINE)
    if not (total_match and correct_match and accuracy_match):
        raise ValueError('final Testbench accuracy lines are absent')
    total = int(total_match.group(1)); correct = int(correct_match.group(1))
    if total != count or not 0 <= correct <= count:
        raise ValueError('Testbench result count/range')
    result = {'total_images': count, 'correct': correct,
              'accuracy_percent': float(accuracy_match.group(1)),
              'checkpoint_sha256': manifest['checkpoint_sha256'], 'dataset_sha256': manifest['dataset_sha256'],
              'rtl_predictions_sha256': sha(run/'rtl_predictions.hex'),
              'dmem_binary_sha256': sha(dmem_binary),
              'labels_sha256': sha(run/'labels.hex'), 'simulation_log': str((run/'logs/xsim.log').relative_to(ROOT)),
              'build': str(build.relative_to(ROOT)), 'git_head': manifest['git_head'],
              'BMG_IP': ['bmem_128', 'bmem_163', 'bmem_196', 'bmem_29280'],
              'waveform': False}
    save_json(run/'rtl_accuracy.json', result)
    return result


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--count', type=int, default=10000)
    p.add_argument('--label', default='full')
    p.add_argument('--run')
    p.add_argument('--build')
    p.add_argument('--gpu', action='store_true')
    p.add_argument('--simulate', action='store_true')
    p.add_argument('--timeout', type=int, default=14400)
    a = p.parse_args()
    if a.run:
        run = Path(a.run).resolve()
        scenario = Scenario.load(run/'scenario.json')
    else:
        scenario, run = create_scenario(a.count, a.label)
    if a.gpu:
        print('GPU_RESULT', json.dumps(evaluate_gpu(run)), flush=True)
    build = Path(a.build).resolve() if a.build else None
    if a.simulate:
        if build is None:
            build = ROOT/'99_build'/f'mnist_accuracy_bmem_{a.count}_{uuid.uuid4().hex[:8]}'
            build = compile_bmem(build)
        print('RUN', run, flush=True)
        print('BUILD', build, flush=True)
        print('RTL_RESULT', json.dumps(simulate(run, build, a.timeout)), flush=True)
    else:
        print('RUN', run, flush=True)


if __name__ == '__main__':
    main()
