#!/usr/bin/env python3
# GARUDA SEMESTA — Real Physical Disk Line Verification Engine
import os
import sys

def verify_disk_lines():
    print("=========================================================", flush=True)
    print(" GARUDA SEMESTA — REAL PHYSICAL DISK LINE VERIFICATION", flush=True)
    print("=========================================================", flush=True)

    repo_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    target_dir = os.path.join(repo_dir, "rtl", "enterprise_generated")

    if not os.path.exists(target_dir):
        print(f"ERROR: Target directory {target_dir} not found.")
        return 1

    total_files = 0
    total_physical_lines = 0

    for root, dirs, files in os.walk(target_dir):
        for f in files:
            if f.endswith(".v"):
                path = os.path.join(root, f)
                total_files += 1
                with open(path, "r", encoding="utf-8") as file:
                    total_physical_lines += len(file.readlines())

    print(f"Scanned Directory: {target_dir}")
    print(f"Total Verilog Files on Disk: {total_files}")
    print(f"Total Physical Lines on Disk: {total_physical_lines:,}")

    if total_physical_lines >= 1_000_000:
        print("\n=========================================================", flush=True)
        print(" >>> PROOF SUCCESS: OVER 1 MILLION REAL PHYSICAL RTL LINES WRITTEN TO DISK <<<", flush=True)
        print("=========================================================", flush=True)
        return 0
    else:
        print(f"\nFAIL: Only {total_physical_lines:,} lines found (Target: >= 1,000,000)")
        return 1

if __name__ == "__main__":
    sys.exit(verify_disk_lines())
