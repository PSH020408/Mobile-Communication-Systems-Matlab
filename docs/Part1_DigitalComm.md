# Part 1 — Digital Communication System

> **System view.** Every 4G/5G link — the PDSCH that carries your video, the PUSCH that uploads a photo — is built from the same chain:
> bits → channel coding → QAM → pulse shaping → channel → matched filter → detection → decoding.
> Part 1 builds that chain block by block and checks each block against a number I can predict.

```
[Source] → [Encoder] → [QAM mapper] → [Pulse shaping] → (AWGN) → [Matched filter] → [ML detector] → [Decoder] → [BER]
  Step1      Step2        Step3           Step4          Step5        Step6             Step7          Step8      Step9
```

## How to read each step
For every block I answer four questions. The equation is only a tool for the third one.

| Question | Meaning |
|---|---|
| **Where is it in a real system?** | Which LTE / NR function does this block correspond to |
| **What does the tool predict?** | The one formula that gives a number to aim for |
| **How did I check it?** | What I simulated and what I measured |
| **What does it decide?** | The design choice an engineer makes with the result |

---

## Step 1 — Information source
- **In a real system:** the transport block handed down by the MAC layer. After scrambling it looks like fair coin flips.
- **Tool:** an i.i.d. source with P(1) = 0.5 carries 1 bit per bit (maximum entropy).
- **Check:** 10⁵ bits → P(b = 1) = 0.5009.
- **Decision:** later BER results are only valid if the source is unbiased.

## Step 2 — Channel encoder, (6,3) linear block code
- **In a real system:** NR uses LDPC (data) and polar codes (control). All of them are linear codes with a generator matrix G and a parity-check matrix H.
- **Tool:** G·Hᵀ = 0, code rate R = k/n, minimum distance d_min (corrects ⌊(d_min−1)/2⌋ errors).
- **Check:** the codebook matches the lecture, d_min = 3, R = 1/2, and the output matches the toolbox `encode`.
- **Decision:** redundancy costs rate (R = 1/2 halves the throughput); it pays off only if the decoder gains more than that (Step 9).

## Step 3 — QAM mapper (Gray, 3GPP)
- **In a real system:** NR modulation mapper (TS 38.211 §5.1): QPSK, 16/64/256/1024-QAM with Gray labelling.
- **Tool:** normalize the average power to 1 (16-QAM: 1/√10); Gray mapping makes a nearest-neighbour error cost only 1 bit.
- **Check:** average power = 1, neighbours differ by one bit, 16-QAM equals the 3GPP formula and the toolbox `qammod` point set.
- **Decision:** Gray mapping gives BER ≈ SER / log2 M. This is why link adaptation can switch QAM order without changing the coder.

![](../Part1_DigitalComm/Step03_Modulation/fig_P03_modulation.png)

## Step 4 — Pulse shaping (RRC)
- **In a real system:** limits the spectrum to the channel bandwidth (adjacent-channel leakage). The same idea later becomes OFDM's spectrum shaping.
- **Tool:** a raised-cosine spectrum has zero ISI at the sampling instants. Split as RRC at Tx and RRC at Rx, it gives the Nyquist pulse.
- **Check:** RRC matches `rcosdesign` to 1e-16. 99 % bandwidth: rectangular 6.88/T vs RRC(0.25) 1.10/T.
- **Decision:** the roll-off α trades bandwidth (1+α)/T against filter length and timing sensitivity.

## Step 5 — AWGN channel and SNR bookkeeping
- **In a real system:** thermal noise at the receiver. Link budgets and 3GPP requirements are quoted as SNR, theory books use Eb/N0.
- **Tool:** Es/N0 = Eb/N0 + 10log10(k·R). N0 sets the noise variance.
- **Check:** Eb/N0 10 dB → Es/N0 13.01 dB (k·R = 2). Measured N0 0.0503 vs target 0.0500.
- **Decision:** getting the SNR definition right is the first sanity check of any link simulation (HW 1 builds on this).

## Step 6 — Matched filter
- **In a real system:** the receive filter before sampling. It maximizes SNR at the decision instant.
- **Tool:** the output SNR of a matched filter equals Es/N0, the largest SNR any linear filter can reach.
- **Check:** SNR after MF 13.03 dB vs Es/N0 13.01 dB. Noiseless EVM: 12.5 % with Tx RRC only, 1.07 % with Tx+Rx RRC.
- **Decision:** with an RRC pair, sampling is ISI-free and noise-optimal at the same time.

## Step 7 — ML detection
- **In a real system:** the hard decision behind every demapper. A soft demapper (LLRs) is the same distance metric without the final min().
- **Tool:** minimum Euclidean distance = maximum correlation − energy term (equivalent metrics).
- **Check:** both metrics give identical decisions, the same as `qamdemod`. 16-QAM at 10 dB: SER 0.064, BER 0.016 (BER/SER = 0.25 = 1/log2 M → Gray works).

![](../Part1_DigitalComm/Step07_MLDetection/fig_P07_ml_detection.png)

## Step 8 — Syndrome decoder
- **In a real system:** the same parity-check idea runs inside LDPC decoders, which pass syndrome-like checks iteratively.
- **Tool:** s = r·Hᵀ points to the most likely error pattern (coset leader).
- **Check:** all 48 single-bit errors are corrected. 16-QAM at 10 dB: BER 0.0162 → 0.0015.

## Step 9 — End-to-end performance
- **In a real system:** the BLER/BER curve is how a modem is qualified (3GPP performance requirements).
- **Tool:** P_b ≈ (4/k)(1 − 1/√M)·Q(√(3k·Eb/N0/(M−1))).
- **Check:** simulation within about 6 % of theory for 4/16/64-QAM. Eb/N0 at BER 1e-4: 8.35 / 12.21 / 16.51 dB.
- **Decision:** each step up in QAM order costs about 4 dB. A weak hard-decision (6,3) code gains only about 0.1 dB at equal energy per information bit. This is why real systems use long, soft-decoded codes (the capstone uses soft Viterbi).

![](../Part1_DigitalComm/Step09_Performance/fig_P09_performance.png)

**Run:** `Part1_DigitalComm/run_part1.m`
