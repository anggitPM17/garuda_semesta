#!/usr/bin/env python3
import os
import shutil

def main():
    version = "0fe599b2afb6708d281543108caf8310912f54af"
    base = f"D:\\richat\\pdk_cache\\versions\\sky130A\\{version}"
    sky130A_sub = os.path.join(base, "sky130A")
    os.makedirs(sky130A_sub, exist_ok=True)

    for item in os.listdir(base):
        if item in ["sky130A", "sky130B", "info.json"]:
            continue
        s = os.path.join(base, item)
        d = os.path.join(sky130A_sub, item)
        if os.path.isdir(s):
            if os.path.exists(d):
                shutil.rmtree(d, ignore_errors=True)
            shutil.move(s, d)
            print(f"Moved {item} into sky130A/", flush=True)

    print("Volare PDK folder structure successfully organized!", flush=True)

if __name__ == "__main__":
    main()
