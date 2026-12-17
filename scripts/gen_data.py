from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
DATA.mkdir(parents=True, exist_ok=True)

a = ["{0:08x}".format(((i * 7 + 3) % 11) + 1) for i in range(64)]
b = ["{0:08x}".format(((i * 5 + 2) % 13) + 1) for i in range(64)]

(DATA / "a.hex").write_text("\n".join(a) + "\n", encoding="ascii")
(DATA / "b.hex").write_text("\n".join(b) + "\n", encoding="ascii")
print("generated data/a.hex and data/b.hex")
