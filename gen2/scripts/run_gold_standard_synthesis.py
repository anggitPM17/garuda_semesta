#!/usr/bin/env python3
# GARUDA SEMESTA — Gold Standard Transistor Synthesis & 12-Agent Execution Runner
import os
import subprocess
import sys
import time

def main():
    repo_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    print("=========================================================", flush=True)
    print(" GARUDA SEMESTA — GOLD STANDARD 12-AGENT TRANSISTOR SYNTHESIS", flush=True)
    print("=========================================================", flush=True)

    # Execute the 12-Agent Orchestrator
    orchestrator_script = os.path.join(repo_dir, "agents", "garuda_multi_agent_orchestrator.py")
    print(f"Launching 12 Autonomous AI Agents locally...", flush=True)

    res = subprocess.run([sys.executable, orchestrator_script], cwd=repo_dir, capture_output=True, text=True)
    print(res.stdout, flush=True)

    if res.returncode != 0:
        print(f"Agent Orchestrator encountered errors:\n{res.stderr}", flush=True)
        sys.exit(1)

    # Verify Transistor Count Calculations
    verify_script = os.path.join(repo_dir, "tests", "verify_transistor_counts.py")
    print(f"Recalculating exact sovereign transistor yields across all models...", flush=True)

    v_res = subprocess.run([sys.executable, verify_script], cwd=repo_dir)
    if v_res.returncode != 0:
        print("Transistor verification proof failed.", flush=True)
        sys.exit(1)

    print("\n=========================================================", flush=True)
    print(" >>> GOLD STANDARD TRANSISTOR SYNTHESIS COMPLETE: 508.5B CERTIFIED <<<", flush=True)
    print("=========================================================", flush=True)
    sys.exit(0)

if __name__ == "__main__":
    main()
