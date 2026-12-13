# Part 5 — MIMO

> **System view.** Multiple antennas are used in three ways in 4G/5G:
> 1. **Beamforming / array gain:** more received power, essential at mmWave (Part 2 Step 1).
> 2. **Diversity:** fewer deep fades (Rayleigh, Part 2 Step 7).
> 3. **Spatial multiplexing:** several data streams (layers) in the same time and frequency.
>
> The base station chooses between them per user. The question behind this whole Part is **which one, and when**.

---

## Step 1 — Array gain and null steering
- **In a real system:** NR SSB beam sweeping, massive-MIMO beams, interference nulling.
- **Tool:** steering vector a(θ) = e^{j2π d n sinθ}. Coherent combining of N antennas gives gain N (10log10 N dB).
- **Check:** peak gain 0 / 3.01 / 6.02 / 9.03 dB for N = 1/2/4/8. A null toward the interferer gives −300 dB while the desired direction loses only 0.24 dB.
- **Decision:** the 18 dB mmWave penalty of Part 2 is recovered by arrays: about 8 elements at each end (9 dB + 9 dB), or about 64 at the base station alone.

![](../Part5_MIMO/Step01_ArrayGain/fig_P01_array_gain.png)

## Step 2 — Diversity needs uncorrelated antennas
- **Tool:** for two independent branches, P(sum < x) = 1 − e^{−2x}(1 + 2x), which falls with x², not x.
- **Check:** probability of a fade below −20 dB: 0.98 % with one antenna, 0.022 % with two uncorrelated antennas (theory 0.020 %), 0.19 % with two correlated antennas (ρ = 0.95).
- **Decision:** antennas must be spaced (or cross-polarized) so that they fade independently. HW 3 E2 measures the loss when they are not.

## Step 3 — Transmit diversity: selection, Alamouti, MRT
- **In a real system:** LTE transmit diversity (SFBC = Alamouti over subcarriers) vs closed-loop precoding (MRT-like, with CSI feedback).
- **Tool:** MRT gives SNR = ρ‖h‖². Alamouti gives ρ‖h‖²/2. Both have diversity 2; Alamouti needs no CSI at the transmitter.
- **Check:** mean gains: SISO 1.00, selection 1.51, Alamouti 1.00, MRT 2.01. MRT − Alamouti = 3.01 dB.
- **Decision:** knowing the channel at the Tx is worth exactly 3 dB (array gain). If the feedback is poor, Alamouti is safer (HW 3 E2).

## Step 4 — Receive diversity: MRC
- **Tool:** z = hᴴy gives SNR = ρ‖h‖² ~ ρ·Gamma(N_R). The outage probability falls as SNR^(−N_R).
- **Check:** array gain 1.00 / 2.00 / 4.00 / 8.00. Outage slopes 1 / 2 / 4 for 1×1 / 1×2 / 1×4, and 4 for 2×2 Alamouti + MRC. Simulation equals the `gammainc` theory.
- **Decision:** every UE has at least 2 receive antennas (NR phones typically have 4), because MRC is cheap and the gain is large.

![](../Part5_MIMO/Step04_RxDiversityMRC/fig_P04_rx_diversity_mrc.png)

## Step 5 — Spatial multiplexing with ZF
- **Tool:** ŝ = H⁻¹y. Stream SNR = ρ/[(HᴴH)⁻¹]_kk ~ ρ·Gamma(N_R − N_T + 1).
- **Check:** noiseless recovery to 2e-14. Mean post-ZF SNR gain 1.00 (2×2) and 3.01 (4×2) = N_R − N_T + 1.
- **Decision:** 2×2 ZF doubles the streams but each stream has only diversity 1. Multiplexing needs good SNR or extra receive antennas.

## Step 6 — Diversity vs multiplexing
- **Tool:** C = E[log2(1 + ρλ_max)] for beamforming vs Σ log2(1 + (ρ/2)/[(HᴴH)⁻¹]_kk) for 2-stream ZF.
- **Check:** for 2×2 Rayleigh, multiplexing overtakes diversity above about 14 dB. At high SNR the slope is 1 vs 2 bit/s/Hz per 3 dB (= number of streams).
- **Decision:** cell-edge users get diversity, cell-centre users get multiplexing. This is rank adaptation in LTE/NR (RI reporting), reproduced end to end in Capstone S4.

![](../Part5_MIMO/Step06_DiversityVsMultiplexing/fig_P06_diversity_vs_multiplexing.png)

**Run:** `Part5_MIMO/run_part5.m`
