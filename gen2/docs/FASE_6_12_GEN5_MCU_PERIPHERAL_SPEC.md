# GARUDA SEMESTA GEN5 — MCU & EMBEDDED PERIPHERAL SUBSYSTEM SPECIFICATION

**Document Version:** 1.0.0  
**Date:** November 26, 2026  
**Repository:** `anggitPM17/garuda_semesta`  
**Branch:** `main`  
**Status:** **GEN5 MCU DESIGN & SPECIFICATION START**  

---

## 1. OBJECTIVE

Specify and design **Garuda Semesta Gen5**, introducing an **Ultra-Low Power Microcontroller Unit (MCU) & Embedded Peripheral Subsystem** to enable direct hardware interaction with sensors, motors, serial displays, and robotics.

```
+-----------------------------------------------------------------------+
|                      GARUDA SEMESTA GEN5 SOC                          |
|  +-------------------+  +-------------------+  +-------------------+  |
|  | Gen2 4-Core CPU   |  | Gen3 GPU          |  | Gen4 Super-NPU    |  |
|  +---------+---------+  +---------+---------+  +---------+---------+  |
+------------|----------------------|----------------------|------------+
             | AXI4 / MMIO Bus      |                      |
             v                      v                      v
+-----------------------------------------------------------------------+
|           GEN5 MCU SUBSYSTEM & EMBEDDED PERIPHERALS (0x0000_7000)     |
|                                                                       |
|  +----------------------+  +-------------------+  +----------------+  |
|  | 32-bit GPIO          |  | UART Serial Engine|  | 6-Channel PWM  |  |
|  | (Sensors/LEDs/Relays)|  | (CLI / Telemetry) |  | (Motor Control)|  |
|  +----------------------+  +-------------------+  +----------------+  |
+-----------------------------------------------------------------------+
```

---

## 2. PERIPHERAL SPECIFICATIONS

1. **32-bit GPIO Controller (`garuda_gpio.v`)**:
   - 32 bidirectional digital I/O pins (`gpio_pins[31:0]`).
   - Configurable register maps: Direction (`DIR`), Data Output (`DATA_OUT`), Data Input (`DATA_IN`), Interrupt Mask (`IE`).
2. **UART Serial Communication Engine (`garuda_uart.v`)**:
   - Baud rate generator (115200 bps @ 50MHz).
   - 16-byte TX and RX FIFOs with interrupt-on-receive.
3. **6-Channel PWM Controller (`garuda_timer_pwm.v`)**:
   - 6 independent PWM outputs with 16-bit resolution duty cycle registers for motor and LED control.

---

## 3. MMIO ADDRESS MAP

- **GPIO Base**: `0x0000_7000`
- **UART Base**: `0x0000_7100`
- **PWM Base**:  `0x0000_7200`

---

## 4. IMPLEMENTATION & VERIFICATION PLAN

1. Create `gen2/rtl/peripherals/garuda_gpio.v`
2. Create `gen2/rtl/peripherals/garuda_uart.v`
3. Create `gen2/rtl/peripherals/garuda_timer_pwm.v`
4. Create `gen2/rtl/mcu/garuda_mcu_subsystem.v`
5. Integrate MCU Subsystem into `garuda_gen3_heterogeneous_soc.v`
6. Create `gen2/tb/garuda_mcu_tb.v` and `gen2/tests/run_mcu_tests.py`
