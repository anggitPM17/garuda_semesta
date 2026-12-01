#!/usr/bin/env python3
import os
import shutil

def main():
    base = r"D:\richat\pdk_cache\versions\sky130A\0fe599b2afb6708d281543108caf8310912f54af"
    libs_ref = os.path.join(base, "libs.ref")
    if os.path.exists(libs_ref):
        for item in os.listdir(libs_ref):
            s = os.path.join(libs_ref, item)
            d = os.path.join(base, item)
            if os.path.exists(d):
                if os.path.isdir(d):
                    shutil.rmtree(d, ignore_errors=True)
                else:
                    os.remove(d)
            shutil.move(s, d)
        shutil.rmtree(libs_ref, ignore_errors=True)
    print("PDK libs moved to root version directory successfully!", flush=True)

if __name__ == "__main__":
    main()
