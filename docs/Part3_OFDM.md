# Part 3 — OFDM

> **System view.** LTE and 5G NR both use OFDM in the downlink and uplink. The reason is the problem from Part 2: a 20 MHz single-carrier signal over a 2.5 µs channel would need an equalizer with millions of states.
> OFDM splits the band into narrow subcarriers so that each one sees a flat channel. One FFT and one complex division per subcarrier then replace the equalizer.

```
X[k] → IFFT → add CP → channel h → remove CP → FFT → Y[k] = H[k]·X[k] → ÷H[k]
```
Each step below checks one link of this chain.

---

## Step 1 — Limits of single carrier
- **Question:** why not simply transmit faster on one carrier?
- **Tool:** the Nyquist criterion and the ISI length L = τ_max·R_s. An MLSE equalizer needs M^(L−1) states.
- **Check:** VehA at 15.36 MBd gives L = 40, i.e. 10^23.5 states for QPSK. The same bandwidth with 1024 OFDM subcarriers gives L = 2 per subcarrier.
- **Decision:** dividing the band, not increasing receiver complexity, is the scalable solution.

## Step 2 — Orthogonality
- **In a real system:** subcarrier spacing Δf = 1/T_useful (15 kHz in LTE, 15·2^μ kHz in NR).
- **Tool:** ∫ e^{j2π(k−m)t/T} dt = 0 for k ≠ m. The subcarriers overlap in frequency but do not interfere.
- **Check:** with spacing 1/T, the Gram matrix equals I (error 2e-16). With spacing 0.95/T the ICI is −14.6 dB. OFDM needs 22.4/T of bandwidth vs 33.2/T for FDM with guard bands.
- **Decision:** spacing must be exact. Any CFO breaks the orthogonality, which leads to Part 4.

![](../Part3_OFDM/Step02_Orthogonality/fig_P02_orthogonality.png)

## Step 3 — IFFT/FFT transceiver
- **In a real system:** every modem implements OFDM as an FFT block (NR uses FFT sizes up to 4096).
- **Tool:** a bank of N oscillators is mathematically identical to an IFFT. The FFT costs O(N log N) instead of O(N²).
- **Check:** oscillator bank vs IFFT agree to 3e-14. At N = 1024 the FFT needs 205× fewer multiplications. OFDM BER in AWGN is within 3 % of the single-carrier theory.
- **Decision:** OFDM costs nothing in AWGN performance and is cheap to implement.

## Step 4 — What goes wrong without a CP
- **Tool:** the lecture's two-tap example predicts |Y₀| = N' = 90 and ICI of 9.84.
- **Check:** simulation reproduces |Y₀| = 90.0 and ICI 9.84 (error 1e-12). VehA without CP: SIR 20 dB. With a CP longer than the channel memory (≥ 43 samples), the interference vanishes.
- **Decision:** the CP must cover the delay spread. This sets LTE's 4.7 µs normal CP (HW 2 and its numerology extension continue from here).

![](../Part3_OFDM/Step04_ISIwithoutCP/fig_P04_isi_without_cp.png)

## Step 5 — CP and one-tap equalization
- **Tool:** with the CP, linear convolution becomes circular convolution, so Y[k] = H[k]·X[k].
- **Check:** Y = H·X to 7e-16. 16-QAM over VehA: OFDM follows the flat-Rayleigh theory (2.2e-3 at 24 dB). A single-carrier one-tap receiver stays at 0.24 BER.
- **Decision:** OFDM turns a frequency-selective channel into N flat channels. The remaining problem is fading on individual subcarriers, which coding and MIMO solve (Part 5, Capstone).

![](../Part3_OFDM/Step05_CyclicPrefixFDE/fig_P05_cyclic_prefix_fde.png)

**Run:** `Part3_OFDM/run_part3.m`
