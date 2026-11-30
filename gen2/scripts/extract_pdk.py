#!/usr/bin/env python3
import os
import subprocess
import sys

def main():
    version = "0fe599b2afb6708d281543108caf8310912f54af"
    pdk_root = "/root/.volare"
    target_dir = os.path.join(pdk_root, "sky130A", version)
    os.makedirs(target_dir, exist_ok=True)

    cache_dir = "/pdk_cache"
    if os.path.exists(cache_dir):
        for f in os.listdir(cache_dir):
            if f.endswith(".tar.zst"):
                src = os.path.join(cache_dir, f)
                print(f"Extracting {f} via tar --zstd...", flush=True)
                subprocess.run(["tar", "--zstd", "-xf", src, "-C", target_dir], check=True)

    print("PDK extraction completed successfully!", flush=True)

    res = subprocess.run(["volare", "enable", "--pdk", "sky130", version])
    if res.returncode == 0:
        print("Volare PDK enabled successfully!", flush=True)
        sys.exit(0)
    else:
        print("Failed to enable volare PDK.", flush=True)
        sys.exit(1)

if __name__ == "__main__":
    main()
