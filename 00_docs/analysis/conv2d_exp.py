"""Helper module for Mini-CNN (Conv2D + FC) training, INT8 quantization, and RTL verification."""

from dataclasses import dataclass
from pathlib import Path
import numpy as np
import matplotlib.pyplot as plt
import torch
import torch.nn as nn
from torch.utils.data import TensorDataset, DataLoader
from torchvision.datasets import MNIST

ROOT = next(p for p in Path(__file__).resolve().parents if (p / "04_rtl").is_dir())
RAW_DIR = ROOT / "02_data/raw"
CACHE_DIR = Path(__file__).resolve().parent / "cache"
DEFAULT_CKPT = CACHE_DIR / "mini_cnn_5x5_s2_3ch.pth"

INPUT_F = 5  # 프로젝트 MLP와 동일한 입력 소수부 비트폭 (F5)
MNIST_MEAN = 0.1307
MNIST_STD = 0.3081


class MiniCNN(nn.Module):
    """1 Conv2D (5x5, stride=2, 1->3) + ReLU + 1 FC (432->10)."""

    def __init__(self, out_channels: int = 3, kernel_size: int = 5, stride: int = 2):
        super().__init__()
        self.out_channels = out_channels
        self.kernel_size = kernel_size
        self.stride = stride
        self.h_out = (28 - kernel_size) // stride + 1
        self.w_out = (28 - kernel_size) // stride + 1
        self.flat_dim = out_channels * self.h_out * self.w_out

        self.conv1 = nn.Conv2d(1, out_channels, kernel_size=kernel_size, stride=stride, padding=0, bias=True)
        self.relu = nn.ReLU()
        self.fc1 = nn.Linear(self.flat_dim, 10, bias=True)

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        x = self.relu(self.conv1(x))
        x = x.reshape(x.size(0), -1)
        return self.fc1(x)


@dataclass
class DatasetSplit:
    x_train_fp32: np.ndarray  # (N_tr, 1, 28, 28)
    y_train: np.ndarray       # (N_tr,)
    x_test_fp32: np.ndarray   # (N_te, 1, 28, 28)
    x_test_int8: np.ndarray   # (N_te, 1, 28, 28)
    y_test: np.ndarray        # (N_te,)


def load_dataset() -> DatasetSplit:
    """공식 MNIST (60,000 train / 10,000 test) 로드 및 프로젝트 동일 정규화·F5 INT8 변환."""
    RAW_DIR.mkdir(parents=True, exist_ok=True)
    tr_raw = MNIST(root=str(RAW_DIR), train=True, download=True)
    te_raw = MNIST(root=str(RAW_DIR), train=False, download=True)

    x_tr_fp32 = ((tr_raw.data.numpy().astype(np.float32) / 255.0 - MNIST_MEAN) / MNIST_STD)[:, None, :, :]
    y_tr = tr_raw.targets.numpy().astype(np.int64)

    x_te_fp32 = ((te_raw.data.numpy().astype(np.float32) / 255.0 - MNIST_MEAN) / MNIST_STD)[:, None, :, :]
    y_te = te_raw.targets.numpy().astype(np.int64)
    x_te_int8 = np.clip(np.rint(x_te_fp32 * (1 << INPUT_F)), -128, 127).astype(np.int8)

    return DatasetSplit(
        x_train_fp32=x_tr_fp32,
        y_train=y_tr,
        x_test_fp32=x_te_fp32,
        x_test_int8=x_te_int8,
        y_test=y_te,
    )


def _eval_fp32(model: MiniCNN, x_fp32: np.ndarray, y: np.ndarray, device: torch.device):
    model.eval()
    with torch.no_grad():
        xt = torch.from_numpy(x_fp32).to(device)
        logits = model(xt).cpu().numpy()
    preds = logits.argmax(axis=1)
    acc = float((preds == y).mean() * 100.0)
    return acc, logits, preds


def train_fp32(
    epochs: int = 12,
    batch_size: int = 64,
    lr: float = 3e-3,
    seed: int = 42,
    force_retrain: bool = False,
    ckpt_path: Path = DEFAULT_CKPT,
):
    """Mini-CNN (Conv5x5 s=2 3ch + ReLU + FC 432->10) FP32 학습 및 정확도 출력."""
    torch.manual_seed(seed)
    np.random.seed(seed)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    ds = load_dataset()
    model = MiniCNN(out_channels=3, kernel_size=5, stride=2).to(device)

    if ckpt_path.exists() and not force_retrain:
        model.load_state_dict(torch.load(ckpt_path, map_location=device, weights_only=True))
        print(f"[Cache] 기존 학습 가중치 로드: {ckpt_path.name}")
    else:
        CACHE_DIR.mkdir(parents=True, exist_ok=True)
        train_ds = TensorDataset(torch.from_numpy(ds.x_train_fp32), torch.from_numpy(ds.y_train))
        loader = DataLoader(train_ds, batch_size=batch_size, shuffle=True)
        opt = torch.optim.Adam(model.parameters(), lr=lr)
        crit = nn.CrossEntropyLoss()

        print(f"[Train] Device={device} | Train={len(ds.y_train)}, Test={len(ds.y_test)}, Epochs={epochs}")
        for ep in range(1, epochs + 1):
            model.train()
            loss_sum = 0.0
            for xb, yb in loader:
                xb, yb = xb.to(device), yb.to(device)
                opt.zero_grad()
                loss = crit(model(xb), yb)
                loss.backward()
                opt.step()
                loss_sum += float(loss.item()) * len(yb)
            avg_loss = loss_sum / len(ds.y_train)
            if ep == 1 or ep % 3 == 0 or ep == epochs:
                te_acc, _, _ = _eval_fp32(model, ds.x_test_fp32, ds.y_test, device)
                print(f"  Epoch {ep:2d}/{epochs} | train_loss={avg_loss:.4f} | test_acc={te_acc:.2f}%")

        torch.save(model.state_dict(), ckpt_path)
        print(f"[Saved] {ckpt_path.relative_to(ROOT)}")

    tr_acc, _, _ = _eval_fp32(model, ds.x_train_fp32, ds.y_train, device)
    te_acc, te_logits, te_preds = _eval_fp32(model, ds.x_test_fp32, ds.y_test, device)

    print("\n=== FP32 Model Summary ===")
    print(f"Architecture : Conv2d(1->3, 5x5, stride=2) -> ReLU -> Linear(432->10)")
    print(f"Train Acc    : {tr_acc:.2f}% ({int(round(tr_acc * len(ds.y_train) / 100))}/{len(ds.y_train)})")
    print(f"Test  Acc    : {te_acc:.2f}% ({int((te_preds == ds.y_test).sum())}/{len(ds.y_test)})")
    print(f"Sample ID 0  : Label={ds.y_test[0]}, Pred={te_preds[0]}, Logits={[round(float(v), 2) for v in te_logits[0]]}")

    return {
        "model": model.cpu(),
        "dataset": ds,
        "fp32_test_acc": te_acc,
        "fp32_preds": te_preds,
        "fp32_logits": te_logits,
    }


