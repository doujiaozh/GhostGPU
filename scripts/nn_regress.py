from __future__ import annotations

import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BUILD = ROOT / "build"
BUILD.mkdir(exist_ok=True)


def find_tool(name: str) -> str:
    candidates = []
    env_bin = __import__("os").environ.get("IVERILOG_BIN")
    if env_bin:
        candidates.append(Path(env_bin) / (name + ".exe"))
        candidates.append(Path(env_bin) / name)
    candidates.append(Path(r"D:\iverilog\bin") / (name + ".exe"))
    candidates.append(ROOT / "tools" / "iverilog" / "bin" / (name + ".exe"))
    for c in candidates:
        if c.exists():
            return str(c)
    found = shutil.which(name)
    if found:
        return found
    raise SystemExit("tool not found: " + name)


def main() -> int:
    subprocess.run([sys.executable, str(ROOT / "scripts" / "gen_nn.py")], check=True, cwd=str(ROOT))
    expected = json.loads((BUILD / "nn_expected.json").read_text(encoding="utf-8"))

    iv = find_tool("iverilog")
    vv = find_tool("vvp")
    rtl = [ROOT / "rtl" / n for n in ["g.v", "m.v", "s.v", "x.v", "z.v"]]
    tb = ROOT / "tb" / "t_nn.v"
    out_vvp = BUILD / "nn.vvp"

    comp = subprocess.run(
        [iv, "-g2012", "-Wall", "-o", str(out_vvp)] + [str(p) for p in rtl] + [str(tb)],
        cwd=str(ROOT), stdout=subprocess.PIPE, stderr=subprocess.PIPE
    )
    if comp.returncode != 0:
        sys.stderr.write(comp.stderr.decode("utf-8", errors="replace"))
        return 1

    sim = subprocess.run([vv, str(out_vvp)], cwd=str(ROOT), stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    out = sim.stdout.decode("utf-8", errors="replace")
    print(out, end="")
    if sim.returncode != 0:
        sys.stderr.write(sim.stderr.decode("utf-8", errors="replace"))
        return 2

    m = re.search(r"NN_PRED\s+(\d+)", out)
    if not m:
        print("NN_FAIL: no NN_PRED in output")
        return 3
    pred = int(m.group(1))
    if pred != expected["pred"]:
        print("NN_FAIL: pred", pred, "expected", expected["pred"])
        return 4
    if "NN_PASS" not in out:
        print("NN_FAIL: NN_PASS missing")
        return 5
    print("NN_REGRESSION_OK pred", pred)
    return 0


if __name__ == "__main__":
    sys.exit(main())