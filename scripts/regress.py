#!/usr/bin/env python3
"""Cross-platform regression and optional VCD waveform check for GhostGPU."""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BUILD = ROOT / "build"


def find_tool(name: str):
    candidates = []
    env_bin = os.environ.get("IVERILOG_BIN")
    if env_bin:
        candidates.append(Path(env_bin) / (name + ".exe"))
        candidates.append(Path(env_bin) / name)
    candidates.append(ROOT / "tools" / "iverilog" / "bin" / (name + ".exe"))
    candidates.append(Path(r"D:\iverilog\bin") / (name + ".exe"))
    for c in candidates:
        if c.exists():
            return str(c)
    found = shutil.which(name)
    if found:
        return found
    raise SystemExit("tool not found: %s (set IVERILOG_BIN or install Icarus Verilog)" % name)


def sha256_file(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--vcd", action="store_true", help="enable VCD waveform dump")
    parser.add_argument("--json", default="", help="write JSON summary to this path")
    args = parser.parse_args()

    BUILD.mkdir(parents=True, exist_ok=True)
    subprocess.run([sys.executable, str(ROOT / "scripts" / "gen_data.py")], check=True, cwd=str(ROOT))

    iv = find_tool("iverilog")
    vv = find_tool("vvp")

    rtl = sorted((ROOT / "rtl").glob("*.v"))
    tb = ROOT / "tb" / "t.v"
    sources = [str(p) for p in rtl] + [str(tb)]
    out_vvp = BUILD / "sim.vvp"

    compile_cmd = [iv, "-g2012", "-Wall", "-o", str(out_vvp)] + sources
    comp = subprocess.run(compile_cmd, cwd=str(ROOT), stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if comp.returncode != 0:
        sys.stderr.write(comp.stderr.decode("utf-8", errors="replace"))
        return 1

    run_cmd = [vv, str(out_vvp)]
    if args.vcd:
        wave = BUILD / "wave.vcd"
        if wave.exists():
            wave.unlink()
        run_cmd.append("+vcd")

    sim = subprocess.run(run_cmd, cwd=str(ROOT), stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    out = sim.stdout.decode("utf-8", errors="replace")
    err = sim.stderr.decode("utf-8", errors="replace")
    print(out, end="")
    if err.strip():
        sys.stderr.write(err)

    checks = {
        "PASS": "PASS" in out,
        "PIX_13": "PIX 13" in out,
        "C0_line": "C0 335 452 231 439 348 283 426 322" in out,
    }

    wave_info = {}
    if args.vcd:
        wave = BUILD / "wave.vcd"
        exists = wave.exists()
        size = wave.stat().st_size if exists else 0
        wave_info = {
            "path": str(wave.relative_to(ROOT)),
            "exists": exists,
            "bytes": size,
            "sha256": sha256_file(wave) if exists and size > 0 else "",
        }
        checks["VCD"] = exists and size > 0

    summary = {
        "compile_rc": comp.returncode,
        "sim_rc": sim.returncode,
        "checks": checks,
        "stdout_sha256": hashlib.sha256(out.encode("utf-8")).hexdigest(),
        "wave": wave_info,
    }

    if args.json:
        out_path = Path(args.json)
        if not out_path.is_absolute():
            out_path = ROOT / out_path
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_text(json.dumps(summary, indent=2, ensure_ascii=False), encoding="utf-8")
        print("wrote", out_path)

    failed = [k for k, ok in checks.items() if not ok] + ([ "sim_rc" ] if sim.returncode != 0 else [])
    if failed:
        print("FAILED:", ", ".join(failed))
        return 2
    print("REGRESSION OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
