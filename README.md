# Spin Qubit Readout: System-Level Model in MATLAB

MATLAB models developed during my PhD on **reading out spin qubits with classical electronics at cryogenic temperatures**.

The code is a **system-level model** of the full readout chain: the signal and noise coming out of the qubit sensor, and each block of the classical electronics that processes them. Every block has its own equations and non-idealities. The goal is to compute the final **SNR** and **bit error rate (BER)** and find out which part of the chain limits performance the most.

Two readout architectures are compared, to see which is more efficient and effective:

1. **Classical OOK readout**: the sensor signal is amplified, mixed down with a local oscillator, low-pass filtered, amplified and digitised, then detected in the digital domain.
2. **Sub-sampling IQ readout**: the signal is split into I and Q paths (quadrature LOs, each with its own low-pass filter, gain and ADC) and sampled at a reduced rate, with ADC mismatch included, to see how it compares with the classical chain.

## Signal chain

```
 qubit sensor      LNA      filter      mixer      LPF     gain stages     ADC       digital detection
 (signal + noise) -> -> BPF -> (LO) ->   -> -> (quantisation, -> channel selection
                                                                   sampling)   matched filter, BER
```

Each block takes the noisy signal, the noiseless signal and its own noise contribution separately. This makes it possible to compute SNR at every node and attribute the degradation to a specific block. Non-idealities include the LNA noise temperature and gain, filter order and bandwidth, ADC resolution and sampling rate (quantisation noise), and noise folding.

## Repository structure

```
matlab/
├── System_level/             Main readout-chain simulations
│   ├── No_simulink/          OOK chain, pure MATLAB (parameters.m, signal_flow.m, Top_readout.m, ...)
│   │   └── Check_detection/  Detection-stage debugging and plots
│   ├── No_simulink_subsamp_IQ/   Sub-sampling IQ chain
│   ├── Analog_approach/      Simulink/MATLAB workspaces for the analog-domain frequency-multiplexed readout
│   ├── Digital_approach/     Digital-domain channel selection (with and without mixer), parallelised runs, BER sweeps
│   └── BER_calculation, Multilevel_BER, Plot_BER, SNR_vs_qubitBW, Matched_filter_example
├── SET/                      Single-electron transistor / quantum-dot sensor models
├── Dispersive_simulation/    Dispersive (RF) readout: master-equation model of the charge sensor
├── ADC/                      ADC models (Walden figure of merit, Schreier)
├── BER_SQNR.m                BER vs ADC resolution
├── Noise_FDMA.m              Noise in frequency-division multiplexed readout
├── Shot_noise_QPC.m          Shot noise of a quantum point contact
├── Quantum_conductance.m     Quantum point contact conductance
└── TIA_noise.m               Transimpedance-amplifier noise
```

## How to run

1. Open MATLAB (Signal Processing Toolbox required; Parallel Computing Toolbox for the `*_parallel` scripts).
2. Go to `matlab/System_level/No_simulink` (OOK) or `matlab/System_level/No_simulink_subsamp_IQ` (sub-sampling IQ).
3. Edit `parameters.m` to set the signal level, noise, LNA gain and noise temperature, filter orders and cutoffs, mixer frequency, ADC resolution and sample rate.
4. Run `Top_readout.m` for a single run with plots, or `Top_Readout_parallel.m` for sweeps.
   The parallel scripts set the `TMP` folder with `setenv`; replace the `<WORK_DIR>` placeholder with a folder on your machine.

The scripts print the BER (and the SNR at each node when `SNR = true`).

## Notes

- Machine-specific paths were replaced by placeholders (`<WORK_DIR>`).
- Older versions of some functions are kept next to the current ones (for example `calc_BER_old.m`, `chan_sel2.m`).

## Author

Rosario Incandela
