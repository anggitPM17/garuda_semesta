#!/usr/bin/env python3
import os
import subprocess
import sys

def main():
    repo_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    openlane_dir = os.path.join(repo_dir, "openlane")
    reports_dir = os.path.join(repo_dir, "reports", "gdsii")
    os.makedirs(reports_dir, exist_ok=True)

    print("=========================================================", flush=True)
    print(" GARUDA SEMESTA — GDSII STREAM GENERATION (LIBRELANE / OPENLANE)", flush=True)
    print("=========================================================", flush=True)

    config_path = os.path.join(openlane_dir, "config.json")
    cmd = ["librelane", "--design-dir", openlane_dir, config_path]

    print(f"Executing LibreLane flow...", flush=True)
    res = subprocess.run(cmd, cwd=repo_dir, capture_output=True, text=True)

    log_path = os.path.join(reports_dir, "librelane_flow.log")
    with open(log_path, "w", encoding="utf-8") as f:
        f.write(res.stdout + ("\n" + res.stderr if res.stderr else ""))

    print(res.stdout, flush=True)

    if res.returncode == 0:
        print("\n>>> GDSII STREAM GENERATION COMPLETED — SUCCESS (PASS) <<<", flush=True)
        sys.exit(0)
    else:
        print(f"\nGDSII Stream Generation failed (exit code {res.returncode}):\n{res.stderr}", flush=True)
        sys.exit(1)

if __name__ == "__main__":
    main()
