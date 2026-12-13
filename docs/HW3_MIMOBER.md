# HW 3 — MIMO Bit Error Rate

> **System view.** Part 5 showed *why* multiple antennas help. This homework measures *how much*, in the unit a modem designer uses: BER vs SNR for QPSK over Rayleigh fading, for receive diversity, transmit diversity and spatial multiplexing.

## The homework problems

| # | Question | Result | Why |
|---|---|---|---|
| 1(1) | 1×1, 1×2, 1×4 MRC | Slopes 1 / 2 / 4. SNR at BER 1e-3: 27.0 / 14.1 / 7.0 dB. Simulation = exact theory. | SNR = ρ‖h‖² with ‖h‖² ~ Gamma(N_R): array gain (shift) plus diversity gain (slope) |
| 1(2) | MRT vs MRC, same antenna count | Identical curves (mean difference 0.04 decades) | Both give SNR = ρ‖h‖². MRT needs the channel at the **transmitter** (feedback), MRC only at the receiver. |
| 1(3) | Alamouti vs MRT / MRC | Same slope, 2.9 dB to the right (theory 3.01). 2×2 Alamouti: slope 4. | Without CSI at the Tx each antenna sends half power and the signals do not add coherently: diversity yes, array gain no |
| 2 | ZF precoder vs ZF receiver, 4×4 and 8×8 | Both behave like SISO Rayleigh (diversity 1) for any N. The precoder is slightly worse at low SNR; the curves meet at high SNR. | Receiver: stream SNR = ρ/[(HᴴH)⁻¹]_kk ~ ρ·Exp(1). Precoder: the power normalization β² = N/tr((HᴴH)⁻¹) makes every stream pay for the weakest one (mean gain 0.70 vs 0.99). In deep fades both are limited by λ_min, and N·λ_min ~ Exp(1), so the tails are the same (measured P(gain < 0.01) = 0.0113 for both). |

![](../HW3_MIMOBER/fig_P1_3_stbc.png)
![](../HW3_MIMOBER/fig_P2_zf_precoder_vs_receiver.png)

## Extension 1 — Better receivers and more antennas
- **System question:** square ZF has no diversity. How do real base stations get it back?
- **Result:**
  - The MMSE receiver is 4.5 dB better than ZF at BER 1e-2 (4×4): it does not fully invert weak eigenvalues.
  - Keeping 4 streams but adding receive antennas gives ZF diversity N_R − N_T + 1 = 3 (4×6) and 5 (4×8). Simulation matches theory within 0.2 dB.
- **Meaning:** this is the logic of massive MIMO. Many more antennas than streams make even simple linear receivers excellent.

![](../HW3_MIMOBER/fig_E1_linear_receivers.png)

## Extension 2 — Diversity under realistic conditions
- **System question:** the homework assumed independent antennas and perfect feedback. What happens without them?
- **Result:**
  - Receive correlation 0.7 / 0.95 costs 2.0 / 6.6 dB at BER 1e-4 (1×4 MRC).
  - MRT with a 2-bit co-phasing codebook (LTE/NR Type-I style) loses only 0.6 dB, 1 bit loses 1.3 dB.
  - Outdated CSI (ρ = 0.9) destroys the diversity, and MRT falls *behind* Alamouti above about 12 dB.
- **Meaning:** this is the practical reason LTE/NR keep both closed-loop precoding (good, fresh feedback) and open-loop transmit diversity (fast UEs, stale feedback).

![](../HW3_MIMOBER/fig_E2_realistic_csi.png)

**Run:** `HW3_MIMOBER/run_hw3.m`
