# HW 2 — OFDM Timing Offset, Cyclic Prefix and ISI

> **System view.** A receiver never hits the exact symbol start, and the channel always smears each symbol into the next. The CP is the insurance against both.
> This homework measures how much insurance the CP buys and what is still needed (phase compensation, channel equalization).

The course-provided scripts are not used or published. The same experiments (N = 128, CP = 32, QPSK, 6-tap channel) are re-implemented in `ofdm_offset_lab.m`.

![](../HW2_OFDMTimingISI/fig_P1_1_block_diagram.png)

## Problem 1 — Ideal channel

| # | Setting | Observation | Explanation |
|---|---|---|---|
| (2) | No CP, τ ≠ 0 | Constellation becomes a cloud. Larger \|τ\| gives a larger cloud. The sign of τ only changes which neighbour leaks in. | The window holds N − \|τ\| samples of the wanted block and \|τ\| samples of the previous (τ < 0) or next (τ > 0) block. The subcarriers lose orthogonality: SIR = a²/(1 − a²), a = (N − \|τ\|)/N. |
| (3) | CP, −32 ≤ τ ≤ 0 | Points stay on the unit circle (\|Y\| − 1 = 7e-16) but rotate. τ = −1 gives a ring. τ = −32 rotates by multiples of 90°, so points land on *other* QPSK points: still wrong symbols. | Inside the CP the window is a cyclic shift, i.e. a phase ramp 2πkτ/N (phase error 1e-14). No energy is lost and there is no ICI. |
| (3) | CP, τ > 0 or τ < −32 | Cloud as without CP | The window reaches the next block (never protected) or past the CP |
| (4) | With compensation e^{−j2πkτ/N} | Exact recovery for −32 ≤ τ ≤ 0. Elsewhere SIR = theory within 0.5 dB. | Compensation undoes a phase ramp, not interference |

![](../HW2_OFDMTimingISI/fig_P1_3_with_cp.png)
![](../HW2_OFDMTimingISI/fig_P1_4_compensation.png)

## Problem 2 — 6-tap multipath channel

| # | Setting | Observation | Explanation |
|---|---|---|---|
| (1) | No CP | Distorted even at τ = 0; worse as τ grows | The first L − 1 = 5 samples carry the previous block (ISI), and the convolution is linear, not circular (ICI) |
| (2) | CP 32 | Inside [−27, 0]: Y = H·X·e^{j2πkτ/N} (error 4e-14). Outside: ISI. | The channel uses up L − 1 = 5 CP samples, leaving a safe range of −(N_cp − L + 1) ≤ τ ≤ 0 |
| (3) | Compensation + ÷H_k | Exact in [−27, 0]. 57 dB at −28, 19 dB at −32 (weak taps), 13.7 dB at +1. Without CP: at best 21 dB. | A one-tap equalizer works only when the received block is a circular convolution |

![](../HW2_OFDMTimingISI/fig_P2_3_isi_compensation.png)

## Extension 1 — How much timing error can a link tolerate?
- **System question:** the synchronizer (Part 4) has an error. How large may it be for QPSK, 16-QAM and 64-QAM?
- **Method:** sweep τ continuously and compare the residual SIR with the SNR each QAM needs for SER 1e-3 (from HW 1).
- **Result:** with CP 32 the usable window is 33–43 samples. Without CP it is 12 samples for QPSK, 3 for 16-QAM, 1 for 64-QAM, and none at all in the 6-tap channel. Simulation equals a²/(1 − a²) within 0.8 dB.
- **Meaning:** the CP turns a ±1-sample accuracy requirement into a ±15-sample one. This is why practical receivers deliberately place the FFT window a few samples early.

![](../HW2_OFDMTimingISI/fig_E1_timing_tolerance.png)

## Extension 2 — Why 5G NR has several subcarrier spacings
- **System question:** NR offers 15/30/60/120 kHz (numerology μ) with the CP as a fixed fraction of the symbol. Which should a cell use?
- **Trade-off:** a larger SCS gives a shorter symbol, which means less Doppler ICI (bound 12/(2πf_d/SCS)²) but a shorter CP, which means more ISI.
- **Result:** simulated SIR with exponential delay profiles and Jakes fading:

| Scenario | Best SCS |
|---|---|
| Urban macro, 3.5 GHz, 120 km/h, 300 ns | 30 kHz (35 dB) |
| High-speed rural, 3.5 GHz, 500 km/h, 1 µs | 30 kHz (20 dB) |
| mmWave small cell, 28 GHz, 60 km/h, 50 ns | 120 kHz (36 dB) |

- **Meaning:** this reproduces the 3GPP choice: 15/30 kHz in FR1, 120 kHz in FR2.

![](../HW2_OFDMTimingISI/fig_E2_numerology_tradeoff.png)

**Run:** `HW2_OFDMTimingISI/run_hw2.m`
