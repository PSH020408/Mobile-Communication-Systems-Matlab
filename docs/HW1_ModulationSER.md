# HW 1 — Modulation and Symbol Error Rate

> **System view.** Every NR scheduling decision picks a modulation order (QPSK … 1024-QAM) from the SNR the UE reports (CQI). To do that, the scheduler needs the curves measured here: how much SNR each order needs, and what fading and imperfect channel knowledge do to that number.

Modulation and detection use only my own functions (`qam_mapper` from Part 1 and `qam_slicer`), as the homework requires.

## The homework problems

| # | Question | What I found | Why (the tool) |
|---|---|---|---|
| P1 | SER of QPSK / 16 / 64-QAM in AWGN vs Eb/N0 | Simulation = theory (≤ 8 % deviation down to 1e-4) | P_s = 1 − (1 − p)², p = 2(1 − 1/√M)Q(√(3γ/(M−1))) |
| P2 | Same vs Es/N0. Why different, which is fair? | Each curve moves right by 10log10(k): 3.01 / 6.02 / 7.78 dB | Es = k·Eb. **Eb/N0** compares energy per information bit (power efficiency). **Es/N0** is what the receiver measures at a given power and bandwidth (link adaptation). Both are fair for their own question. |
| P3 | Rayleigh, detect directly on y | SER stuck at 0.75 / 0.90 / 0.97 for any SNR | h = \|h\|e^{jφ} rotates the constellation. Without knowing h, a QPSK decision is right only if φ falls inside ±45° → SER → 3/4. The error comes from the channel, not the noise. |
| P4 | Rayleigh with r = y/h | Follows the Rayleigh theory: 10× lower SER per 10 dB, 19–21 dB worse than AWGN at 1e-3 | Dividing by h restores the grid, but the SNR becomes γ\|h\|² with \|h\|² ~ Exp(1). Deep fades dominate → diversity order 1. |

![](../HW1_ModulationSER/fig_P2_ser_awgn_esn0.png)
![](../HW1_ModulationSER/fig_P4_ser_rayleigh_eq.png)

## Extension 1 — Power efficiency vs bandwidth efficiency
- **System question:** how far is uncoded QAM from the best possible link, and is that gap the same for every order?
- **Tool:** Shannon limit Eb/N0 ≥ (2^η − 1)/η with η = log2 M bit/s/Hz.
- **Result:** at SER 1e-3, every order from QPSK to 1024-QAM sits about 6 dB from the Shannon limit in AWGN, and much further in Rayleigh.
- **Meaning:** higher orders do not get "worse" relative to Shannon; they simply live at higher SNR. The constant 6 dB gap is the room that channel coding (LDPC in NR) is designed to close.

![](../HW1_ModulationSER/fig_E1_efficiency_plane.png)

## Extension 2 — Estimated instead of true channel
- **System question:** P4 assumed the receiver knows h exactly. What happens with pilots (DMRS)?
- **Tool:** a noisy pilot gives ĥ = h + e with e ~ CN(0, N0/N_p), costing about 10log10(1 + 1/N_p). An outdated pilot has correlation ρ = J0(2πf_d·τ).
- **Result:** one pilot costs 3.1 dB (theory 3.0), four pilots about 0.9 dB. A pilot only 0.1 ms old at 120 km/h (f_d = 389 Hz) leaves an SER floor of 2.6e-2 that no SNR can remove.
- **Meaning:** this is why NR spends resources on DMRS and adds extra DMRS symbols for fast UEs (Capstone S2).

![](../HW1_ModulationSER/fig_E2_imperfect_csi.png)

**Run:** `HW1_ModulationSER/run_hw1.m`
