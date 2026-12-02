# GARUDA SEMESTA — FASE 6.16 LINUX-CAPABLE MMU (SV39) & SUPERVISOR MODE SPECIFICATION

**Document Version:** 1.0.0  
**Date:** November 26, 2026  
**Repository:** `anggitPM17/garuda_semesta`  
**Branch:** `main`  
**Status:** **LINUX CAPABILITY & MMU DESIGN START**  

---

## 1. OBJECTIVE

Upgrade the **Garuda Semesta 64-Bit RISC-V Processor Core** to support **Supervisor Mode (S-Mode)** and a **Memory Management Unit (MMU implementing Sv39 virtual memory)**, enabling the processor to boot a full Linux Kernel.

---

## 2. ARCHITECTURAL REQUIREMENTS FOR LINUX BOOTING

1. **Privilege Modes**:
   - **Machine Mode (M-Mode)**: Firmware / Bootloader (OpenSBI).
   - **Supervisor Mode (S-Mode)**: Operating System Kernel (Linux).
   - **User Mode (U-Mode)**: Applications.
2. **Control and Status Registers (CSRs)**:
   - `sstatus`, `sie`, `stvec`, `sscratch`, `sepc`, `scause`, `stval`, `sip`, `satp`.
3. **Memory Management Unit (Sv39 Virtual Memory)**:
   - 39-bit virtual address space translated to 56-bit physical address space using 3-level page tables (PGD, PMD, PTE).
   - `satp` register containing physical page number (PPN) of root page table and ASID.
4. **New Instructions**:
   - `sret` (Return from Supervisor exception).
   - `sfence.vma` (Invalidate TLB entries).

---

## 3. IMPLEMENTATION PLAN

1. Create `gen2/rtl/core/rv64i_mmu.v` (Sv39 translation engine and TLB).
2. Update `gen2/rtl/core/rv64i_system_decode.v` with S-Mode CSRs and `sret`/`sfence.vma`.
3. Integrate MMU into `garuda_rv64i_core.v` between Instruction/Data fetch and Memory Interconnect.
4. Create Linux boot simulation harness.