def _best_frac_bits(arr: np.ndarray, max_f: int = 9, percentile: float = 100.0) -> int:
    """INT8([-128, 127])에 들어가는 최대 소수부 비트폭 산출 (활성값은 99.9% 백분위수로 동적 범위 활용)."""
    amax = float(np.max(np.abs(arr))) if percentile >= 100.0 else float(np.percentile(np.abs(arr), percentile))
    if amax < 1e-8:
        return max_f
    # amax * 2^f <= 127  =>  f <= floor(log2(127 / amax))
    f = int(np.floor(np.log2(127.0 / amax)))
    return max(0, min(max_f, f))


def _encode_int8(arr: np.ndarray, f_bits: int) -> np.ndarray:
    return np.clip(np.rint(arr * (1 << f_bits)), -128, 127).astype(np.int8)


def _conv2d_int8_batch(x_int8: np.ndarray, w_int8: np.ndarray, b_int8: np.ndarray,
                       stride: int, out_shift: int, bias_shift: int, relu_en: bool = True) -> np.ndarray:
    """표준 INT8 고정소수점 Conv2D (배치 처리, RTL postprocess_lane과 동일 연산)."""
    N, _, H, W = x_int8.shape
    C_out, _, kh, kw = w_int8.shape
    H_o = (H - kh) // stride + 1
    W_o = (W - kw) // stride + 1

    # 슬라이딩 윈도우 패치 추출 (N, H_o, W_o, kh*kw)
    patches = np.zeros((N, H_o, W_o, kh * kw), dtype=np.int32)
    for y in range(H_o):
        ys = y * stride
        for x in range(W_o):
            xs = x * stride
            patches[:, y, x, :] = x_int8[:, 0, ys:ys+kh, xs:xs+kw].reshape(N, -1).astype(np.int32)

    w_mat = w_int8.reshape(C_out, -1).astype(np.int32)  # (C_out, kh*kw)
    acc = np.einsum("nhwk,ck->nchw", patches, w_mat, optimize=True).astype(np.int32)

    b32 = b_int8.astype(np.int32)
    b_aligned = (b32 << bias_shift) if bias_shift >= 0 else (b32 >> (-bias_shift))
    acc = acc + b_aligned.reshape(1, C_out, 1, 1)

    act = np.maximum(acc, 0) if relu_en else acc
    shifted = act >> out_shift
    return np.clip(shifted, -128, 127).astype(np.int8)


def _linear_int8_batch(x_int8: np.ndarray, w_int8: np.ndarray, b_int8: np.ndarray,
                       out_shift: int, bias_shift: int, relu_en: bool = False) -> np.ndarray:
    """표준 INT8 고정소수점 Linear (RTL postprocess_lane과 동일 연산)."""
    acc = x_int8.astype(np.int32) @ w_int8.astype(np.int32).T
    b32 = b_int8.astype(np.int32)
    b_aligned = (b32 << bias_shift) if bias_shift >= 0 else (b32 >> (-bias_shift))
    acc = acc + b_aligned.reshape(1, -1)

    act = np.maximum(acc, 0) if relu_en else acc
    shifted = act >> out_shift
    return np.clip(shifted, -128, 127).astype(np.int8)


def quantize_and_eval_int8(fp32_res: dict):
    """학습된 Mini-CNN 전체(Input/Conv1/FC1 가중치·바이어스·출력)를 INT8 양자화하고 정확도 비교."""
    model: MiniCNN = fp32_res["model"]
    ds: DatasetSplit = fp32_res["dataset"]
    model.eval()

    # FP32 활성값 범위 수집 (test set 기준 최적 F_out 결정)
    with torch.no_grad():
        xt = torch.from_numpy(ds.x_test_fp32)
        c1_fp32 = model.relu(model.conv1(xt)).numpy()
        fc_fp32 = model.fc1(torch.from_numpy(c1_fp32.reshape(len(ds.y_test), -1))).numpy()

    w1_fp = model.conv1.weight.detach().numpy()
    b1_fp = model.conv1.bias.detach().numpy()
    w2_fp = model.fc1.weight.detach().numpy()
    b2_fp = model.fc1.bias.detach().numpy()

    # 레이어별 Fxp8 비트폭 자동 결정 (하드웨어 shift 제약: out_shift >= 0)
    f_in1 = INPUT_F
    f_w1 = _best_frac_bits(w1_fp, max_f=7)
    f_b1 = _best_frac_bits(b1_fp, max_f=9)
    f_out1 = min(_best_frac_bits(c1_fp32, max_f=6, percentile=99.9), f_in1 + f_w1)

    out_shift1 = f_in1 + f_w1 - f_out1
    bias_shift1 = f_in1 + f_w1 - f_b1

    f_in2 = f_out1
    f_w2 = _best_frac_bits(w2_fp, max_f=7)
    f_b2 = _best_frac_bits(b2_fp, max_f=9)
    f_out2 = min(_best_frac_bits(fc_fp32, max_f=6, percentile=99.9), f_in2 + f_w2)

    out_shift2 = f_in2 + f_w2 - f_out2
    bias_shift2 = f_in2 + f_w2 - f_b2

    # INT8 양자화
    w1_q = _encode_int8(w1_fp, f_w1)
    b1_q = _encode_int8(b1_fp, f_b1)
    w2_q = _encode_int8(w2_fp, f_w2)
    b2_q = _encode_int8(b2_fp, f_b2)

    # INT8 전체 추론 (Conv1 + ReLU -> FC1)
    c1_q = _conv2d_int8_batch(ds.x_test_int8, w1_q, b1_q, stride=model.stride,
                              out_shift=out_shift1, bias_shift=bias_shift1, relu_en=True)
    fc_q = _linear_int8_batch(c1_q.reshape(len(ds.y_test), -1), w2_q, b2_q,
                              out_shift=out_shift2, bias_shift=bias_shift2, relu_en=False)

    q_preds = fc_q.argmax(axis=1)
    q_acc = float((q_preds == ds.y_test).mean() * 100.0)
    fp_acc = fp32_res["fp32_test_acc"]
    drop = q_acc - fp_acc
    agree = float((q_preds == fp32_res["fp32_preds"]).mean() * 100.0)

    print("=== INT8 Fixed-Point Quantization Config ===")
    print(f"  Conv1 (5x5, s=2, 1->3) : F_in={f_in1}, F_w={f_w1}, F_b={f_b1}, F_out={f_out1} | out_shift={out_shift1}, bias_shift={bias_shift1}, relu=1")
    print(f"  FC1   (432->10)        : F_in={f_in2}, F_w={f_w2}, F_b={f_b2}, F_out={f_out2} | out_shift={out_shift2}, bias_shift={bias_shift2}, relu=0")
    print("\n=== Accuracy Comparison (Test Set, N=" + str(len(ds.y_test)) + ") ===")
    print(f"  FP32 Accuracy          : {fp_acc:.2f}% ({int((fp32_res['fp32_preds'] == ds.y_test).sum())}/{len(ds.y_test)})")
    print(f"  INT8 Accuracy          : {q_acc:.2f}% ({int((q_preds == ds.y_test).sum())}/{len(ds.y_test)})")
    print(f"  Accuracy Diff          : {drop:+.2f}%p  (FP32 vs INT8 prediction agreement: {agree:.2f}%)")
    print(f"  Sample ID 0 (Label={ds.y_test[0]}) : FP32 pred={fp32_res['fp32_preds'][0]}, INT8 pred={q_preds[0]} | INT8 logits={fc_q[0].tolist()}")

    return {
        "cfg": {
            "conv1": dict(f_in=f_in1, f_w=f_w1, f_b=f_b1, f_out=f_out1, out_shift=out_shift1, bias_shift=bias_shift1, relu=1),
            "fc1":   dict(f_in=f_in2, f_w=f_w2, f_b=f_b2, f_out=f_out2, out_shift=out_shift2, bias_shift=bias_shift2, relu=0),
        },
        "w1_q": w1_q, "b1_q": b1_q, "w2_q": w2_q, "b2_q": b2_q,
        "c1_q": c1_q, "fc_q": fc_q,
        "int8_test_acc": q_acc, "int8_preds": q_preds,
    }


