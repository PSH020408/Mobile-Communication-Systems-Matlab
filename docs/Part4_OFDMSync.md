# Part 4 — OFDM Synchronization

> **System view.** When a phone is switched on, it knows neither where an OFDM symbol starts (timing) nor its exact carrier frequency (CFO: oscillator error plus Doppler). It also does not know which cell it is hearing.
> Initial access in LTE and NR solves this with the PSS/SSS and the cyclic prefix. Part 4 measures what each error does and checks the estimators that remove it.

| Impairment | What it does (Step) | How it is estimated (Step) | In LTE / NR |
|---|---|---|---|
| Timing offset | 1 | 3 (CP correlation), 6 (PSS) | PSS, then DMRS/TRS tracking |
| Fractional CFO | 2 | 4 (CP phase) | CP correlation, TRS |
| Integer CFO | 2 | 5 (pilot correlation) | PSS/SSS frequency search |
| Cell identity | – | 6 (PSS cross-correlation) | N_ID^(2) from PSS, N_ID^(1) from SSS |

---

## Step 1 — Timing offset
- **Tool:** a window inside the CP is a cyclic shift, i.e. a phase ramp e^{j2πkτ/N} that a one-tap equalizer absorbs. A window outside the CP keeps only a = (N − τ)/N of the wanted signal, so SIR = a²/(1 − a²).
- **Check:** case B (8 samples early) gives SIR 296 dB, i.e. exact. Case C (6 late) gives SIR 7.0 dB vs theory 6.6 dB. For N = 1024 and offsets of −100…+30, simulation matches theory within 0.1 dB.
- **Decision:** multipath eats part of the CP. For VehA the safe range shrinks to [−29, 0], so receivers deliberately place the FFT window a few samples early.

![](../Part4_OFDMSync/Step01_TimingOffset/fig_P01_timing_offset.png)

## Step 2 — Carrier frequency offset
- **Tool:** an integer CFO shifts the subcarrier index. A fractional CFO ε attenuates the wanted signal by |sin(πε)/(N sin(πε/N))|², adds a common phase πε(N−1)/N, and leaks the rest as ICI.
- **Check:** for ε = 0.02…0.5, wanted power, CPE and SIR all match the formula (e.g. ε = 0.2: power 0.876 vs 0.875, SIR 8.5 dB both).
- **Decision:** even 2 % of the subcarrier spacing gives SIR 29 dB. CFO must be corrected to about 1 % for 64-QAM. In NR at 3.5 GHz, 1 ppm is already 3.5 kHz = 0.23 × 15 kHz.

![](../Part4_OFDMSync/Step02_CFO/fig_P02_cfo.png)

## Step 3 — Timing estimation from the CP
- **Tool:** the CP is a copy of the symbol's tail, so correlating y(n) with y(n+N) peaks at the symbol start (van de Beek ML estimator).
- **Check:** the ML estimator is exact in AWGN from 5 dB. The lecture's minimum-difference metric fails with CFO (RMS error about 240 samples) but works without CFO. In VehA the ML estimate is about 5 samples late; a back-off of 18 samples puts the window in the safe range with P ≈ 1.
- **Decision:** the estimator must be robust to the impairments that are still present (CFO), and its bias must be planned for (back-off).

## Step 4 — Fractional CFO estimation
- **Tool:** ε̂ = −∠γ/2π, using the phase of the CP correlation. Its variance is ≈ (1/g + 1/2g²)/(4π²·L·K).
- **Check:** the RMS error matches the formula for K = 1, 4, 16 symbols. 16-QAM BER with the estimated CFO equals BER with perfect CFO.
- **Decision:** averaging over more symbols buys accuracy (variance ∝ 1/K). The capstone averages over 14 symbols and 2 antennas.

## Step 5 — Integer CFO estimation
- **Tool:** correlate the received pilots with each shifted copy of the known pilots and pick the largest.
- **Check:** with N = 1024 pilots, the shift is found reliably from −17.5 dB SNR.
- **Decision:** a long known sequence gives a large processing gain, so integer CFO is solved even at very low SNR.

## Step 6 — PSS: timing and cell ID together
- **In a real system:** the LTE PSS (Zadoff-Chu, roots 25/29/34). NR uses a BPSK m-sequence (used in the Capstone).
- **Tool:** ZC sequences have constant amplitude, zero autocorrelation side lobes and cross-correlation 1/√Nzc.
- **Check:** side lobes 8e-14, cross-correlation 0.126 = 1/√63. The cell ID is found 100 % of the time and timing to about 1 sample RMS from −15 dB.
- **Decision:** one correlation gives both the slot start and part of the cell ID, at SNRs far below what data needs. This is why sync is not the bottleneck of the link (confirmed in Capstone S1).

![](../Part4_OFDMSync/Step06_PSSSync/fig_P06_pss_sync.png)

**Run:** `Part4_OFDMSync/run_part4.m`
