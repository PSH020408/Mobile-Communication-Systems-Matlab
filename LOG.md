# Practice Log

Author: PARK, SEHO

Status: ✅ Done · 🔄 In progress · ⬜ Not started

Write-ups for every part, homework and the capstone are in [`docs/`](docs).

## Part 1. Digital Communication System

| Step | Folder | Block | Content | Status | Date |
|---|---|---|---|---|---|
| 1 | `Step01_Source` | Information source | Random bit generation | ✅ | 2026-10-04 |
| 2 | `Step02_ChannelEncoder` | Channel encoder | (6,3) linear block code, G·Hᵀ = 0, code rate | ✅ | 2026-10-04 |
| 3 | `Step03_Modulation` | Modulation | 4/16/64-QAM Gray mapping, power normalization | ✅ | 2026-10-04 |
| 4 | `Step04_PulseShaping` | Pulse shaping | Rectangular vs RRC, roll-off factor | ✅ | 2026-10-04 |
| 5 | `Step05_AWGNChannel` | Channel | AWGN, Eb/N0 ↔ SNR | ✅ | 2026-10-04 |
| 6 | `Step06_MatchedFilter` | Matched filter | Rx RRC, downsampling, eye diagram | ✅ | 2026-10-04 |
| 7 | `Step07_MLDetection` | Demodulation | ML detection, decision regions | ✅ | 2026-10-04 |
| 8 | `Step08_ChannelDecoder` | Channel decoder | Syndrome decoding | ✅ | 2026-10-04 |
| 9 | `Step09_Performance` | Performance | SER/BER simulation vs theory | ✅ | 2026-10-04 |

Run all steps: `run_part1` (log in `run_part1_log.txt`).

## Part 2. Wireless Channel

| Step | Folder | Topic | Content | Status | Date |
|---|---|---|---|---|---|
| 1 | `Step01_PathLoss` | Path loss | Friis, log-distance, f_c and antenna gain | ✅ | 2026-12-13 |
| 2 | `Step02_Shadowing` | Shadowing | Log-normal shadowing, fitting n and σ from measurements | ✅ | 2026-12-13 |
| 3 | `Step03_LinkBudget` | Link budget | MAPL, shadowing margin, cell radius per modulation | ✅ | 2026-12-13 |
| 4 | `Step04_Multipath` | Multipath | PedA / VehA, H(f), flat vs selective through the Part 1 link | ✅ | 2026-12-13 |
| 5 | `Step05_CoherenceBandwidth` | Coherence bandwidth | Delay spread, Bc, signal-to-ISI vs Bs/Bc | ✅ | 2026-12-13 |
| 6 | `Step06_Doppler` | Doppler | Doppler shift, Doppler spectrum, J0 autocorrelation, coherence time | ✅ | 2026-12-13 |
| 7 | `Step07_StatisticalModel` | Statistical model | Rayleigh envelope, uniform phase, deep-fade probability | ✅ | 2026-12-13 |

Run all steps: `run_part2` (log in `run_part2_log.txt`).

## Part 3. OFDM

| Step | Folder | Topic | Content | Status | Date |
|---|---|---|---|---|---|
| 1 | `Step01_SingleCarrierLimits` | Single-carrier limits | Nyquist ISI when signaling faster, multipath ISI length | ✅ | 2026-12-13 |
| 2 | `Step02_Orthogonality` | Orthogonality | Continuous / discrete orthogonality, spacing error, FDM vs OFDM bandwidth | ✅ | 2026-12-13 |
| 3 | `Step03_OFDMTransceiver` | IFFT / FFT transceiver | Oscillator bank = IFFT, DFT vs FFT cost, AWGN BER | ✅ | 2026-12-13 |
| 4 | `Step04_ISIwithoutCP` | ISI without CP | Lecture two-tap example, ISI + ICI, SIR vs CP length | ✅ | 2026-12-13 |
| 5 | `Step05_CyclicPrefixFDE` | CP and one-tap FDE | Circular convolution, Y = HX, OFDM vs single carrier over VehA | ✅ | 2026-12-13 |

