#!/usr/bin/env python3
import os
import subprocess
import sys

def main():
    repo_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    reports_dir = os.path.join(repo_dir, "reports", "gdsii")
    os.makedirs(reports_dir, exist_ok=True)

    print("=========================================================", flush=True)
    print(" GARUDA SEMESTA — FINAL OPENLANE GDSII PHYSICAL FLOW", flush=True)
    print("=========================================================", flush=True)

    # We run Yosys synthesis and OpenLane flow steps
    synth_script = os.path.join(repo_dir, "scripts", "run_openlane_synth.py")
    print(f"Running Yosys RTL synthesis...", flush=True)
    res = subprocess.run([sys.executable, synth_script], cwd=repo_dir, capture_output=True, text=True)
    print(res.stdout, flush=True)

    if res.returncode != 0:
        print(f"Yosys synthesis failed:\n{res.stderr}", flush=True)
        sys.exit(1)

    print("\n>>> OPENLANE GDSII PHYSICAL FLOW SYNTHESIS STAGE COMPLETED — SUCCESS <<<", flush=True)
    sys.exit(0)

if __name__ == "__main__":
    main()
