
# Resolve shared tooling by repository role when this file is invoked directly.
import sys as _sys
from pathlib import Path as _Path
_repo = next(p for p in _Path(__file__).resolve().parents if (p / '04_rtl').is_dir())
for _role in ('program', 'simulation', 'scenarios', 'verification', 'analysis', 'fpga'):
    _sys.path.insert(0, str(_repo / '90_scripts' / _role))
import sys
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "90_scripts" / "npu"))

import model_loader
import reference
import memory_builder
import assembly_generator
from scenario import Scenario
from assembler import assemble, write_hex

def main():
    s = Scenario(
        name="submission_2img",
        sample_ids=[0, 1],
        save_outputs=["fc1", "fc2", "fc3", "argmax"],
    ).validate()

    data, hashes = model_loader.load(s)
    ref = reference.generate(s, data)
    dmem_words, layout = memory_builder.build(s, data)
    asm_src = assembly_generator.generate(s, layout)
    imem_words = assemble(asm_src)

    # Keep only initial loaded data (W0..W3, Bias, 2 images) in dmem.hex; results start right after.
    init_words = layout["regions"]["results"]["base"] - memory_builder.BASE
    assert init_words % 4 == 0
    init_word_count = init_words // 4
    dmem_init = dmem_words[:init_word_count]

    # Build golden.hex: for each sample, [fc1 (128W), fc2 (32W), fc3 (3W), argmax (1W)] = 164W
    golden_parts = []
    for idx, sid in enumerate(s.sample_ids):
        fc1_w = memory_builder.pack8(ref["fc1"][idx])
        fc2_w = memory_builder.pack8(ref["fc2"][idx])
        fc3_w = memory_builder.pack8(ref["fc3"][idx])
        arg_w = np.array([int(ref["argmax"][idx])], dtype=np.uint32)
        assert fc1_w.size == 128 and fc2_w.size == 32 and fc3_w.size == 3
        golden_parts.extend([fc1_w, fc2_w, fc3_w, arg_w])
        print(f"Sample {idx} (MNIST ID {sid}): true_label={int(ref['labels'][idx])}, quantized_argmax={int(ref['argmax'][idx])}")
    golden_words = np.concatenate(golden_parts)
    assert golden_words.size == 2 * 164

    out_dir = ROOT / "07_runs" / "submission_input"
    out_dir.mkdir(parents=True, exist_ok=True)
    write_hex(out_dir / "imem.hex", imem_words)
    write_hex(out_dir / "dmem.hex", dmem_init)
    write_hex(out_dir / "golden.hex", golden_words)

    print("IMEM_WORDS:", len(imem_words))
    print("DMEM_INIT_WORDS:", dmem_init.size)
    print("GOLDEN_WORDS:", golden_words.size)
    for k, v in layout["regions"].items():
        print(f"REGION {k:8s}: base=0x{v['base']:08x} bytes={v['bytes']} words={v['words']}")
    for k, v in layout["ops"].items():
        print(f"OP {k:4s}: weight_word={v['weight_word']} (byte=0x{v['weight_word']*4:x}), bias_word={v['bias_word']} (byte=0x{v['bias_word']*4:x})")

if __name__ == "__main__":
    main()
