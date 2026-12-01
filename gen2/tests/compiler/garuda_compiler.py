#!/usr/bin/env python3
# GARUDA SEMESTA — Custom Software Compiler & Assembler for RV64IM
import sys
import os

class GarudaAssembler:
    def __init__(self):
        self.instructions = []
        self.labels = {}

    def parse_register(self, reg_str):
        reg_str = reg_str.strip().lower()
        if reg_str.startswith('x'):
            return int(reg_str[1:])
        # ABI names mapping
        abi = {
            'zero': 0, 'ra': 1, 'sp': 2, 'gp': 3, 'tp': 4,
            't0': 5, 't1': 6, 't2': 7, 's0': 8, 'fp': 8, 's1': 9,
            'a0': 10, 'a1': 11, 'a2': 12, 'a3': 13, 'a4': 14, 'a5': 15,
            'a6': 16, 'a7': 17, 's2': 18, 's3': 19, 's4': 20, 's5': 21,
            's6': 22, 's7': 23, 's8': 24, 's9': 25, 's10': 26, 's11': 27,
            't3': 28, 't4': 29, 't5': 30, 't6': 31
        }
        if reg_str in abi:
            return abi[reg_str]
        try:
            return int(reg_str)
        except ValueError:
            raise ValueError(f"Unknown register: {reg_str}")

    def assemble_line(self, line):
        line = line.split('#')[0].strip() # remove comments
        if not line:
            return None

        if line.endswith(':'):
            label = line[:-1].strip()
            self.labels[label] = len(self.instructions)
            return None

        parts = line.replace(',', ' ').split()
        op = parts[0].lower()

        # R-type (ADD, SUB, AND, OR, XOR, MUL, DIV)
        if op in ['add', 'sub', 'and', 'or', 'xor', 'mul', 'div']:
            rd = self.parse_register(parts[1])
            rs1 = self.parse_register(parts[2])
            rs2 = self.parse_register(parts[3])

            funct7 = 0x20 if op == 'sub' else (0x01 if op in ['mul', 'div'] else 0x00)
            funct3 = 0x0 if op in ['add', 'sub', 'mul'] else (0x4 if op == 'div' else (0x7 if op == 'and' else (0x6 if op == 'or' else 0x4)))
            opcode = 0x33 # R-type opcode

            inst = (funct7 << 25) | (rs2 << 20) | (rs1 << 15) | (funct3 << 12) | (rd << 7) | opcode
            return inst

        # I-type (ADDI, LD)
        elif op in ['addi', 'ld']:
            rd = self.parse_register(parts[1])
            # format: ld rd, offset(rs1) or addi rd, rs1, imm
            if '(' in parts[2]:
                offset_str, rs1_str = parts[2].split('(')
                imm = int(offset_str)
                rs1 = self.parse_register(rs1_str.replace(')', ''))
            else:
                rs1 = self.parse_register(parts[2])
                imm = int(parts[3])

            funct3 = 0x0 if op == 'addi' else 0x3 # LD funct3 = 03h
            opcode = 0x13 if op == 'addi' else 0x03 # I-type

            imm_12 = imm & 0xFFF
            inst = (imm_12 << 20) | (rs1 << 15) | (funct3 << 12) | (rd << 7) | opcode
            return inst

        # S-type (SD)
        elif op == 'sd':
            rs2 = self.parse_register(parts[1])
            offset_str, rs1_str = parts[2].split('(')
            imm = int(offset_str)
            rs1 = self.parse_register(rs1_str.replace(')', ''))

            funct3 = 0x3 # SD funct3
            opcode = 0x23 # S-type

            imm_11_5 = (imm >> 5) & 0x7F
            imm_4_0 = imm & 0x1F
            inst = (imm_11_5 << 25) | (rs2 << 20) | (rs1 << 15) | (funct3 << 12) | (imm_4_0 << 7) | opcode
            return inst

        # EBREAK / NOP
        elif op == 'ebreak':
            return 0x00100073
        elif op == 'nop':
            return 0x00000013 # addi x0, x0, 0

        else:
            raise ValueError(f"Unsupported assembler instruction: {op}")

    def assemble_file(self, asm_path, hex_path):
        with open(asm_path, 'r') as f:
            lines = f.readlines()

        machine_code = []
        for line in lines:
            inst = self.assemble_line(line)
            if inst is not None:
                machine_code.append(inst)

        with open(hex_path, 'w') as f:
            for inst in machine_code:
                f.write(f"{inst:08x}\n")

        print(f"Successfully compiled {len(machine_code)} instructions from {asm_path} to {hex_path}", flush=True)

if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Usage: python garuda_compiler.py <input.asm> <output.hex>")
        sys.exit(1)

    assembler = GarudaAssembler()
    assembler.assemble_file(sys.argv[1], sys.argv[2])
