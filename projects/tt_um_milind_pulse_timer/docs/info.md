---
type: design-spec
tags: [nydesign, tapeout, verilog]
updated: 2026-12-05
---

## How it works

Pulse Timer measures the period and high time of a single digital input. A two-flop synchronizer samples the input on a 10 MHz reference clock. A rising edge starts the counter. The falling edge saves the high time, and the next rising edge publishes a matched pair and begins a new measurement. The output reports the most recent complete pulse.

Both measurements are unsigned 16-bit clock counts. One count is 100 ns at 10 MHz. A count of 65,535 is valid. Longer intervals report 65,535 with the corresponding overflow bit set. Capture is quantized to the reference clock, and each input level should last at least two clock periods for reliable sampling. A stopped input leaves the previous complete measurement available.

## How to test

1. Clock the design at 10 MHz. Drive PULSE_IN low, assert the active-low reset for at least two rising clock edges, then release reset. Allow at least four clocks before starting a pulse.
2. Apply a repeating digital input with 30 clocks high and 70 clocks low. The second rising edge completes the first measurement. Allow four clocks for the result to appear.
3. Drive HOLD high and select page 4. Wait until status bit 3 is high. If bit 0 is high, read pages 0 through 3. The expected bytes are 100, 0, 30 and 0.
4. Drive HOLD low to resume publication. Measurements completed while HOLD was active are skipped. The first completion after release can update the published pair.

### Pin interface

| Pin | Function |
| --- | --- |
| CLK | 10 MHz reference clock |
| RST_N | Active-low synchronous reset |
| UI0 | Digital pulse input |
| UI1 | Hold the published measurement for a coherent multi-byte read |
| UI4:UI2 | Page address, with UI2 the least significant bit |
| UO7:UO0 | Selected data byte |
| UI7:UI5 and UIO7:UIO0 | Unused |

### Data pages

| Page | UO7:UO0 |
| --- | --- |
| 0 | Period low byte |
| 1 | Period high byte |
| 2 | High time low byte |
| 3 | High time high byte |
| 4 | Status. Bit 0 valid, bit 1 period overflow, bit 2 high-time overflow, bit 3 hold acknowledgment. Bits 7:4 read zero. |
| 5–7 | Zero |

Change the page address while HOLD is acknowledged and allow the output to settle before sampling. Both values and their flags stay stable during the acknowledged hold. Valid stays high after the first publication until reset.

## External hardware

Use a logic-level pulse source, a reference clock, and a controller or logic analyzer that can drive HOLD and the page address and read the eight data outputs. Use the carrier's I/O supply limits.
