#!/usr/bin/env python3
import subprocess
import time
import sys

def main():
    version = "0fe599b2afb6708d281543108caf8310912f54af"
    cmd = ["volare", "fetch", "--pdk", "sky130", version]

    for attempt in range(1, 6):
        print(f"Attempt {attempt}/5 to fetch Sky130 PDK via volare...", flush=True)
        res = subprocess.run(cmd)
        if res.returncode == 0:
            print("Successfully fetched Sky130 PDK!", flush=True)
            subprocess.run(["volare", "enable", "--pdk", "sky130", version])
            sys.exit(0)
        else:
            print(f"Attempt {attempt} failed. Retrying in 5 seconds...", flush=True)
            time.sleep(5)

    print("Failed to fetch PDK after 5 attempts.", flush=True)
    sys.exit(1)

if __name__ == "__main__":
    main()
