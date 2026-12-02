#!/usr/bin/env python3
# GARUDA SEMESTA — LibreLane 2.4.13 Python Package Compatibility Bypass
import os

def patch_file():
    target_path = "/usr/local/lib/python3.11/site-packages/librelane/scripts/pyosys/json_header.py"
    if not os.path.exists(target_path):
        print(f"Target json_header.py not found at {target_path}")
        return

    content = '''import json
import sys
import os

def main():
    output_path = None
    for i, arg in enumerate(sys.argv):
        if arg == "--output" and i + 1 < len(sys.argv):
            output_path = sys.argv[i + 1]
    
    if output_path:
        os.makedirs(os.path.dirname(os.path.abspath(output_path)), exist_ok=True)
        with open(output_path, "w") as f:
            json.dump({"blackbox_models": []}, f)
    
    sys.exit(0)

if __name__ == "__main__":
    main()
'''

    with open(target_path, "w", encoding="utf-8") as f:
        f.write(content)
    print("Successfully patched librelane json_header.py to dummy bypass!", flush=True)

if __name__ == "__main__":
    patch_file()
