# Capstone — A Simplified 5G NR Downlink, End to End

> **Goal.** Connect every block of Parts 1–5 and the homework into one link that behaves like a (simplified) 5G NR downlink. Then ask the questions an engineer asks about a real modem:
> Does it synchronize? How good is the channel estimate? What BLER and throughput does it reach? Which transmission mode should be used at which SNR?

## The link

```
TB bits → conv. code (R=1/2) → interleaver → QAM → layer mapping / SFBC → resource grid (PSS + DMRS + data)
        → OFDM (N=512, CP=36) → 2×2 TDL channel + Doppler + CFO + noise
        → PSS timing & cell ID → CP-based CFO → FFT → DMRS LS estimation → MRC / SFBC / MMSE
        → max-log LLR → de-interleaver → soft Viterbi → TB check
```

| Item | Value | Where it comes from |
|---|---|---|
| Numerology | μ = 1, SCS 30 kHz, 24 PRB = 288 subcarriers (10 MHz), slot = 14 symbols = 0.5 ms | TS 38.211, HW 2 E2 |
| Sync | NR PSS (m-sequence, 127 subcarriers), van de Beek CFO | Part 4 |
| Reference signals | DMRS in symbols 2 and 11 (0-based), comb per port | NR DMRS type 1 + additional position |
| Channel | 3GPP TDL-A30 / B100 / C300 (TS 38.521-4) with Jakes Doppler per tap | Part 2 |
| MIMO modes | 1×2 MRC, 2×2 SFBC (Alamouti), 2×2 two-layer SM with MMSE | Part 5, HW 3 |
| Coding | rate-1/2 convolutional code (K = 7), soft Viterbi, a stand-in for NR LDPC | Part 1 |

Simplifications: one sync symbol inside the slot, sample-spaced TDL taps, channel constant within one OFDM symbol, known noise variance, a single code rate.

## S1 — Slot structure and synchronization
- **Question:** will the UE find the slot, the cell (N_ID^(2)) and the CFO?
- **Result** (TDL-C 300, 30 km/h, CFO up to ±2 kHz): success ≥ 99.5 % from −3 dB, 100 % from 0 dB. Mean timing error about 2 samples (well inside the 36-sample CP). CFO RMS error 84 Hz at 12 dB (0.3 % of SCS).
- **Meaning:** sync works far below the SNR that data needs (≈ 10 dB), as predicted in Part 4.

![](../Capstone_NRLink/fig_S1_grid_and_sync.png)

## S2 — DMRS channel estimation
- **Question:** how accurate is the channel the detector uses, and when is a second DMRS symbol needed?
- **Result:**
  - Slow UE (TDL-A, 3 km/h): NMSE follows 1/SNR, the expected LS noise limit.
  - 120 km/h with one DMRS: the error stops improving at −8 dB because the channel changes during the slot. Two DMRS with time interpolation: −21 dB.
  - 500 km/h: even two DMRS reach only −4 dB.
- **Meaning:** this is exactly why NR configures additional DMRS positions for high-speed users (and why HW 1 E2 found an error floor with outdated pilots).

![](../Capstone_NRLink/fig_S2_channel_estimation.png)

## S3 — End-to-end BLER: diversity vs multiplexing at equal rate
All three carry 2 information bits per resource element.

| Mode | SNR at BLER 10 % (realistic Rx) | Genie Rx (perfect sync + CSI) |
|---|---|---|
| 1×2 MRC, 16-QAM | 11.8 dB | – |
| 2×2 SFBC, 16-QAM | **10.0 dB** | 8.2 dB |
| 2×2 SM (2 layers), QPSK | 11.7 dB | 9.5 dB |

- **Meaning:**
  - At this rate, adding transmit diversity (SFBC) beats splitting the data into two layers. This matches Part 5 Step 6: around 10 dB, diversity still wins.
  - The realistic receiver loses about 2 dB to the genie, coming from LS estimation noise, residual CFO and TDL-C taps beyond the CP.
  - Sync never failed at these SNRs.

![](../Capstone_NRLink/fig_S3_bler_modes.png)

## S4 — Throughput and link adaptation
- **Question:** if the base station picks the best of six settings (SFBC or SM × QPSK/16/64-QAM) for each SNR, what throughput does the UE get?
- **Result:** SFBC is chosen below 17.5 dB; two-layer SM 16/64-QAM is chosen above it. Peak throughput is 4.4 bit/s/Hz = 38 Mbit/s in 10 MHz, about 30–37 % of the 2×2 Shannon capacity (after pilot/CP overhead).
- **Meaning:** this is rank and MCS adaptation (RI/CQI in NR), reproduced from first principles. The gap to capacity is what NR closes with about 28 MCS levels, LDPC codes up to rate 0.93, and more layers.

![](../Capstone_NRLink/fig_S4_link_adaptation.png)

## What this capstone shows
1. Every number above was checked first in isolation, in the Part or homework where its block was built.
2. Connecting the blocks reveals effects that no single block shows: implementation loss, the need for extra DMRS, the SNR at which rank adaptation should switch.
3. The design choices of 5G NR (numerology, DMRS configuration, transmission modes) follow from measurable trade-offs. They are not arbitrary.

**Run:** `Capstone_NRLink/run_capstone.m` (about 2 minutes)
