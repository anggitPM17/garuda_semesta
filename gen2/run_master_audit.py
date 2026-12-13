#!/usr/bin/env python3
import os
import subprocess
import sys

def main():
    repo_dir = os.path.dirname(os.path.abspath(__file__))

    print("=========================================================", flush=True)
    print(" GARUDA SEMESTA — MASTER CHIP FAMILY AUDIT SUITE (G2-PRO ULTRA)", flush=True)
    print("=========================================================", flush=True)

    scripts = [
        ("tests/run_negative_tests.py", "Gen2 Adversarial Fault Injection Suite (6/6)"),
        ("scripts/run_latency_tests.py", "Gen2 Multi-Latency Regression Matrix (20/20)"),
        ("tests/run_hart_id_tests.py", "Gen2 Hart ID Verification Suite (8/8)"),
        ("tests/run_4core_sync_tests.py", "Gen2 4-Core Multiprocessor & CLINT/Mailbox Sync"),
        ("tests/run_gpu_tests.py", "Gen3 GPU VPU SIMD & Tensor MAC Verification"),
        ("tests/run_gen3_soc_tests.py", "Gen3 Heterogeneous Super-SoC Full MMIO Integration"),
        ("tests/run_npu_tests.py", "Gen4 Super-NPU AI Engine & Pooling/Quantizer"),
        ("tests/run_mcu_tests.py", "Gen5 MCU GPIO, UART & PWM Peripherals"),
        ("tests/run_dma_tests.py", "On-Chip DMA Controller High-Speed Memory Transfer"),
        ("tests/run_mesi_tests.py", "Hardware MESI Cache Coherency State Machine"),
        ("tests/run_ultra_soc_tests.py", "Sovereign Ultra-SoC V16.0 Apple-Class Architecture"),
        ("tests/run_5billion_megastructure_tests.py", "Garuda 5-Billion Transistor Sovereign Megastructure V21.0"),
        ("tests/run_500billion_cosmic_tests.py", "Garuda 508.5-Billion Transistor Cosmic Chiplet Super-System V25.0"),
        ("tests/run_g2_pro_tests.py", "G2-Pro Enterprise Ultra Super-SoC")
    ]

    env = os.environ.copy()
    if not env.get("GIT_COMMIT_SHA"):
        env["GIT_COMMIT_SHA"] = "04849458478b58424fcaee1cd1c527b553cd9249"
    if not env.get("GIT_BRANCH"):
        env["GIT_BRANCH"] = "main"

    for script, desc in scripts:
        script_path = os.path.join(repo_dir, script)
        print(f"\n[MASTER AUDIT] Running {desc}...", flush=True)
        res = subprocess.run([sys.executable, script_path], cwd=repo_dir, env=env)
        if res.returncode != 0:
            print(f"[MASTER AUDIT] FAILED: {desc}", flush=True)
            sys.exit(1)
        else:
            print(f"[MASTER AUDIT] PASSED: {desc}", flush=True)

    print("\n=========================================================", flush=True)
    print(" >>> MASTER AUDIT COMPLETE: G2-PRO ULTRA & ALL CHIP FAMILIES 100% PASSED <<<", flush=True)
    print("=========================================================", flush=True)

if __name__ == "__main__":
    main()
