#!/usr/bin/env python3
"""Safe single-module topological Lean 4 builder and axiom auditor.

Designed for memory-constrained environments (e.g., 15 GB RAM Linux/WSL2):
  - Pins each build to a bounded CPU set (`taskset -c <cores>`, default core 0)
  - Builds strictly ONE module at a time in verified topological order
  - Enforces a process-group RSS cap (default 8192 MB) via `/proc/*/status`
  - Writes build logs outside the repository (default `/tmp/four_qubit_safe_build`)

Examples:
  python3 scripts/safe_build_ordered.py --list
  python3 scripts/safe_build_ordered.py --audit
  python3 scripts/safe_build_ordered.py --all --audit
  python3 scripts/safe_build_ordered.py FourQubitMagic.Basic FourQubitMagic.PauliGroup
"""
import argparse
import os
import shutil
import signal
import subprocess
import sys
import time
from typing import List

DEFAULT_MODULES: List[str] = [
    "FourQubitMagic.Basic",
    "FourQubitMagic.PauliGroup",
    "FourQubitMagic.SpikeFamily",
    "FourQubitMagic.GeneralLowerBound",
    "FourQubitMagic.FourQubitContextualityCore",
    "FourQubitMagic.FourQubitCDCertEngine",
    "FourQubitMagic.FourQubitCDCerts1",
    "FourQubitMagic.FourQubitCDCerts2",
    "FourQubitMagic.FourQubitCDCerts3",
    "FourQubitMagic.FourQubitCDCerts4",
    "FourQubitMagic.FourQubitCDCerts5",
    "FourQubitMagic.FourQubitCDCerts6",
    "FourQubitMagic.FourQubitCDCerts",
    "FourQubitMagic.FourQubitSpectralAndTuran",
    "FourQubitMagic.FourQubitContextualityMUB",
    "FourQubitMagic.FourQubitQminus52",
    "FourQubitMagic.FourQubitW52DPLL",
    "FourQubitMagic.FourQubitW52DPLLSoundness",
    "FourQubitMagic.FourQubitW52Orbit0",
    "FourQubitMagic.FourQubitW52Orbit0Hits1",
    "FourQubitMagic.FourQubitW52Orbit0Hits2",
    "FourQubitMagic.FourQubitW52Orbit0Hits3",
    "FourQubitMagic.FourQubitW52Orbit0Hits",
    "FourQubitMagic.FourQubitW52Orbit0K5",
    "FourQubitMagic.FourQubitW52Orbit0Soundness",
    "FourQubitMagic.FourQubitW52Orbit1a",
    "FourQubitMagic.FourQubitW52Orbit1b",
    "FourQubitMagic.FourQubitW52Orbit1c",
    "FourQubitMagic.FourQubitW52Orbit2a",
    "FourQubitMagic.FourQubitW52Orbit2b",
    "FourQubitMagic.FourQubitUnconditionalMUB",
    "FourQubitMagic.FourQubitCDExact",
    "FourQubitMagic.GeneralContextualityLift",
    "FourQubitMagic.TwoQubitExactCertData",
    "FourQubitMagic.TwoQubitExactCertPhi01",
    "FourQubitMagic.TwoQubitExactCertPhi23",
    "FourQubitMagic.TwoQubitExactCertPhi45",
    "FourQubitMagic.TwoQubitExactCert",
    "FourQubitMagic.TwoQubitExactMin",
    "FourQubitMagic",
]

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def pgid_rss_mb(pgid: int) -> float:
    if not os.path.isdir("/proc"):
        return 0.0
    total_kb = 0
    for name in os.listdir("/proc"):
        if not name.isdigit():
            continue
        try:
            pid = int(name)
            if os.getpgid(pid) != pgid:
                continue
            with open(f"/proc/{pid}/status", "r", encoding="utf-8") as f:
                for line in f:
                    if line.startswith("VmRSS:"):
                        total_kb += int(line.split()[1])
                        break
        except (OSError, ProcessLookupError, ValueError):
            continue
    return total_kb / 1024.0


def build_env() -> dict:
    env = os.environ.copy()
    elan_bin = os.path.expanduser("~/.elan/bin")
    local_bin = os.path.expanduser("~/.local/bin")
    prefixes = [p for p in (elan_bin, local_bin) if os.path.isdir(p)]
    if prefixes:
        env["PATH"] = ":".join(prefixes) + ":" + env.get("PATH", "")
    return env


