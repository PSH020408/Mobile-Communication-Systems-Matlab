# MATLAB for Communication Systems

**Author:** PARK, SEHO (Gachon University, Electronic Engineering)

[Notion portfolio](https://www.notion.so/43535ef6f53181ebb399c85e6cbaa3dd)

MATLAB experiments that rebuild a mobile communication link block by block, from bits and QAM to OFDM, synchronization, MIMO, and a simplified 5G NR downlink. The material follows the *Mobile Communication System* course (Fall 2026), three homework assignments with my own extensions, and a capstone link.

---

## Approach: equations are tools, the system is the subject

Textbooks lead with the equations. Here every experiment starts from a question asked about a real 4G/5G system, and an equation is only the tool that answers it.

| | Question | Example (Part 4, CFO) |
|---|---|---|
| 1 | **Where is it used?** Which block of an LTE / NR modem, and why it is needed | A phone's oscillator is off by about 1 ppm, i.e. 3.5 kHz at 3.5 GHz |
| 2 | **What does the tool predict?** The one formula that gives a number to aim for | Wanted power \|sin(πε)/(N sin(πε/N))\|², SIR vs ε |
| 3 | **How do I check it?** A simulation that measures the same number | ε = 0.2: measured 0.876 vs predicted 0.875 |
| 4 | **What does it decide?** The design choice that follows | CFO must be estimated to about 1 % of the subcarrier spacing → CP-based estimator (Step 4) |

Each folder has a short write-up in [`docs/`](docs) that follows these four questions, with figures and the measured numbers.

## How it was built: problem → idea → result → feedback

**Idea → design → build → feedback → revise.** The rows below are the points where a result did not match what I expected, and what I changed.

| Problem I saw | Idea and approach | What the result showed | What I changed next |
| --- | --- | --- | --- |
| Lecture formulas are easy to accept without knowing if I can use them | Treat each formula as a tool: predict a number first, then simulate it (four questions per step) | 33 steps reproduce the predicted numbers | Kept the same routine for the homework and the capstone |
| ZF noise check gave 0.78 where theory says 1 (Part 5) | Suspected the statistic, not the receiver: 2×2 ZF noise enhancement has a heavy tail, so a ratio of sums is unstable | Averaging the per-sample ratio gave 1.007 | Check the distribution of a quantity before choosing how to average it |
| Timing-offset SIR did not match a²/(1 − a²) and read −3 dB even for a pure rotation (HW 2) | Measure SIR after removing the best common gain, and average over 200 blocks instead of 3 | Simulation within 0.5 dB of theory | Used the same metric for the timing-tolerance extension |
| I expected the ZF precoder to be clearly worse than the ZF receiver; the BER curves met at high SNR (HW 3) | Looked at the effective SNR statistics instead of forcing the expected answer | Mean gain 0.70 vs 0.99, but the same deep-fade tail (N·λ_min ~ Exp(1)) | Corrected my explanation: worse at low SNR, same diversity |
| First end-to-end 5G NR run failed at 10 dB while the genie receiver had no errors (Capstone) | Compare realistic and genie receivers on the same channel to isolate the cause: a residual CFO rotated the channel across the slot, and one DMRS symbol could not track it | With a second DMRS and separate magnitude / phase interpolation, the loss fell to about 2 dB | Made two DMRS symbols the default and measured one vs two in S2 |
| At very low SNR the synchronizer locked outside the slot and the simulation stopped (Capstone) | Treat it as what it is in a real modem: a lost slot | Throughput curve valid down to −5 dB | Sync failures are counted in the results instead of hidden |
| Peak throughput stopped at 4.4 bit/s/Hz, far from capacity | Traced it to the single code rate, not to the receiver | 30–37 % of 2×2 capacity reached | Listed LDPC and a full MCS table as the next step |

## Where each topic sits in a 5G NR link

```
 Tx:  bits ─ coding ─ QAM ─ MIMO mapping ─ OFDM + CP ──┐
                                                        │  path loss, shadowing, multipath, Doppler
 Rx:  bits ─ decoding ─ detection ─ channel est. ─ FFT ─ sync (timing, CFO, cell ID) ─┘
```

| Block | Lecture part | Homework / extension | Capstone |
|---|---|---|---|
| Coding, QAM, detection, BER | [Part 1](docs/Part1_DigitalComm.md) | [HW 1](docs/HW1_ModulationSER.md): SER in AWGN / Rayleigh, Shannon gap, pilot quality | coding, soft demapping |
| Propagation, fading | [Part 2](docs/Part2_WirelessChannel.md) | HW 1 P3–P4 | 3GPP TDL channels |
| OFDM, CP, equalization | [Part 3](docs/Part3_OFDM.md) | [HW 2](docs/HW2_OFDMTimingISI.md): timing / ISI, NR numerology | NR numerology μ = 1 |
| Synchronization | [Part 4](docs/Part4_OFDMSync.md) | HW 2 E1: timing tolerance | PSS + CFO |
| MIMO | [Part 5](docs/Part5_MIMO.md) | [HW 3](docs/HW3_MIMOBER.md): MRC / MRT / STBC / ZF / MMSE BER | SFBC vs 2-layer SM |
| Whole link | – | – | [Capstone](docs/Capstone_NRLink.md): BLER, throughput, link adaptation |

## Selected results

| Result | Value |
|---|---|
| Every simulated curve checked against closed-form theory | QAM SER/BER, MRC/Alamouti diversity, ZF post-SNR, OFDM timing SIR, CFO ICI |
| Uncoded QAM vs Shannon at SER 1e-3 | ≈ 6 dB gap for every order, QPSK … 1024-QAM |
| Usable FFT-timing window (N = 128, QPSK…64-QAM) | 12…1 samples without CP → 43…33 samples with CP 32 |
| Best NR subcarrier spacing (simulated) | 30 kHz for urban macro / high speed, 120 kHz for 28 GHz small cell |
| ZF precoder vs ZF receiver | same diversity (N·λ_min ~ Exp(1)); precoder loses only at low SNR |
| Capstone: realistic receiver vs genie | ≈ 2 dB implementation loss at BLER 10 % |
| Capstone: rank adaptation switch point | two-layer SM chosen above 17.5 dB, peak 38 Mbit/s in 10 MHz |

<p align="center">
  <img src="Capstone_NRLink/fig_S3_bler_modes.png" width="48%">
  <img src="HW2_OFDMTimingISI/fig_E2_numerology_tradeoff.png" width="48%">
</p>

## Repository structure

```
Part1_DigitalComm/        9 steps  (Step01_Source … Step09_Performance)
Part2_WirelessChannel/    7 steps  (path loss … Rayleigh statistics)
Part3_OFDM/               5 steps  (single-carrier limits … CP and one-tap FDE)
Part4_OFDMSync/           6 steps  (timing offset … PSS sync)
Part5_MIMO/               6 steps  (array gain … diversity vs multiplexing)
HW1_ModulationSER/        problems P1–P4 + extensions E1–E2
HW2_OFDMTimingISI/        problems P1(1)–P2(3) + extensions E1–E2
HW3_MIMOBER/              problems 1(1)–2 + extensions E1–E2
Capstone_NRLink/          simplified 5G NR downlink, steps S1–S4
docs/                     write-ups (one per folder above)
LOG.md                    progress log with the measured numbers
```

Inside each step folder:
- reusable function files (e.g. `qam_mapper.m`)
- one practice script `P0X_*.m` whose header explains the objective, why it matters, and the theory
- the resulting figure `fig_*.png`

## How to run

MATLAB R2026a with the Signal Processing and Communications Toolboxes. Toolbox functions are used only for cross-checks, except `convenc` / `vitdec` in the capstone.

```matlab
cd Part3_OFDM
run_part3          % all steps of Part 3; output saved to run_part3_log.txt
run_part3(4)       % only Step 4
```

The same works for `run_part1` … `run_part5`, `run_hw1` … `run_hw3` and `run_capstone`. Every script fixes its random seed, so the numbers in `docs/` and `LOG.md` are reproducible.

## Notes

- Lecture slides and course-provided code are not included. Homework 2 is re-implemented from scratch (`HW2_OFDMTimingISI/ofdm_offset_lab.m`).
- 3GPP TDL profiles are taken from TS 38.521-4, Annex B.2.1. The NR PSS follows TS 38.211 §7.4.2.2.
