#ifndef GARUDA_RUNTIME_H
#define GARUDA_RUNTIME_H

#include <stdint.h>
#include <stdbool.h>

// GARUDA SEMESTA — Sovereign Enterprise Driver & Runtime API (C/C++ Header)

#define GARUDA_BASE_MMIO      0x80000000ULL
#define GARUDA_GPU_MMIO       0x80001000ULL
#define GARUDA_TENSOR_MMIO    0x80002000ULL
#define GARUDA_DMA_MMIO       0x80003000ULL

typedef struct {
    uint64_t tensor_a_addr;
    uint64_t tensor_b_addr;
    uint64_t tensor_c_addr;
    uint32_t matrix_dim;
    bool     use_fp16;
} garuda_tensor_task_t;

// Runtime Function Declarations
int garuda_init_driver(void);
int garuda_malloc_device(uint64_t size, uint64_t* dev_ptr);
int garuda_memcpy_host_to_device(uint64_t dev_ptr, const void* host_ptr, uint64_t size);
int garuda_launch_tensor_mma(const garuda_tensor_task_t* task);
int garuda_synchronize_device(void);

#endif // GARUDA_RUNTIME_H
