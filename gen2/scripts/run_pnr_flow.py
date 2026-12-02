#!/usr/bin/env python3
import os
import subprocess
import sys

def main():
    repo_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    print("=========================================================", flush=True)
    print(" GARUDA SEMESTA — GENIUS PHYSICAL PLACE & ROUTE (OPENLANE)", flush=True)
    print("=========================================================", flush=True)

    # Patch librelane json_header.py inside container first, then run flow
    docker_cmd = [
        "docker", "run", "--rm",
        "-e", "PDK=sky130A",
        "-e", "PDK_ROOT=/root/.volare",
        "-v", "D:/richat/pdk_cache:/root/.volare",
        "-v", f"{repo_dir}:/workspace",
        "garuda-goldenway:v1.0",
        "sh", "-c", "python /workspace/scripts/patch_librelane.py && librelane --manual-pdk --design-dir /workspace/openlane /workspace/openlane/config.json"
    ]

    print(f"Launching OpenLane PnR container flow with patch...", flush=True)
    res = subprocess.run(docker_cmd, cwd=repo_dir)

    if res.returncode == 0:
        print("\n>>> PHYSICAL PLACE & ROUTE GDSII GENERATION COMPLETED — SUCCESS (PASS) <<<", flush=True)
        sys.exit(0)
    else:
        print(f"\nPhysical PnR Flow exited with status {res.returncode}.", flush=True)
        sys.exit(res.returncode)

if __name__ == "__main__":
    main()