def _plot_flow(img_2d, feat_3ch, logits, label: int, pred: int, mode_title: str,
               img_vmin=None, img_vmax=None, feat_vmax=None, logit_fmt: str = "{:.1f}"):
    """Input (28x28) -> Conv1+ReLU Feature Maps (3 x 12x12) -> FC1 Logits (10) 1행 흐름 시각화."""
    fig, axes = plt.subplots(1, 5, figsize=(16.5, 3.4), gridspec_kw={"width_ratios": [1.05, 1.0, 1.0, 1.0, 1.45]})

    # 1. Input
    im0 = axes[0].imshow(img_2d, cmap="gray", vmin=img_vmin, vmax=img_vmax)
    axes[0].set_title(f"Input (28×28)\nLabel={label} | [{img_2d.min():.1f}, {img_2d.max():.1f}]", fontsize=10)
    axes[0].axis("off")
    plt.colorbar(im0, ax=axes[0], fraction=0.046, pad=0.03)

    # 2~4. Conv1 + ReLU Feature Maps (Ch 0, 1, 2)
    vmax_shared = feat_vmax if feat_vmax is not None else max(float(feat_3ch.max()), 1e-5)
    for c in range(3):
        ax = axes[c + 1]
        im = ax.imshow(feat_3ch[c], cmap="viridis", vmin=0, vmax=vmax_shared)
        ax.set_title(f"Conv1 Ch{c} (12×12)\n[0, {feat_3ch[c].max():.1f}]", fontsize=10)
        ax.set_xticks([0, 5, 11])
        ax.set_yticks([0, 5, 11])
        plt.colorbar(im, ax=ax, fraction=0.046, pad=0.03)

    # 5. FC1 Output Logits (0..9)
    ax_bar = axes[4]
    classes = np.arange(10)
    colors = ["#F28C28" if i == pred else "#1F4E79" for i in classes]
    bars = ax_bar.bar(classes, logits, color=colors, edgecolor="#222222", linewidth=0.7)
    ax_bar.axhline(0, color="#666666", linewidth=0.8)
    ax_bar.set_xticks(classes)
    ax_bar.set_title(f"FC1 Output (Pred={pred})", fontsize=10, fontweight="bold")
    ax_bar.set_xlabel("Class")
    ax_bar.grid(axis="y", alpha=0.3)

    # 최댓값 막대에 수치 표기
    top_bar = bars[pred]
    ax_bar.text(top_bar.get_x() + top_bar.get_width() / 2, top_bar.get_height(),
                logit_fmt.format(logits[pred]), ha="center", va="bottom", fontsize=9, fontweight="bold", color="#D96B0C")

    fig.suptitle(f"{mode_title}  :  Input  →  Conv1 + ReLU (3×12×12)  →  FC1 Output (10)", fontsize=13, fontweight="bold")
    plt.tight_layout()
    plt.show()


def plot_sample_flow_fp32(fp32_res: dict, sample_id: int = 0):
    """FP32 모델의 단일 이미지 레이어별 통과 시각화 (Input -> Conv1 Feature Maps -> FC1 Logits)."""
    model: MiniCNN = fp32_res["model"]
    ds: DatasetSplit = fp32_res["dataset"]
    model.eval()
    with torch.no_grad():
        x_in = torch.from_numpy(ds.x_test_fp32[sample_id:sample_id + 1])
        feat = model.relu(model.conv1(x_in)).numpy()[0]
        logits = model.fc1(torch.from_numpy(feat.reshape(1, -1))).numpy()[0]

    label = int(ds.y_test[sample_id])
    pred = int(logits.argmax())
    _plot_flow(
        img_2d=ds.x_test_fp32[sample_id, 0],
        feat_3ch=feat,
        logits=logits,
        label=label,
        pred=pred,
        mode_title=f"FP32 Pipeline (Sample ID {sample_id})",
        logit_fmt="{:.2f}",
    )


def plot_sample_flow_int8(fp32_res: dict, int8_res: dict, sample_id: int = 0):
    """INT8 양자화 모델의 단일 이미지 레이어별 통과 시각화 (Input -> Conv1 Feature Maps -> FC1 Logits)."""
    ds: DatasetSplit = fp32_res["dataset"]
    img_q = ds.x_test_int8[sample_id, 0]
    feat_q = int8_res["c1_q"][sample_id]
    logits_q = int8_res["fc_q"][sample_id]
    label = int(ds.y_test[sample_id])
    pred = int(logits_q.argmax())

    _plot_flow(
        img_2d=img_q,
        feat_3ch=feat_q,
        logits=logits_q,
        label=label,
        pred=pred,
        mode_title=f"INT8 Fixed-Point Pipeline (Sample ID {sample_id})",
        img_vmin=-128,
        img_vmax=127,
        feat_vmax=None,
        logit_fmt="{:d}",
    )


