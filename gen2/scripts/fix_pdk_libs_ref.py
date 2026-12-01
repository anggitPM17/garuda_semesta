#!/usr/bin/env python3
import os
import shutil

def main():
    sky130A_root = r"D:\richat\pdk_cache\sky130A"
    libs_ref = os.path.join(sky130A_root, "libs.ref")
    os.makedirs(libs_ref, exist_ok=True)

    for item in os.listdir(sky130A_root):
        if item in ["libs.ref", "libs.tech", ".config"]:
            continue
        s = os.path.join(sky130A_root, item)
        d = os.path.join(libs_ref, item)
        if os.path.isdir(s):
            if os.path.exists(d):
                shutil.rmtree(d, ignore_errors=True)
            shutil.move(s, d)
            print(f"Moved {item} into libs.ref/", flush=True)

    print("PDK libraries successfully placed inside libs.ref/", flush=True)

if __name__ == "__main__":
    main()
