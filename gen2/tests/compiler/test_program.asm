# Garuda Semesta RV64IM Test Program
addi x1, x0, 10      # x1 = 10
addi x2, x0, 20      # x2 = 20
add  x3, x1, x2      # x3 = x1 + x2 = 30
mul  x4, x1, x2      # x4 = x1 * x2 = 200
sd   x3, 0(x0)       # dmem[0] = x3
ld   x5, 0(x0)       # x5 = dmem[0] = 30
ebreak               # halt