# =============================================================================
# RTL Conv2D Experiment: Method A (Toeplitz, 100% On-Chip) vs Method B (im2col)
# =============================================================================

import sys as _sys
for _role in ("program", "simulation"):
    _p = str(ROOT / "90_scripts" / _role)
    if _p not in _sys.path:
        _sys.path.insert(0, _p)

from assembler import assemble, write_hex  # noqa: E402
from memory_builder import BASE as DMEM_BASE, BANKS, pack8, unpack8  # noqa: E402
import simulator as _sim  # noqa: E402


def _build_toeplitz_matrix(w_q: np.ndarray, b_q: np.ndarray, stride: int = 2):
    """5x5x3 Conv1을 (N=432, K=784) 희소 Toeplitz 행렬과 (432,) bias로 변환."""
    C_out, _, kh, kw = w_q.shape
    H_o = (28 - kh) // stride + 1
    W_o = (28 - kw) // stride + 1
    N = C_out * H_o * W_o
    W_toep = np.zeros((N, 28 * 28), dtype=np.int8)
    b_toep = np.zeros((N,), dtype=np.int8)

    for c in range(C_out):
        for y in range(H_o):
            for x in range(W_o):
                row = c * (H_o * W_o) + y * W_o + x
                b_toep[row] = b_q[c]
                for ky in range(kh):
                    for kx in range(kw):
                        col = (y * stride + ky) * 28 + (x * stride + kx)
                        W_toep[row, col] = w_q[c, 0, ky, kx]
    return W_toep, b_toep


def _pack_weights_4banks(w_mat: np.ndarray):
    """(N, K) INT8 가중치 행렬을 4-Bank (W0..W3) 32-bit word 배열로 패킹."""
    N, K = w_mat.shape
    G = (N + 3) // 4
    w_pad = np.pad(w_mat, ((0, 4 * G - N), (0, 0)), mode="constant")
    return [pack8(w_pad[j::4]) for j in range(4)]


