#!/usr/bin/env python3
import os
import shutil

def main():
    base = r"D:\richat\pdk_cache\versions\sky130A\0fe599b2afb6708d281543108caf8310912f54af"
    sub_sky130A = os.path.join(base, "sky130A")
    if os.path.exists(sub_sky130A):
        for item in os.listdir(sub_sky130A):
            s = os.path.join(sub_sky130A, item)
            d = os.path.join(base, item)
            if os.path.exists(d):
                if os.path.isdir(d):
                    shutil.rmtree(d, ignore_errors=True)
                else:
                    os.remove(d)
            shutil.move(s, d)
        os.rmdir(sub_sky130A)

    info_path = os.path.join(base, "info.json")
    with open(info_path, "w") as f:
        f.write('{"git_url": "https://github.com/google/sky130-edks", "commit": "0fe599b2afb6708d281543108caf8310912f54af"}\n')

    print("PDK structure fixed and info.json created successfully!", flush=True)

if __name__ == "__main__":
    main()