Run all steps: `run_part3` (log in `run_part3_log.txt`).

## Part 4. OFDM Synchronization

| Step | Folder | Topic | Content | Status | Date |
|---|---|---|---|---|---|
| 1 | `Step01_TimingOffset` | Timing offset | Cases A/B/C, (N-τ)/N attenuation + ICI/ISI, safe range in multipath | ✅ | 2026-12-13 |
| 2 | `Step02_CFO` | CFO | Integer shift, fractional attenuation / CPE / ICI vs lecture formula | ✅ | 2026-12-13 |
| 3 | `Step03_TimingEstimation` | Timing estimation | Lecture min-difference vs van de Beek ML, timing design for multipath | ✅ | 2026-12-13 |
| 4 | `Step04_FractionalCFO` | Fractional CFO estimation | van de Beek CP-phase estimator, compensation | ✅ | 2026-12-13 |
| 5 | `Step05_IntegerCFO` | Integer CFO estimation | Pilot correlation over candidate shifts (lecture p.27) | ✅ | 2026-12-13 |
| 6 | `Step06_PSSSync` | PSS synchronization | Zadoff-Chu PSS cross-correlation: timing + cell ID | ✅ | 2026-12-13 |

Run all steps: `run_part4` (log in `run_part4_log.txt`).

## Part 5. MIMO

| Step | Folder | Topic | Content | Status | Date |
|---|---|---|---|---|---|
| 1 | `Step01_ArrayGain` | Array gain | ULA beam patterns, null steering, coherent combining gain 10 log10 N | ✅ | 2026-12-13 |
| 2 | `Step02_DiversityConcept` | Diversity concept | Two fading branches: uncorrelated vs correlated, deep-fade probability | ✅ | 2026-12-13 |
| 3 | `Step03_TxDiversity` | Transmit diversity | Antenna selection, Alamouti STBC, MRT (MRT = STBC + 3 dB) | ✅ | 2026-12-13 |
| 4 | `Step04_RxDiversityMRC` | Receive diversity | MRC equation, array gain N_R, outage slope = diversity order | ✅ | 2026-12-13 |
| 5 | `Step05_ZFReceiver` | Spatial multiplexing | 2x2 ZF stream separation, noise enhancement (post-ZF SNR) | ✅ | 2026-12-13 |
| 6 | `Step06_DiversityVsMultiplexing` | Diversity vs multiplexing | Shannon capacity, 1 stream vs 2 streams, switch SNR | ✅ | 2026-12-13 |

Run all steps: `run_part5` (log in `run_part5_log.txt`).

## HW1. Modulation and SER (`HW1_ModulationSER`)

Homework 1 problems solved with my own modulator / detector (no toolbox modulation functions), then extended.

| Item | Script | Content | Status | Date |
|---|---|---|---|---|
| P1 | `P1_ser_awgn_ebn0` | SER of QPSK / 16-QAM / 64-QAM in AWGN vs Eb/N0 | ✅ | 2026-12-13 |
| P2 | `P2_ser_awgn_esn0` | Same vs Es/N0, which axis is fair | ✅ | 2026-12-13 |
| P3 | `P3_ser_rayleigh_raw` | Rayleigh, detection directly on y | ✅ | 2026-12-13 |
| P4 | `P4_ser_rayleigh_eq` | Rayleigh, r = y / h | ✅ | 2026-12-13 |
| E1 | `E1_efficiency_plane` | Spectral vs power efficiency, QPSK…1024-QAM vs Shannon | ✅ | 2026-12-13 |
| E2 | `E2_imperfect_csi` | Noisy pilot and outdated pilot (Doppler) instead of true h | ✅ | 2026-12-13 |

Run all: `run_hw1`.

## HW2. OFDM timing offset and ISI (`HW2_OFDMTimingISI`)

The course-provided code is not used or uploaded; the same experiments are re-implemented in `ofdm_offset_lab.m`.

