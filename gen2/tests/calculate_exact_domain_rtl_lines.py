#!/usr/bin/env python3
# GARUDA SEMESTA — Exact Domain-by-Domain RTL Line Count Calculator
import os
import sys

def calculate_domain_lines():
    print("=========================================================", flush=True)
    print(" GARUDA SEMESTA — EXACT DOMAIN-BY-DOMAIN RTL LINE COUNTS", flush=True)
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
    print(f"\n{'Domain Folder':<15} | {'File Name':<42} | {'Lines of RTL'}")
    print("-" * 75)

    for domain in domains:
        domain_path = os.path.join(rtl_dir, domain)
        if os.path.exists(domain_path):
            for root, dirs, files in os.walk(domain_path):
                for f in files:
                    if f.endswith(".v"):
                        file_path = os.path.join(root, f)
                        try:
                            with open(file_path, "r", encoding="utf-8", errors="ignore") as file:
                                lines = len(file.readlines())
                                grand_total += lines
                                print(f"{domain:<15} | {f:<42} | {lines:>6,}")
                        except Exception:
                            pass

    print("-" * 75)
    print(f"  GRAND TOTAL REPOSITORY RTL LINES: {grand_total:,} lines")
    print("=========================================================", flush=True)
    return 0

if __name__ == "__main__":
    sys.exit(calculate_domain_lines())
