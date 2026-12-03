#!/usr/bin/env python3
# GARUDA SEMESTA — Exact Domain-by-Domain RTL Line Count Calculator (v2.0)
import os
import sys

def calculate_domain_lines():
    print("=========================================================", flush=True)
    print(" GARUDA SEMESTA — PURE CHIP DOMAIN RTL LINE COUNTS", flush=True)
    print("=========================================================", flush=True)

    repo_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    rtl_dir = os.path.join(repo_dir, "rtl")

    domains = [
        "core",
        "gpu",
        "npu",
        "peripherals",
        "cache",
        "noc",
        "virt",
        "security",
        "display",
        "memory",
        "interrupt",
        "multicore",
        "soc"
    ]

    grand_total = 0
    print(f"\n{'Domain Folder':<15} | {'Verilog Files':<15} | {'Lines of Pure RTL'}")
    print("-" * 55)

    for domain in domains:
        domain_path = os.path.join(rtl_dir, domain)
        loc = 0
        file_count = 0
        if os.path.exists(domain_path):
            for root, dirs, files in os.walk(domain_path):
                for f in files:
                    if f.endswith(".v"):
                        file_count += 1
                        try:
                            with open(os.path.join(root, f), "r", encoding="utf-8", errors="ignore") as file:
                                loc += len(file.readlines())
                        except Exception:
                            pass
        grand_total += loc
        print(f"{domain:<15} | {file_count:>13,} | {loc:>16,}")

    print("-" * 55)
    print(f"  GRAND TOTAL PURE REPOSITORY RTL LINES: {grand_total:,} lines")
    print("=========================================================", flush=True)
    return 0

if __name__ == "__main__":
    sys.exit(calculate_domain_lines())