| Item | Script | Content | Status | Date |
|---|---|---|---|---|
| P1 (1) | `P1_1_block_diagram` | Transceiver block diagram, FFT window positions | ✅ | 2026-12-13 |
| P1 (2) | `P1_2_no_cp` | No CP: constellation vs timing offset | ✅ | 2026-12-13 |
| P1 (3) | `P1_3_with_cp` | CP 32: cyclic shift = phase ramp inside [-Ncp, 0] | ✅ | 2026-12-13 |
| P1 (4) | `P1_4_compensation` | Phase compensation, SIR vs theory | ✅ | 2026-12-13 |
| P2 (1) | `P2_1_isi_no_cp` | 6-tap channel, no CP | ✅ | 2026-12-13 |
| P2 (2) | `P2_2_isi_with_cp` | 6-tap channel, CP: Y = H X e^{j2πkτ/N} in [-27, 0] | ✅ | 2026-12-13 |
| P2 (3) | `P2_3_isi_compensation` | Phase compensation + one-tap equalizer | ✅ | 2026-12-13 |
| E1 | `E1_timing_tolerance` | Offset sweep, usable timing window per modulation | ✅ | 2026-12-13 |
| E2 | `E2_numerology_tradeoff` | 5G NR numerology: delay spread (ISI) vs Doppler (ICI) | ✅ | 2026-12-13 |

Run all: `run_hw2`.

## HW3. MIMO BER (`HW3_MIMOBER`)

| Item | Script | Content | Status | Date |
|---|---|---|---|---|
| 1 (1) | `P1_1_mrc` | QPSK BER, 1×1 / 1×2 / 1×4 MRC + exact theory | ✅ | 2026-12-13 |
| 1 (2) | `P1_2_mrt_vs_mrc` | MRT vs MRC with equal antenna numbers | ✅ | 2026-12-13 |
| 1 (3) | `P1_3_stbc` | Alamouti vs MRT / MRC (+ 2×2 Alamouti) | ✅ | 2026-12-13 |
| 2 | `P2_zf_precoder_vs_receiver` | ZF precoder vs ZF receiver, 4×4 and 8×8 | ✅ | 2026-12-13 |
| E1 | `E1_linear_receivers` | ZF vs MMSE, extra Rx antennas (4×4 / 4×6 / 4×8) | ✅ | 2026-12-13 |
| E2 | `E2_realistic_csi` | Antenna correlation; MRT with codebook / outdated feedback vs Alamouti | ✅ | 2026-12-13 |

Run all: `run_hw3`.

## Capstone. Simplified 5G NR downlink link (`Capstone_NRLink`)

μ = 1 (30 kHz), 24 PRB (10 MHz), N = 512, 14-symbol slot with PSS, 2 DMRS symbols and data; rate-1/2 convolutional code; SISO / 2×2 SFBC / 2×2 spatial multiplexing (MMSE); 3GPP TDL channels (TS 38.521-4) with Jakes Doppler; PSS timing + cell ID, CP-based CFO, DMRS LS estimation, soft Viterbi decoding.

| Step | Script | Content | Status | Date |
|---|---|---|---|---|
| S1 | `S1_grid_and_sync` | Slot grid, PSS correlation, sync performance vs SNR | ✅ | 2026-12-13 |
| S2 | `S2_channel_estimation` | DMRS LS estimation NMSE: speed, 1 vs 2 DMRS symbols | ✅ | 2026-12-13 |
| S3 | `S3_bler_modes` | End-to-end BLER at equal rate: 1×2 vs SFBC vs SM, real vs genie receiver | ✅ | 2026-12-13 |
| S4 | `S4_link_adaptation` | Throughput of 6 settings, adaptive envelope vs 2×2 capacity | ✅ | 2026-12-13 |

Run all: `run_capstone`.

## History

