# Part 2 — Wireless Channel

> **System view.** Before a single bit is sent, an operator has to answer three questions. How far does a cell reach? How many cells are needed? What will the receiver have to cope with?
> Large-scale models (path loss, shadowing) answer the first two in **cell planning**. Small-scale models (multipath, Doppler, Rayleigh fading) set the requirements for the **receiver design** of Parts 3–5.

| Scale | Step | System question it answers |
|---|---|---|
| Large (km, dB average) | 1 Path loss, 2 Shadowing, 3 Link budget | Cell radius, coverage probability, site count |
| Small (µs, ms) | 4 Multipath, 5 Coherence bandwidth | Is one-tap equalization enough? How long must the CP be? |
| Small (ms) | 6 Doppler, 7 Rayleigh statistics | How often must the channel be re-estimated? How deep are the fades? |

---

## Step 1 — Path loss
- **In a real system:** coverage planning, uplink power control, and the comparison between bands such as 3.5 GHz and 28 GHz.
- **Tool:** Friis FSPL = 20log10(4πd/λ), and the log-distance model PL(d) = PL(d0) + 10n·log10(d/d0).
- **Check:** FSPL at 1 km and 2.4 GHz = 100.05 dB, the same as the engineering formula. Doubling the distance costs +6.02 dB.
- **Decision:** 28 GHz loses 18 dB against 3.5 GHz at equal antenna gain. It needs about 9 dBi at each end, which means an antenna array. This is why mmWave NR depends on beamforming (Part 5 Step 1).

![](../Part2_WirelessChannel/Step01_PathLoss/fig_P01_path_loss.png)

## Step 2 — Shadowing and model fitting
- **In a real system:** drive-test data is fitted to obtain n and σ for a city. These are the inputs of every planning tool.
- **Tool:** PL = mean + X_σ with X_σ ~ N(0, σ²) in dB. The least-squares fit of n is the MMSE estimate.
- **Check:** from 1000 synthetic measurements: n = 3.215 (true 3.2), σ = 7.91 dB (true 8).
- **Decision:** users at the same distance can differ by more than 13 dB, so the design must include a margin (Step 3).

## Step 3 — Link budget and cell radius
- **In a real system:** the first sizing exercise for a new deployment. It answers "how many sites for 90 % edge coverage?"
- **Tool:** MAPL = EIRP − sensitivity − shadow margin, with shadow margin = σ·Q⁻¹(1 − P_edge). Then invert the path-loss model to get the radius.
- **Check:** 3.5 GHz, 20 MHz, n = 3.5, σ = 8 dB, 90 % edge → margin 10.25 dB. Radius 268 / 171 / 115 m for QPSK / 16-QAM / 64-QAM.
- **Decision:** a higher QAM order gives more rate but a smaller cell. This trade-off is why NR adapts modulation per user instead of fixing it per cell (Capstone S4).

![](../Part2_WirelessChannel/Step03_LinkBudget/fig_P03_link_budget.png)

## Step 4 — Multipath (ITU PedA / VehA)
- **In a real system:** reflections arrive with delays of up to several µs. 3GPP test channels (EPA/EVA, TDL-A/B/C) model exactly this.
- **Tool:** h(t) = Σ aᵢ δ(t − τᵢ) and H(f) = Σ aᵢ e^{−j2πfτᵢ}, a frequency-selective response.
- **Check:** a pure delay costs nothing once timing is synchronized (EVM 1.05 %). A single-carrier one-tap receiver over VehA reaches 40 % EVM at 1 MBd and 56 % at 5 MBd.
- **Decision:** a wideband single-carrier receiver over VehA needs a complex equalizer. This motivates OFDM (Part 3).

## Step 5 — Delay spread and coherence bandwidth
- **In a real system:** decides the CP length and the pilot spacing in frequency (DMRS density).
- **Tool:** τ_rms from the power delay profile. B_c ≈ 1/(5τ_rms) at correlation 0.5.
- **Check:** VehA τ_rms = 370 ns, B_c(0.5) = 948 kHz (exact) vs 540 kHz (rule of thumb). The Monte Carlo correlation matches theory to 0.01. The one-tap receiver fails once the signal bandwidth exceeds about 0.6·B_c.
- **Decision:** keep each subcarrier narrower than B_c. With 15 kHz OFDM subcarriers every subcarrier sees a flat channel.

![](../Part2_WirelessChannel/Step05_CoherenceBandwidth/fig_P05_coherence_bandwidth.png)

## Step 6 — Doppler and coherence time
- **In a real system:** decides how often pilots are repeated in time (additional DMRS for high speed) and how fast CSI feedback ages.
- **Tool:** f_d = v·f_c/c, Jakes autocorrelation R(τ) = J0(2πf_d τ), coherence time T_c ≈ 0.423/f_d.
- **Check:** at 300 km/h, 3.5 GHz the FFT peak is at 972 Hz (theory 972.9). The Jakes model matches J0 to 0.01.
- **Decision:** at 300 km/h, T_c = 0.43 ms, shorter than one LTE slot (0.5 ms). The channel changes inside a slot, so a single pilot symbol is not enough (Capstone S2 shows this).

![](../Part2_WirelessChannel/Step06_Doppler/fig_P06_doppler.png)

## Step 7 — Rayleigh statistics
- **In a real system:** the reason for diversity. Fades 20–30 dB deep happen regularly, not rarely.
- **Tool:** the sum of many random paths is complex Gaussian (central limit theorem), so |h|² ~ Exp(1) and P(|h|² < x) = 1 − e^{−x}.
- **Check:** with 50 random paths, P(fade < −10/−20/−30 dB) = 0.0954 / 0.0097 / 0.0009 vs theory 0.0952 / 0.0100 / 0.0010.
- **Decision:** the fade probability drops only 10× per 10 dB. Brute-force power cannot fix fading; diversity can (HW 1 P4, Part 5).

![](../Part2_WirelessChannel/Step07_StatisticalModel/fig_P07_statistical_model.png)

**Run:** `Part2_WirelessChannel/run_part2.m`