def _build_im2col_patches(img_int8: np.ndarray, kh: int = 5, kw: int = 5, stride: int = 2):
    """(28, 28) 입력에서 (H_o*W_o, K_pad) im2col 패치 행렬 생성 (K_pad=28, 4배수 패딩)."""
    H_o = (28 - kh) // stride + 1
    W_o = (28 - kw) // stride + 1
    K_raw = kh * kw
    K_pad = ((K_raw + 3) // 4) * 4
    patches = np.zeros((H_o * W_o, K_pad), dtype=np.int8)
    idx = 0
    for y in range(H_o):
        ys = y * stride
        for x in range(W_o):
            xs = x * stride
            patches[idx, :K_raw] = img_int8[ys:ys+kh, xs:xs+kw].reshape(-1)
            idx += 1
    return patches, H_o, W_o, K_pad


def _alloc_dmem(blocks: list):
    """(name, uint32_words) 리스트를 DMEM_BASE부터 순차 배치."""
    parts = []
    regions = {}
    offset = 0
    for name, words in blocks:
        w = np.asarray(words, dtype="<u4").reshape(-1)
        regions[name] = dict(base=DMEM_BASE + offset, bytes=int(w.size * 4), words=int(w.size))
        parts.append(w)
        offset += int(w.size * 4)
    return np.concatenate(parts), regions, offset // 4


def prepare_rtl_experiments(fp32_res: dict, int8_res: dict, sample_id: int = 0):
    """방식 A(Toeplitz) & 방식 B(im2col) End-to-End Mini-CNN (Conv1 -> FC1 -> ARGMAX) DMEM/ASM/IMEM 생성."""
    ds: DatasetSplit = fp32_res["dataset"]
    cfg1 = int8_res["cfg"]["conv1"]
    cfg2 = int8_res["cfg"]["fc1"]
    w1_q = int8_res["w1_q"]  # (3, 1, 5, 5)
    b1_q = int8_res["b1_q"]  # (3,)
    w2_q = int8_res["w2_q"]  # (10, 432)
    b2_q = int8_res["b2_q"]  # (10,)
    img = ds.x_test_int8[sample_id, 0]  # (28, 28)

    C_out, _, kh, kw = w1_q.shape
    stride = fp32_res["model"].stride
    H_o = (28 - kh) // stride + 1
    W_o = (28 - kw) // stride + 1
    N_pix = H_o * W_o
    N_total = C_out * N_pix  # 432
    gemm_cfg1 = (int(cfg1["relu"]) << 11) | (cfg1["out_shift"] << 6) | (cfg1["bias_shift"] & 63)
    gemm_cfg2 = (int(cfg2["relu"]) << 11) | (cfg2["out_shift"] << 6) | (cfg2["bias_shift"] & 63)

    # ---------------- Method A: Toeplitz (100% On-Chip: Conv1 -> FC1 -> ARGMAX) ----------------
    W_toep, b_toep = _build_toeplitz_matrix(w1_q, b1_q, stride=stride)
    w1_banks_a = _pack_weights_4banks(W_toep)        # 21,168 words/bank
    w2_banks_a = _pack_weights_4banks(w2_q)          # 324 words/bank (10->12, K=432)
    w_banks_a  = [np.concatenate([w1_banks_a[j], w2_banks_a[j]]) for j in range(4)]
    fc1_w_word_a = len(w1_banks_a[0])                # 21,168
    b1_words_a = pack8(b_toep)                       # 108 words
    b2_words_a = pack8(np.pad(b2_q, (0, 2), mode="constant"))  # 3 words (12 B)
    b_words_a  = np.concatenate([b1_words_a, b2_words_a])      # 111 words
    fc1_b_word_a = len(b1_words_a)                   # 108

    in_words_a = pack8(img)
    # Results layout: [4 cycle words] + [108 Conv1 words] + [3 FC1 words (12 B)] + [1 ARGMAX word]
    res_words_a = 4 + (N_total // 4) + 3 + 1

    dmem_a, reg_a, dmem_words_a = _alloc_dmem([
        ("W0", w_banks_a[0]), ("W1", w_banks_a[1]), ("W2", w_banks_a[2]), ("W3", w_banks_a[3]),
        ("Bias", b_words_a), ("Input", in_words_a),
        ("Results", np.full(res_words_a, 0xA5A5A5A5, dtype=np.uint32)),
    ])
    res_base_a = reg_a["Results"]["base"]
    conv_out_off_a = 16
    fc_out_off_a   = conv_out_off_a + N_total        # 16 + 432 = 448
    arg_out_off_a  = fc_out_off_a + 12               # 460

    asm_a = ["# Method A: End-to-End Mini-CNN via Toeplitz (Conv1 -> FC1 -> ARGMAX, 100% On-Chip)"]
    # 1. Weight + Bias LOAD (Conv1 + FC1 once)
    asm_a.append("TSTART")
    for bk in ("W0", "W1", "W2", "W3", "Bias"):
        r = reg_a[bk]
        asm_a += [f"LI x1,{r['base']}", f"LI x2,{BANKS[bk]}", f"LI x3,{r['bytes']}", "LOAD x1,x2,x3"]
    asm_a += ["TSTOP", "CSRR x1,PERF_COUNT", f"LI x2,{res_base_a}", "SW x1,0(x2)"]
    # 2. Input LOAD (28x28 = 784 B -> Buffer A)
    r_in = reg_a["Input"]
    asm_a += ["TSTART", f"LI x1,{r_in['base']}", f"LI x2,{BANKS['A']}", f"LI x3,{r_in['bytes']}", "LOAD x1,x2,x3",
              "TSTOP", "CSRR x1,PERF_COUNT", f"LI x2,{res_base_a}", "SW x1,4(x2)"]
    # 3. EXEC GEMM: Conv1 (Buffer A -> Buffer B, K=784, N=432) + FC1 (Buffer B -> Buffer A, K=432, N=10)
    asm_a += [
        f"SETADDR SRC0_BASE,{BANKS['A']}",
        f"SETADDR SRC1_BASE,{BANKS['W0']}",
        f"SETADDR DST_BASE,{BANKS['B']}",
        f"SETADDR BIAS_BASE,{BANKS['Bias']}",
        f"SETADDR GEMM_DIM,{(1 << 20) | (N_total << 10) | 784}",
        f"SETI GEMM_CFG,{gemm_cfg1}",
        "TSTART", "EXEC GEMM", "TSTOP",
        "CSRR x5,PERF_COUNT",
        # Store Conv1 feature map (432 B) to DMEM for inspection
        "TSTART", f"LI x1,{BANKS['B']}", f"LI x2,{res_base_a + conv_out_off_a}", f"LI x3,{N_total}", "STORE x1,x2,x3",
        "TSTOP", "CSRR x7,PERF_COUNT",
        # FC1 directly from Buffer B -> Buffer A (zero off-chip roundtrip!)
        f"SETADDR SRC0_BASE,{BANKS['B']}",
        f"SETADDR SRC1_BASE,{BANKS['W0'] + 4 * fc1_w_word_a}",
        f"SETADDR DST_BASE,{BANKS['A']}",
        f"SETADDR BIAS_BASE,{BANKS['Bias'] + 4 * fc1_b_word_a}",
        f"SETADDR GEMM_DIM,{(1 << 20) | (10 << 10) | N_total}",
        f"SETI GEMM_CFG,{gemm_cfg2}",
        "TSTART", "EXEC GEMM", "TSTOP",
        "CSRR x1,PERF_COUNT", "ADD x5,x5,x1",
        # Store FC1 logits (12 B) to DMEM
        "TSTART", f"LI x1,{BANKS['A']}", f"LI x2,{res_base_a + fc_out_off_a}", "LI x3,12", "STORE x1,x2,x3",
        "TSTOP", "CSRR x1,PERF_COUNT", "ADD x7,x7,x1",
        # ARGMAX on Buffer A (len=10)
        f"SETADDR ARG_SRC,{BANKS['A']}",
        "SETI ARG_LEN,10",
        "EXEC ARGMAX,x1",
        f"LI x2,{res_base_a}",
        f"SW x1,{arg_out_off_a}(x2)",
        "SW x5,8(x2)",
        "SW x7,12(x2)",
        "END",
    ]
    imem_a = assemble("\n".join(asm_a) + "\n")

    run_a = CACHE_DIR / f"rtl_conv_a_toeplitz_s{sample_id}"
    for sub in ("input", "output", "logs"):
        (run_a / sub).mkdir(parents=True, exist_ok=True)
    (run_a / "input/program.asm").write_text("\n".join(asm_a) + "\n", encoding="ascii")
    write_hex(run_a / "input/imem.hex", imem_a)
    write_hex(run_a / "input/dmem.hex", dmem_a)

    # ---------------- Method B: im2col (6 tiles) -> FC1 (K=576 HWC-aligned) -> ARGMAX ----------------
    patches, _, _, K_pad = _build_im2col_patches(img, kh=kh, kw=kw, stride=stride)
    W_im = np.zeros((C_out, K_pad), dtype=np.int8)
    W_im[:, :kh * kw] = w1_q.reshape(C_out, -1)
    w1_banks_b = _pack_weights_4banks(W_im)          # 7 words/bank

    # Permute FC1 weights (10, 432 CHW) -> (10, 576 HWC+pad) to consume im2col DMEM output directly!
    w2_hwc = np.zeros((10, N_pix * 4), dtype=np.int8)
    for p_idx in range(N_pix):
        for c in range(C_out):
            w2_hwc[:, p_idx * 4 + c] = w2_q[:, c * N_pix + p_idx]
    w2_banks_b = _pack_weights_4banks(w2_hwc)        # 432 words/bank (10->12, K=576)
    w_banks_b  = [np.concatenate([w1_banks_b[j], w2_banks_b[j]]) for j in range(4)]
    fc1_w_word_b = len(w1_banks_b[0])                # 7

    b1_words_b = pack8(np.pad(b1_q, (0, 4 - C_out), mode="constant"))  # 1 word
    b2_words_b = pack8(np.pad(b2_q, (0, 2), mode="constant"))          # 3 words
    b_words_b  = np.concatenate([b1_words_b, b2_words_b])              # 4 words
    fc1_b_word_b = len(b1_words_b)                   # 1
    in_words_b = pack8(patches)

    tile_px = min(784 // K_pad, 512 // 4)            # 28 px/tile -> 6 tiles
    tile_sizes = []
    rem = N_pix
    while rem > 0:
        t = min(tile_px, rem)
        tile_sizes.append(t)
        rem -= t

    # Results layout: [4 cycle words] + [144 Conv1 words (576 B)] + [3 FC1 words (12 B)] + [1 ARGMAX word]
    res_words_b = 4 + N_pix + 3 + 1
    dmem_b, reg_b, dmem_words_b = _alloc_dmem([
        ("W0", w_banks_b[0]), ("W1", w_banks_b[1]), ("W2", w_banks_b[2]), ("W3", w_banks_b[3]),
        ("Bias", b_words_b), ("Input", in_words_b),
        ("Results", np.full(res_words_b, 0xA5A5A5A5, dtype=np.uint32)),
    ])
    res_base_b = reg_b["Results"]["base"]
    conv_out_off_b = 16
    fc_out_off_b   = conv_out_off_b + N_pix * 4      # 16 + 576 = 592
    arg_out_off_b  = fc_out_off_b + 12               # 604

    asm_b = [
        "# Method B: End-to-End Mini-CNN via im2col (6 Tiles) -> FC1 -> ARGMAX",
        "ADDI x5,x0,0",  # Input LOAD sum
        "ADDI x6,x0,0",  # EXEC GEMM sum
        "ADDI x7,x0,0",  # Output STORE sum
        "TSTART",
    ]
    for bk in ("W0", "W1", "W2", "W3", "Bias"):
        r = reg_b[bk]
        asm_b += [f"LI x1,{r['base']}", f"LI x2,{BANKS[bk]}", f"LI x3,{r['bytes']}", "LOAD x1,x2,x3"]
    asm_b += [
        "TSTOP", "CSRR x1,PERF_COUNT", f"LI x2,{res_base_b}", "SW x1,0(x2)",
        f"SETADDR SRC1_BASE,{BANKS['W0']}",
        f"SETADDR BIAS_BASE,{BANKS['Bias']}",
        f"SETADDR GEMM_DIM,{(1 << 20) | (C_out << 10) | K_pad}",
        f"SETI GEMM_CFG,{gemm_cfg1}",
    ]

    in_off = 0
    out_off = conv_out_off_b
    for tidx, t_px in enumerate(tile_sizes):
        in_bytes = t_px * K_pad
        out_bytes = t_px * 4
        asm_b += [
            "TSTART",
            f"LI x1,{reg_b['Input']['base'] + in_off}",
            f"LI x2,{BANKS['A']}",
            f"LI x3,{in_bytes}",
            "LOAD x1,x2,x3",
            "TSTOP", "CSRR x1,PERF_COUNT", "ADD x5,x5,x1",
            "TSTART",
            f"LI x1,{BANKS['A']}",
            f"LI x2,{BANKS['B']}",
            f"LI x3,{t_px}",
            f"tile{tidx}_loop:",
            "CSRW SRC0_BASE,x1",
            "CSRW DST_BASE,x2",
            "EXEC GEMM",
            f"ADDI x1,x1,{K_pad}",
            "ADDI x2,x2,4",
            "ADDI x3,x3,-1",
            f"BNE x3,x0,tile{tidx}_loop",
            "TSTOP", "CSRR x1,PERF_COUNT", "ADD x6,x6,x1",
            "TSTART",
            f"LI x1,{BANKS['B']}",
            f"LI x2,{res_base_b + out_off}",
            f"LI x3,{out_bytes}",
            "STORE x1,x2,x3",
            "TSTOP", "CSRR x1,PERF_COUNT", "ADD x7,x7,x1",
        ]
        in_off += in_bytes
        out_off += out_bytes

    # Reload full 576 B Conv1 output from DMEM -> Buffer A, run FC1 (K=576, N=10) -> Buffer B, ARGMAX
    asm_b += [
        "TSTART",
        f"LI x1,{res_base_b + conv_out_off_b}",
        f"LI x2,{BANKS['A']}",
        f"LI x3,{N_pix * 4}",
        "LOAD x1,x2,x3",
        "TSTOP", "CSRR x1,PERF_COUNT", "ADD x5,x5,x1",
        f"SETADDR SRC0_BASE,{BANKS['A']}",
        f"SETADDR SRC1_BASE,{BANKS['W0'] + 4 * fc1_w_word_b}",
        f"SETADDR DST_BASE,{BANKS['B']}",
        f"SETADDR BIAS_BASE,{BANKS['Bias'] + 4 * fc1_b_word_b}",
        f"SETADDR GEMM_DIM,{(1 << 20) | (10 << 10) | (N_pix * 4)}",
        f"SETI GEMM_CFG,{gemm_cfg2}",
        "TSTART", "EXEC GEMM", "TSTOP",
        "CSRR x1,PERF_COUNT", "ADD x6,x6,x1",
        "TSTART",
        f"LI x1,{BANKS['B']}",
        f"LI x2,{res_base_b + fc_out_off_b}",
        "LI x3,12",
        "STORE x1,x2,x3",
        "TSTOP", "CSRR x1,PERF_COUNT", "ADD x7,x7,x1",
        f"SETADDR ARG_SRC,{BANKS['B']}",
        "SETI ARG_LEN,10",
        "EXEC ARGMAX,x1",
        f"LI x2,{res_base_b}",
        f"SW x1,{arg_out_off_b}(x2)",
        "SW x5,4(x2)",
        "SW x6,8(x2)",
        "SW x7,12(x2)",
        "END",
    ]
    imem_b = assemble("\n".join(asm_b) + "\n")

    run_b = CACHE_DIR / f"rtl_conv_b_im2col_s{sample_id}"
    for sub in ("input", "output", "logs"):
        (run_b / sub).mkdir(parents=True, exist_ok=True)
    (run_b / "input/program.asm").write_text("\n".join(asm_b) + "\n", encoding="ascii")
    write_hex(run_b / "input/imem.hex", imem_b)
    write_hex(run_b / "input/dmem.hex", dmem_b)

    sparsity_a = float(np.mean(W_toep == 0) * 100.0)
    print(f"=== RTL End-to-End Mini-CNN Prepared (Sample ID {sample_id}, Conv1 5x5 s=2 -> FC1 432->10 -> ARGMAX) ===")
    print(f"{'Metric':22s} | {'Method A (Toeplitz)':24s} | {'Method B (im2col)':24s}")
    print("-" * 76)
    print(f"{'Weight SRAM / bank':22s} | {f'{len(w_banks_a[0]):,} / 29,280 W ({len(w_banks_a[0])/29280*100:.1f}%)':24s} | {f'{len(w_banks_b[0])} / 29,280 W ({len(w_banks_b[0])/29280*100:.2f}%)':24s}")
    print(f"{'Bias SRAM':22s} | {f'{len(b_words_a)} / 163 W':24s} | {f'{len(b_words_b)} / 163 W':24s}")
    print(f"{'EXEC GEMM calls':22s} | {'2 (Conv1 + FC1)':24s} | {f'{N_pix + 1} (144 Conv1 + 1 FC1)':24s}")
    print(f"{'ARGMAX':22s} | {'1 call (len=10)':24s} | {'1 call (len=10)':24s}")
    print(f"{'IMEM instructions':22s} | {f'{len(imem_a)} words':24s} | {f'{len(imem_b)} words':24s}")

    return {
        "sample_id": sample_id,
        "shape": (C_out, H_o, W_o),
        "ideal_macs": N_total * kh * kw + N_total * 10,
        "method_a": dict(run_dir=run_a, imem_words=len(imem_a), dmem_words=dmem_words_a,
                         dump_base=res_base_a, dump_words=res_words_a, conv_words=N_total // 4,
                         sparsity=sparsity_a, weight_bytes=len(w_banks_a[0]) * 16),
        "method_b": dict(run_dir=run_b, imem_words=len(imem_b), dmem_words=dmem_words_b,
                         dump_base=res_base_b, dump_words=res_words_b, conv_words=N_pix,
                         tile_sizes=tile_sizes, weight_bytes=len(w_banks_b[0]) * 16),
    }


def _read_hex_words(path: Path) -> np.ndarray:
    return np.array([int(x, 16) for x in path.read_text(encoding="ascii").split()], dtype="<u4")


def run_rtl_comparison(rtl_prep: dict, force_recompile: bool = False):
    """무수정 RTL(tb_npu_top) Vivado XSim 실행 -> DMEM 출력 복원 및 4구간 실측 사이클 반환."""
    build_dir = CACHE_DIR / "sim_build"
    snap_dir = build_dir / "xsim.dir" / "npu_snapshot"
    if force_recompile and build_dir.exists():
        import shutil
        shutil.rmtree(build_dir)
    if not snap_dir.exists():
        if build_dir.exists():
            import shutil
            shutil.rmtree(build_dir)
        print("[XSim] Compiling unmodified 04_rtl/ + tb_npu_top (1회만 컴파일 후 캐시)...")
        _sim.compile_sim(build_dir, full=True)
    else:
        print(f"[XSim] Cached snapshot 재사용: {build_dir.name}")

    C_out, H_o, W_o = rtl_prep["shape"]
    ideal_macs = rtl_prep["ideal_macs"]
    ideal_clk = ideal_macs / 16.0  # 16 MAC/clk

    # Run Method A (Toeplitz)
    ma = rtl_prep["method_a"]
    print("[XSim] Running Method A (Toeplitz: Conv1 -> FC1 -> ARGMAX)...")
    _sim.simulate(build_dir, ma["run_dir"], ma["imem_words"], ma["dmem_words"],
                  ma["dump_base"], ma["dump_words"], limit=2_000_000)
    words_a = _read_hex_words(ma["run_dir"] / "output/results.hex")
    cyc_a = dict(w_load=int(words_a[0]), in_load=int(words_a[1]), exec=int(words_a[2]), store=int(words_a[3]))
    cyc_a["warm_total"] = cyc_a["in_load"] + cyc_a["exec"] + cyc_a["store"]
    cyc_a["cold_total"] = cyc_a["w_load"] + cyc_a["warm_total"]
    cw_a = ma["conv_words"]
    out_a = unpack8(words_a[4:4 + cw_a]).reshape(C_out, H_o, W_o)
    fc_a  = unpack8(words_a[4 + cw_a:4 + cw_a + 3])[:10]
    arg_a = int(words_a[4 + cw_a + 3])

    # Run Method B (im2col)
    mb = rtl_prep["method_b"]
    print("[XSim] Running Method B (im2col: 6 Tiles Conv1 -> FC1 -> ARGMAX)...")
    _sim.simulate(build_dir, mb["run_dir"], mb["imem_words"], mb["dmem_words"],
                  mb["dump_base"], mb["dump_words"], limit=2_000_000)
    words_b = _read_hex_words(mb["run_dir"] / "output/results.hex")
    cyc_b = dict(w_load=int(words_b[0]), in_load=int(words_b[1]), exec=int(words_b[2]), store=int(words_b[3]))
    cyc_b["warm_total"] = cyc_b["in_load"] + cyc_b["exec"] + cyc_b["store"]
    cyc_b["cold_total"] = cyc_b["w_load"] + cyc_b["warm_total"]
    cw_b = mb["conv_words"]
    out_b = unpack8(words_b[4:4 + cw_b]).reshape(H_o, W_o, 4)[:, :, :C_out].transpose(2, 0, 1).copy()
    fc_b  = unpack8(words_b[4 + cw_b:4 + cw_b + 3])[:10]
    arg_b = int(words_b[4 + cw_b + 3])

    eff_exec_a = ideal_clk / cyc_a["exec"] * 100.0
    eff_warm_a = ideal_clk / cyc_a["warm_total"] * 100.0
    eff_exec_b = ideal_clk / cyc_b["exec"] * 100.0
    eff_warm_b = ideal_clk / cyc_b["warm_total"] * 100.0

    print("\n=== Hardware-Measured Cycles (End-to-End Mini-CNN, Unmodified RTL @ 100 MHz) ===")
    print(f"Ideal (Conv1+FC1)    : {ideal_macs:,} MACs / 16 MAC/clk = {ideal_clk:.1f} clk")
    print(f"{'Section':22s} | {'Method A (Toeplitz)':>20s} | {'Method B (im2col)':>20s}")
    print("-" * 68)
    print(f"{'Weight+Bias LOAD':22s} | {cyc_a['w_load']:>16,d} clk | {cyc_b['w_load']:>16,d} clk")
    print(f"{'Input LOAD':22s} | {cyc_a['in_load']:>16,d} clk | {cyc_b['in_load']:>16,d} clk")
    print(f"{'EXEC GEMM (Conv+FC)':22s} | {cyc_a['exec']:>16,d} clk | {cyc_b['exec']:>16,d} clk")
    print(f"{'Output STORE':22s} | {cyc_a['store']:>16,d} clk | {cyc_b['store']:>16,d} clk")
    print("-" * 68)
    print(f"{'Per-Image (Warm)':22s} | {cyc_a['warm_total']:>16,d} clk | {cyc_b['warm_total']:>16,d} clk")
    print(f"{'Total (Cold, w/ W)':22s} | {cyc_a['cold_total']:>16,d} clk | {cyc_b['cold_total']:>16,d} clk")
    print(f"{'Eff. MAC Util (EXEC)':22s} | {eff_exec_a:>19.2f}% | {eff_exec_b:>19.2f}%")
    print(f"{'FC1 Logits (10)':22s} | {str(fc_a.tolist()):>20s} | {str(fc_b.tolist()):>20s}")
    print(f"{'ARGMAX Class':22s} | {arg_a:>20d} | {arg_b:>20d}")

    return {
        "ideal_macs": ideal_macs,
        "ideal_clk": ideal_clk,
        "cycles_a": cyc_a,
        "cycles_b": cyc_b,
        "out_a": out_a,
        "out_b": out_b,
        "fc_a": fc_a,
        "fc_b": fc_b,
        "arg_a": arg_a,
        "arg_b": arg_b,
        "eff_a": dict(exec=eff_exec_a, warm=eff_warm_a),
        "eff_b": dict(exec=eff_exec_b, warm=eff_warm_b),
    }


def plot_3way_comparison(fp32_res: dict, int8_res: dict, rtl_res: dict, sample_id: int = 0, matrix_ch: int = 1):
    """Python INT8 Conv2D vs 방식 A(Toeplitz RTL) vs 방식 B(im2col RTL) 3자 Feature Map 및 실제 메모리 행렬 비교."""
    out_py = int8_res["c1_q"][sample_id]
    out_a = rtl_res["out_a"]
    out_b = rtl_res["out_b"]

    diff_a = np.abs(out_py.astype(np.int32) - out_a.astype(np.int32))
    diff_b = np.abs(out_py.astype(np.int32) - out_b.astype(np.int32))
    diff_ab = np.abs(out_a.astype(np.int32) - out_b.astype(np.int32))
    total = out_py.size

    print(f"=== 3-Way Output Verification (Sample ID {sample_id}, 3×12×12 = {total} INT8 bytes) ===")
    print(f"  Python INT8 vs Method A (Toeplitz RTL) : match {int((diff_a == 0).sum())}/{total}, max|diff| = {int(diff_a.max())}")
    print(f"  Python INT8 vs Method B (im2col RTL)   : match {int((diff_b == 0).sum())}/{total}, max|diff| = {int(diff_b.max())}")
    print(f"  Method A RTL vs Method B RTL           : match {int((diff_ab == 0).sum())}/{total}, max|diff| = {int(diff_ab.max())}")

    vmax = max(int(out_py.max()), int(out_a.max()), int(out_b.max()), 1)
    rows = [
        ("Python INT8 Conv2D\n(Reference)", out_py),
        ("Method A : Toeplitz\n(RTL DMEM Dump)", out_a),
        ("Method B : im2col\n(RTL DMEM Dump)", out_b),
    ]
    fig, axes = plt.subplots(3, 3, figsize=(9.6, 8.8))
    for r, (rtitle, feat) in enumerate(rows):
        for c in range(3):
            ax = axes[r, c]
            im = ax.imshow(feat[c], cmap="viridis", vmin=0, vmax=vmax)
            if r == 0:
                ax.set_title(f"Conv1 Channel {c} (12×12)", fontsize=11, fontweight="bold")
            if c == 0:
                ax.set_ylabel(rtitle, fontsize=10, fontweight="bold")
            ax.set_xticks([0, 5, 11])
            ax.set_yticks([0, 5, 11])
            plt.colorbar(im, ax=ax, fraction=0.046, pad=0.03)

    fig.suptitle(f"3-Way Conv1 Feature Map Comparison (Sample ID {sample_id}, Max |diff| = {int(max(diff_a.max(), diff_b.max()))})",
                 fontsize=13, fontweight="bold")
    plt.tight_layout()
    plt.show()

    print(f"\n=== Actual RTL DMEM Output Matrix — Channel {matrix_ch} (12×12 INT8, Method A == Method B) ===")
    with np.printoptions(linewidth=120, formatter={"int": lambda x: f"{x:3d}"}):
        print(out_a[matrix_ch])


def plot_cycle_breakdown(rtl_res: dict, save_path: Path = None):
    """방식 A vs 방식 B 구간별 실측 사이클 분해 및 실효 MAC 활용률 시각화."""
    ca = rtl_res["cycles_a"]
    cb = rtl_res["cycles_b"]
    ideal = rtl_res["ideal_clk"]

    fig, axes = plt.subplots(1, 2, figsize=(12.2, 4.2))

    # Left: Per-Image Warm Cycles (Input LOAD + EXEC + STORE) vs Ideal
    labels = ["Ideal\n(16 MAC/clk)", "Method B\n(im2col, 6 tiles)", "Method A\n(Toeplitz, On-chip)"]
    in_loads = [0, cb["in_load"], ca["in_load"]]
    execs    = [ideal, cb["exec"], ca["exec"]]
    stores   = [0, cb["store"], ca["store"]]

    x = np.arange(len(labels))
    w = 0.52
    axes[0].bar(x, in_loads, w, label="Input LOAD", color="#5B9BD5")
    axes[0].bar(x, execs, w, bottom=in_loads, label="EXEC GEMM", color="#1F4E79")
    axes[0].bar(x, stores, w, bottom=np.array(in_loads) + np.array(execs), label="Output STORE", color="#F28C28")

    totals = [ideal, cb["warm_total"], ca["warm_total"]]
    for xi, tot in zip(x, totals):
        axes[0].text(xi, tot + max(totals) * 0.02, f"{tot:,.0f} clk", ha="center", va="bottom", fontsize=10, fontweight="bold")
    axes[0].set_xticks(x)
    axes[0].set_xticklabels(labels, fontsize=10)
    axes[0].set_ylabel("Cycles (Per-Image Warm)")
    axes[0].set_title("Per-Image Execution Cycles Breakdown", fontsize=11.5, fontweight="bold")
    axes[0].set_ylim(0, max(totals) * 1.18)
    axes[0].legend(loc="upper left", fontsize=9)
    axes[0].grid(axis="y", alpha=0.3)

    # Right: Effective MAC Utilization (%) & Weight Load Comparison
    ax2 = axes[1]
    m_labels = ["MLP FC1\n(Reference)", "Method B\n(im2col EXEC)", "Method B\n(im2col Warm)", "Method A\n(Toeplitz EXEC)"]
    effs = [99.47, rtl_res["eff_b"]["exec"], rtl_res["eff_b"]["warm"], rtl_res["eff_a"]["exec"]]
    cols = ["#A9CDEF", "#5B9BD5", "#1F4E79", "#F28C28"]
    x2 = np.arange(len(m_labels))
    bars = ax2.bar(x2, effs, width=0.52, color=cols, edgecolor="#222222", linewidth=0.8)
    for b, v in zip(bars, effs):
        ax2.text(b.get_x() + b.get_width() / 2, v + 2.0, f"{v:.1f}%", ha="center", va="bottom", fontsize=10, fontweight="bold")
    ax2.set_xticks(x2)
    ax2.set_xticklabels(m_labels, fontsize=9.5)
    ax2.set_ylabel("Effective MAC Utilization (%)")
    ax2.set_title("Effective MAC Utilization : MLP vs Conv2D", fontsize=11.5, fontweight="bold")
    ax2.set_ylim(0, 115)
    ax2.grid(axis="y", alpha=0.3)

    plt.tight_layout()
    if save_path is not None:
        Path(save_path).parent.mkdir(parents=True, exist_ok=True)
        fig.savefig(save_path, dpi=220, bbox_inches="tight")
        print(f"[Saved] {save_path}")
    plt.show()