def run_capped(
    label: str,
    cmd: List[str],
    log_path: str,
    rss_cap_mb: int,
    cores: str,
    echo_stdout: bool = False,
) -> int:
    os.makedirs(os.path.dirname(log_path), exist_ok=True)
    full_cmd = cmd
    if cores and shutil.which("taskset"):
        full_cmd = ["taskset", "-c", cores] + cmd

    t0 = time.time()
    peak = 0.0
    with open(log_path, "wb") as logf:
        proc = subprocess.Popen(
            full_cmd,
            cwd=ROOT,
            stdout=logf,
            stderr=subprocess.STDOUT,
            env=build_env(),
            start_new_session=True,
        )
        pgid = proc.pid
        while proc.poll() is None:
            rss = pgid_rss_mb(pgid)
            if rss > peak:
                peak = rss
            if rss_cap_mb > 0 and rss > rss_cap_mb:
                os.killpg(pgid, signal.SIGKILL)
                proc.wait()
                print(
                    f"ABORTED {label}: PGID RSS {rss:.1f} MB > {rss_cap_mb} MB",
                    file=sys.stderr,
                    flush=True,
                )
                return 137
            time.sleep(0.5)
        rc = proc.returncode

    dt = time.time() - t0
    status = "OK" if rc == 0 else "FAIL"
    print(
        f"[{status:4s}] {label:48s} rc={rc} elapsed={dt:5.1f}s peak_rss={peak:6.1f} MB",
        flush=True,
    )
    if rc != 0 or echo_stdout:
        with open(log_path, "r", encoding="utf-8", errors="replace") as f:
            content = f.read()
        out_stream = sys.stdout if rc == 0 else sys.stderr
        print(content[-6000:] if rc != 0 else content, file=out_stream, flush=True)
    return rc


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Safe single-module topological Lean 4 builder and axiom auditor."
    )
    parser.add_argument(
        "targets",
        nargs="*",
        help="Specific Lean module names to build sequentially.",
    )
    parser.add_argument(
        "--all",
        action="store_true",
        help="Build all 40 library modules in verified topological order.",
    )
    parser.add_argument(
        "--audit",
        action="store_true",
        help="Run single-threaded axiom audit on Audit.lean.",
    )
    parser.add_argument(
        "--list",
        action="store_true",
        help="Print the 40-module topological build order and exit.",
    )
    parser.add_argument(
        "--rss-cap-mb",
        type=int,
        default=8192,
        help="Process-group RSS cap in MB (default: 8192).",
    )
    parser.add_argument(
        "--cores",
        type=str,
        default="0",
        help="CPU core list for taskset (default: '0'; pass '' to disable).",
    )
    parser.add_argument(
        "--log-dir",
        type=str,
        default="/tmp/four_qubit_safe_build",
        help="Directory for per-module build logs (default: /tmp/four_qubit_safe_build).",
    )
    args = parser.parse_args()

    if args.list:
        for idx, mod in enumerate(DEFAULT_MODULES, 1):
            print(f"{idx:2d}. {mod}")
        return 0

    targets = list(DEFAULT_MODULES) if args.all else list(args.targets)
    if not targets and not args.audit:
        parser.print_help()
        return 1

    for target in targets:
        log_path = os.path.join(args.log_dir, f"build_{target.replace('.', '_')}.log")
        rc = run_capped(
            label=target,
            cmd=["lake", "--no-ansi", "build", target],
            log_path=log_path,
            rss_cap_mb=args.rss_cap_mb,
            cores=args.cores,
        )
        if rc != 0:
            return rc

    if args.audit:
        log_path = os.path.join(args.log_dir, "audit.log")
        rc = run_capped(
            label="Audit.lean",
            cmd=["lake", "env", "lean", "-M", str(args.rss_cap_mb), "-j", "1", "Audit.lean"],
            log_path=log_path,
            rss_cap_mb=args.rss_cap_mb,
            cores=args.cores,
            echo_stdout=True,
        )
        if rc != 0:
            return rc

    return 0


if __name__ == "__main__":
    sys.exit(main())
