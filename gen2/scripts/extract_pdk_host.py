#!/usr/bin/env python3
import os
import sys
import subprocess

def main():
    try:
        import zstandard
    except ImportError:
        subprocess.run([sys.executable, "-m", "pip", "install", "zstandard"], check=True)
        import zstandard

    import zstandard as zstd
    import tarfile

    cache_dir = r"D:\richat\pdk_cache"
    version = "0fe599b2afb6708d281543108caf8310912f54af"
    target_dir = os.path.join(cache_dir, "sky130A", version)
    os.makedirs(target_dir, exist_ok=True)

    print(f"Extracting PDK archives into {target_dir}...", flush=True)

    for f in os.listdir(cache_dir):
        if f.endswith(".tar.zst"):
            src = os.path.join(cache_dir, f)
            tar_path = os.path.join(cache_dir, f[:-4])

            # Check if target folder for this component already exists
            comp_name = f[:-8] # e.g. sky130_fd_sc_hd
            comp_dir = os.path.join(target_dir, comp_name)
            if os.path.exists(comp_dir):
                print(f"Skipping {f} (already extracted).", flush=True)
                continue

            print(f"Decompressing {f}...", flush=True)
            dctx = zstd.ZstdDecompressor()
            with open(src, 'rb') as compressed, open(tar_path, 'wb') as destination:
                dctx.copy_stream(compressed, destination)

            print(f"Extracting tar for {f}...", flush=True)
            with tarfile.open(tar_path, 'r') as tar:
                tar.extractall(path=target_dir)

            if os.path.exists(tar_path):
                os.remove(tar_path)
            print(f"Successfully extracted {f}.", flush=True)

    print("All PDK archives extracted successfully on host!", flush=True)

if __name__ == "__main__":
    main()
