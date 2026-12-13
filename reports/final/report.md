# ECE 260A Lab 3: 4-Tap 16-bit Unsigned Averaging FIR Filter

Thomas Prince Perikalakattu\
200479047\
12/12/2026

## 1. Introduction

The filter adds the four most recent 16-bit unsigned input samples (`s = ar + br + cr + dr`, 18-bit output) using registered inputs and a registered output. The 4-operand adder between those registers sets the critical path. The target is a 0.5 ns clock in TSMC 65 nm, synthesized with Design Compiler (`compile_ultra`, worst-case corner). The provided reference (`fir4rca_u`) uses two 16-bit ripple-carry adders followed by a final behavioral `+`, and misses timing by 180 ps.

## 2. Architecture

I synthesized four alternatives with the same script and constraints:

- **Carry-save adder (CSA):** two rows of full adders reduce four operands to two, followed by one 18-bit adder.
- **Dadda tree:** reduces column height from 4 to 3 to 2 with the fewest adders, followed by one 18-bit adder.
- **Behavioral sum (DC `+`):** a single `ar + br + cr + dr`, with Design Compiler choosing the implementation.
- **Two-stage pipeline (proposed):** the reference adder with a register between its two adder levels.

None of the single-cycle designs met timing; they missed by 170–230 ps. The flip-flops use 0.15 ns of each cycle (0.12 ns clock-to-Q plus 0.03 ns setup), leaving about 0.35 ns for logic. In the CSA, the two carry-save levels alone take about 0.19 ns, which leaves too little time for the 18-bit final adder. Reducing four operands to two shortened the logic depth from 21 levels to 9–12, but the XOR gates in those levels are slow, so the critical path stayed at about 0.65 ns.

**Proposed: two-stage pipelined adder** (`rtl/fir4_pipe2.sv`). In the first cycle, the reference's two ripple-carry adders compute `ar + br` and `cr + dr`, and the 17-bit results are stored in `ab_r` and `cd_r`. In the second cycle, `ab_r + cd_r` is computed and stored in `s`. Each cycle now contains only one adder, so the design meets 0.5 ns. Because the first stage keeps the reference's ripple-carry code, the improvement comes from the pipeline register alone. Throughput is unchanged at one sum per clock, and the ports, input delay line and output register are the same as the reference's. The only cost in behavior is one extra cycle of latency, which is generally acceptable for a streaming filter.

![Proposed two-stage pipelined adder](figures/pipe2.svg)

## 3. Results

All five designs pass the testbench (`tb/project_tb2_u.sv`) in Icarus Verilog, with zero difference on all 25 vectors. Because the pipelined design produces each sum one cycle later, I added a parameter (`EXTRA_LAT = 1`) that compares its output against the expected value delayed by one cycle.

| Metric | Reference | CSA | Dadda | DC `+` | **Pipelined** |
|---|---|---|---|---|---|
| Worst negative slack (ps) | −180 | −190 | −170 | −230 | **0 (met)** |
| Total power (mW) | 1.915 | 1.751 | 1.816 | 1.666 | **2.114 (+10%)** |
| Leakage power (µW) | 28.89 | 19.99 | 22.41 | 17.56 | **17.47 (−40%)** |
| Combinational area (µm²) | 2103.8 | 1289.2 | 1461.2 | 1087.9 | **1231.2 (−41%)** |
| # Combinational cells | 907 | 613 | 649 | 418 | **650** |
| # Sequential cells | 82 | 82 | 82 | 82 | **116** |
| Total area (µm²) | 2745.0 | 1932.5 | 2102.8 | 1690.2 | **2090.9 (−24%)** |

The pipelined design meets 0.5 ns with 24% less area than the reference. With timing met, DC no longer needs to upsize cells: the critical path uses small D0–D1 cells, compared with D2–D8 in the reference. Its 34 extra flip-flops raise register power from 1.43 to 1.87 mW, which outweighs halving combinational power (0.48 to 0.24 mW). As a result, total power is 10% higher than the reference's. Power figures use DC's default switching activity.

## 4. Conclusions and Future Work

At 0.5 ns in this library, no single-cycle 4-operand adder I tried met timing. They cut area by 23–38%, but their slack stayed within 50 ps of the reference's. Pipelining was the only change that closed timing. It trades 10% more power and one cycle of latency for meeting timing with 24% less area. Flip-flops account for 75–89% of power in every design, so the choice of adder has limited influence on power. Although the CSA and Dadda designs describe nearly the same logic, they synthesized 20 ps and 9% of area apart, which shows that RTL structure influences DC's results.

Future work: place the pipeline register after a carry-save stage, or use DC retiming (`compile_ultra -retime`), to gain slack and allow smaller cells; try a parallel-prefix final adder (for example, Kogge-Stone) for a single-cycle version; and annotate switching activity from simulation (SAIF) for more accurate power.

## File Locations on Server

- GitHub repository (RTL, testbenches, reports): <https://github.com/thomasprince45511/ece260a>

- Synthesis reports: `/home/linux/ieng6/ECE260A_FA26_001/tperikalakattu/Lab3/ece260a/reports/synthesis`
- RTL: `/home/linux/ieng6/ECE260A_FA26_001/tperikalakattu/Lab3/ece260a/rtl`

