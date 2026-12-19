import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
BUILD = ROOT / "build"
DATA.mkdir(exist_ok=True)
BUILD.mkdir(exist_ok=True)

# 8 classes, 8-dim prototypes
W = [
    [10, 0, 0, 0, 0, 0, 0, 0],
    [0, 10, 0, 0, 0, 0, 0, 0],
    [0, 0, 10, 0, 0, 0, 0, 0],
    [0, 0, 0, 10, 0, 0, 0, 0],
    [0, 0, 0, 0, 10, 0, 0, 0],
    [0, 0, 0, 0, 0, 10, 0, 0],
    [0, 0, 0, 0, 0, 0, 10, 0],
    [0, 0, 0, 0, 0, 0, 0, 10],
]

# input close to class 5
X = [1, 0, 0, 0, 0, 9, 1, 0]

# flatten X row-major into A[64], first 8 entries
A = X + [0] * 56

# flatten W row-major into B[64]
B = [v for row in W for v in row]

# reference: y = A(1x8) * W(8x8) => 1x8
Y = []
for j in range(8):
    s = sum(A[i] * B[i * 8 + j] for i in range(8))
    Y.append(s & 0xFFFFFFFF)

pred = max(range(8), key=lambda i: Y[i])

(DATA / "nn_x.hex").write_text("\n".join(f"{v:08x}" for v in A) + "\n", encoding="ascii")
(DATA / "nn_w.hex").write_text("\n".join(f"{v:08x}" for v in B) + "\n", encoding="ascii")
(BUILD / "nn_expected.json").write_text(
    json.dumps({"Y": Y, "pred": pred}, indent=2), encoding="utf-8"
)
print("Y", Y)
print("pred", pred)