#!/usr/bin/env python3
import os
import shutil

def main():
    cache_dir = r"D:\richat\pdk_cache"
    version = "0fe599b2afb6708d281543108caf8310912f54af"
    version_dir = os.path.join(cache_dir, "versions", "sky130A", version)
    sky130A_root = os.path.join(cache_dir, "sky130A")
    os.makedirs(sky130A_root, exist_ok=True)

    # Move everything from version_dir into sky130A_root
    if os.path.exists(version_dir):
        for item in os.listdir(version_dir):
            if item == "sky130A": # avoid nested sky130A if any
                sub = os.path.join(version_dir, "sky130A")
                for subitem in os.listdir(sub):
                    s = os.path.join(sub, subitem)
                    d = os.path.join(sky130A_root, subitem)
                    if os.path.exists(d):
                        if os.path.isdir(d):
                            shutil.rmtree(d, ignore_errors=True)
                        else:
                            os.remove(d)
                    shutil.move(s, d)
                continue

            s = os.path.join(version_dir, item)
            d = os.path.join(sky130A_root, item)
            if os.path.exists(d):
                if os.path.isdir(d):
                    shutil.rmtree(d, ignore_errors=True)
                else:
                    os.remove(d)
            shutil.move(s, d)

    print("PDK successfully structured at pdk_cache/sky130A/ for OpenLane!", flush=True)

if __name__ == "__main__":
    main()
