# =========================================================
# GARUDA SEMESTA — GENIUS MANUAL FLOORPLAN CONFIGURATION (FLOORPLAN.TCL)
# Target: garuda_gen3_heterogeneous_soc (4-Core CPU + GPU + NPU + Crypto + FB + MCU)
# =========================================================

# 1. Die & Core Area Definition (Microns)
# Setting die bounding box for a robust heterogeneous multi-core Super-SoC die
set ::env(FP_PDN_CORE_RING) 1
set ::env(FP_CORE_UTIL) 40
set ::env(FP_ASPECT_RATIO) 1.0
set ::env(FP_IO_MODE) 1 ;# 1 = equidistant pin placement

# 2. Tap Cell and Decap Placement Configuration
set ::env(FP_TAPCELL_DIST) 13
set ::env(FP_IO_VMETAL) 4
set ::env(FP_IO_HMETAL) 3

# 3. Power Distribution Network (PDN) Grid Configuration
set ::env(VDD_NETS) [list {vccd1} {vccd2} {vdda1} {vdda2}]
set ::env(GND_NETS) [list {vssd1} {vssd2} {vssa1} {vssa2}]
set ::env(FP_PDN_UPPER_LAYER) met5
set ::env(FP_PDN_LOWER_LAYER) met4
set ::env(FP_PDN_VOFFSET) 16.5
set ::env(FP_PDN_HOFFSET) 16.5
set ::env(FP_PDN_VPITCH) 150.0
set ::env(FP_PDN_HPITCH) 150.0
set ::env(FP_PDN_VWIDTH) 3.1
set ::env(FP_PDN_HWIDTH) 3.1

# 4. Placement & Routing Density Constraints
set ::env(PL_TARGET_DENSITY_PCT) 55
set ::env(ROUTING_COARSE_ITERS) 10
set ::env(GLB_RT_OVERFLOW_ITERS) 50

puts ">>> GARUDA SEMESTA: Manual Floorplan .tcl successfully loaded for Heterogeneous Super-SoC <<<"