| Date | Part | Note |
|---|---|---|
| 2026-10-04 | - | Repository structure created |
| 2026-10-04 | Part 1 | Step 1 done: `info_source.m`, `P01_source.m` (N = 1e5, P(b=1) = 0.5009) |
| 2026-10-04 | Part 1 | Step 2 done: `lbc_matrices.m`, `channel_encoder.m`, `P02_channel_encoder.m` (codebook matches lecture p.17, d_min = 3, R = 1/2, matches toolbox `encode`) |
| 2026-10-04 | Part 1 | Reorganized into per-step folders (`StepXX_*`); scripts add Part 1 folders to the path |
| 2026-10-04 | Part 1 | Step 3 done: `qam_mapper.m`, `P03_modulation.m` (avg power = 1, Gray verified, 16QAM matches 3GPP formula, same point set as toolbox `qammod`) |
| 2026-10-04 | Part 1 | Step 4 done: `rrc_pulse.m`, `pulse_shaper.m`, `P04_pulse_shaping.m` (RRC matches `rcosdesign` to 1e-16, 99% BW: rect 6.88/T vs RRC(0.25) 1.10/T, RC residual ISI 0.0067 from truncation) |
| 2026-10-04 | Part 1 | Step 5 done: `ebn0_to_esn0.m`, `awgn_channel.m`, `P05_awgn_channel.m` (Eb/N0 10 dB → Es/N0 13.01 dB, N0 target 0.0500 / measured 0.0503, Re/Im var 0.0251 each, per-sample SNR 3.95 vs 3.98 dB) |
| 2026-10-04 | Part 1 | Step 6 done: `rx_matched_filter.m`, `P06_matched_filter.m` (noiseless EVM: RRC only 12.52% vs MF 1.07%; at Eb/N0 10 dB, SNR after MF 13.03 dB = Es/N0 13.01 dB, MF gain 8.69 dB; matches `upfirdn` to 1e-15) |
| 2026-10-04 | Part 1 | Step 7 done: `ml_detector.m`, `P07_ml_detection.m` (distance = correlation metric; 16-QAM @ Eb/N0 10 dB: SER 0.0640, BER 0.0162, BER/SER 0.254; 4-QAM @ 2 dB: SER 0.1969; same decisions as `qamdemod`) |
| 2026-10-04 | Part 1 | Step 8 done: `syndrome_table.m`, `channel_decoder.m`, `P08_channel_decoder.m` (lecture example reproduced; 1-bit errors 48/48 corrected; 16-QAM @ Eb/N0 10 dB: BER 0.0162 → 0.0015 after decoding, uncoded 0.0020) |
| 2026-10-04 | Part 1 | Step 9 done: `link_simulation.m`, `P09_performance.m` (sim vs theory within ~6 % for 4/16/64-QAM; Eb/N0 @ BER 1e-4: 8.35 / 12.21 / 16.51 dB; (6,3) hard-decision coding gain ≈ 0.1 dB; RRC span 10 → 20 to remove truncation bias on 64-QAM) |
| 2026-10-04 | Part 1 | **Part 1 complete (9/9)** |
| 2026-12-13 | Part 2 | Steps 1-8 done. FSPL check 100.05 dB; n / σ fit 3.215 / 7.91 dB (true 3.2 / 8); 16-QAM cell radius 171 m at 90 % edge coverage, area coverage sim 0.965 vs Jakes 0.966 |
| 2026-12-13 | Part 2 | VehA: τ_rms 370 ns; one-tap receiver fails at Bs/Bc ≈ 0.6 for both PedA and VehA; Jakes J0 error 0.010; LCR/AFD match theory down to -30 dB |
| 2026-12-13 | Part 2 | Rayleigh penalty at BER 1e-3: 17.2 / 16.5 / 15.8 dB (4/16/64-QAM), diversity order 1.0; pilot 1/10 at f_dT_s = 0.03 floors at 1e-2, pilot 1/4 fixes it; (6,3) code + interleaver: diversity 1.91, 7.5 dB gain |
| 2026-12-13 | Part 2 | **Part 2 complete (8/8)** |
| 2026-12-13 | Part 3 | Steps 1-6 done. Oscillator bank = IFFT (3e-14); FFT 205x fewer multiplications at N = 1024; OFDM AWGN BER within 3 % of theory; PAPR @1e-3: 10-12 dB (OFDM) vs 5 dB (single carrier) |
| 2026-12-13 | Part 3 | Lecture two-tap example reproduced: |Y_0| = 90 = N', ICI 9.84 = theory; VehA ISI+ICI disappears once Ncp >= L - 1 (43 samples); Y = H.*X to 7e-16 |
| 2026-12-13 | Part 3 | VehA 15.36 MHz: OFDM + CP follows flat-Rayleigh theory, single carrier one-tap floors at 0.23; all bit errors on faded subcarriers |
| 2026-12-13 | Part 3 | Pilots: linear interpolation needs spacing 4, DFT interpolation works at 16 (< Nyquist 26.6) and aliases at 32; (6,3) + random frequency interleaver: 6.9 dB gain (block interleaver placed a codeword on only 2 subcarriers -> fixed) |
| 2026-12-13 | Part 3 | **Part 3 complete (6/6)** |
| 2026-12-13 | Part 4 | Steps 1-6 done. Case B = pure phase ramp (5e-15 after compensation); case C SIR = a²/(1-a²), a = (N-τ)/N, sim = theory; VehA safe range shrinks to [-29, 0] |
| 2026-12-13 | Part 4 | Fractional CFO: wanted power, CPE and SIR match the lecture formula (e.g. ε = 0.2: 0.876 vs 0.875); 16-QAM tolerates only |ε| < 0.021 (1 ppm at 3.5 GHz = 0.23) |
| 2026-12-13 | Part 4 | Lecture min-difference timing metric fails with CFO (RMS error ~240 samples), works without CFO; van de Beek ML exact in AWGN, +5 samples late in VehA -> back-off 18 gives P(safe) ≈ 1 |
| 2026-12-13 | Part 4 | van de Beek CFO error matches (1/g + 1/2g²)/(4π²LK); BER with estimated CFO = perfect compensation |
| 2026-12-13 | Part 4 | Integer CFO: plain correlation fails with timing offset or multipath; segmented correlation most robust |
| 2026-12-13 | Part 4 | Full chain: ZC PSS confuses a shift of +5 with the 18-sample back-off ramp (24/24 misses, BER floor); NR m-sequence PSS: all stages 100 %, 0.0 dB sync loss |
| 2026-12-13 | Part 4 | **Part 4 complete (6/6)** |
| 2026-12-13 | Parts 2-4 | **Scope changed: lecture parts keep only lecture-level verification; extensions go to homework-based practices.** Moved to `Archive_Advanced/` (not uploaded): Part 2 Step 8 (fading performance), Part 3 Step 6 (pilots, coded OFDM), Part 4 Step 6 (full sync, ZC vs m-sequence); removed sections: estimator spread / correlated shadowing, area coverage, Rician / LCR / AFD, PAPR, CFO tolerance, differential / segmented IFO. Results of those items listed above now refer to the archive |
| 2026-12-13 | Part 4 | New Step 6 (basic): ZC PSS cross-correlation finds cell ID and timing (±1 sample RMS) for SNR >= -15 dB in AWGN |
| 2026-12-13 | Parts 2-4 | **Part 2 (7/7), Part 3 (5/5), Part 4 (6/6) complete** |
| 2026-12-13 | Part 5 | Steps 1-3 done. Beam peak / combining gain = 10 log10 N (0/3.01/6.02/9.03 dB); null steering: interferer -300 dB, desired 5.78 dB; deep fade < -20 dB: 0.98 % (1 branch), 0.022 % (2 uncorrelated, theory 0.020 %), 0.19 % (ρ = 0.95); Alamouti / MRT noiseless error < 1e-15, mean gain SISO 1.00, selection 1.51, STBC 1.00, MRT 2.01 -> MRT - STBC = 3.01 dB |
| 2026-12-13 | Part 5 | Steps 4-6 done. MRC array gain = N_R (1.00/2.00/4.00/8.00), outage slopes 1/2/4, 2x2 Alamouti+MRC = 4, sim = gammainc theory; 2x2 ZF: noiseless 2e-14, post-ZF SNR gain 1.00 (2x2) / 3.01 (4x2) = N_R - N_T + 1; 2x2 capacity: multiplexing overtakes diversity above ~14 dB, high-SNR slope 1 vs 2 bit/s/Hz per 3 dB |
| 2026-12-13 | Part 5 | **Part 5 complete (6/6).** hw3 items (BER of MRC/MRT/STBC, ZF 4x4/8x8) left for the homework extension |
| 2026-12-13 | HW1 | P1-P4 done. AWGN SER = theory (QPSK/16/64 need 10.35/17.63/23.97 dB Es/N0 at 1e-3, Eb/N0 axis shifts by 10log10 k); detection on y without h saturates at 0.75 / 0.90 / 0.97; r = y/h follows Rayleigh theory, slope 1, penalty 19-21 dB at 1e-3 |
| 2026-12-13 | HW1 | Extensions: uncoded QAM stays ~6 dB from Shannon at every order (QPSK…1024-QAM) -> room for coding; Np = 1 pilot costs ~3 dB (= 10log10(1+1/Np)), pilot 0.1 ms old at 120 km/h (fd 389 Hz) gives an SER floor 2.6e-2 |
| 2026-12-13 | HW2 | P1-P2 re-implemented (own code). With CP and τ in [-32, 0]: |Y| = 1, phase = 2πkτ/N (error 1e-14), compensation exact; outside: SIR = a²/(1-a²) within 0.5 dB (200 blocks); 6-tap channel: exact recovery only in [-27, 0] = [-(Ncp-L+1), 0] |
| 2026-12-13 | HW2 | Extensions: usable timing window with CP 32 ~33-43 samples (QPSK…64-QAM), without CP only 1-12; numerology: best SCS 30 kHz (urban macro, high speed) and 120 kHz (28 GHz small cell) |
| 2026-12-13 | HW3 | MRC slopes 1/2/4 = theory; MRT = MRC (0.04 decades); Alamouti 2.9 dB behind MRT (theory 3.01); ZF precoder ≈ ZF receiver ≈ SISO Rayleigh (diversity 1): precoder mean gain 0.70 vs 0.99, same deep-fade tail (N·λmin ~ Exp(1)) |
| 2026-12-13 | HW3 | Extensions: MMSE 4.5 dB better than ZF at BER 1e-2 (4×4); 4×6 / 4×8 ZF give diversity 3 / 5 (sim = theory within 0.2 dB); Rx correlation 0.95 costs 6.6 dB at 1e-4; 2-bit codebook MRT loses 0.6 dB, outdated CSI (ρ = 0.9) loses diversity and falls behind Alamouti |
| 2026-12-13 | Capstone | Sync: P(success) ≥ 0.995 from -3 dB, CFO rms 84 Hz at 12 dB; DMRS NMSE follows 1/SNR, 1 DMRS floors at -8 dB (120 km/h), 2 DMRS at -21 dB |
| 2026-12-13 | Capstone | BLER 10 % at 2 bit/RE: SFBC 16QAM 10.0 dB, SM QPSK 11.7 dB, 1×2 16QAM 11.8 dB; implementation loss vs genie ~1.8-2.2 dB; link adaptation switches to 2-layer SM at 17.5 dB, peak 4.4 bit/s/Hz (38 Mbit/s in 10 MHz) |
| 2026-12-13 | All | **HW1 (4+2), HW2 (7+2), HW3 (4+2), Capstone (4/4) complete** |
| 2026-12-13 | All | Portfolio finalized: `docs/` write-ups (system view → tool → check → decision) for Parts 1-5, HW 1-3 and the capstone; README rewritten; `run_part1` added |
