#!/usr/bin/env python3
import os
import subprocess
import sys

def main():
    repo_dir = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    compiler_path = os.path.join(repo_dir, "tests", "compiler", "garuda_compiler.py")
    asm_path = os.path.join(repo_dir, "tests", "compiler", "test_program.asm")
    hex_path = os.path.join(repo_dir, "reports", "compiled_program.hex")

    print("=========================================================", flush=True)
    print(" GARUDA SEMESTA — CUSTOM SOFTWARE COMPILER TEST", flush=True)
    print("=========================================================", flush=True)

    cmd = [sys.executable, compiler_path, asm_path, hex_path]
    res = subprocess.run(cmd, capture_output=True, text=True)
    print(res.stdout, flush=True)

    if res.returncode == 0 and os.path.exists(hex_path):
        print("\n>>> CUSTOM COMPILER TEST PASSED — SUCCESS <<<", flush=True)
        sys.exit(0)
    else:
        print(f"\nCompilation failed:\n{res.stderr}", flush=True)
        sys.exit(1)

if __name__ == "__main__":
    main()
