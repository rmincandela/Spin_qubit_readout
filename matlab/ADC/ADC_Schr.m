clear all; clc; close all;
load ADC_Schr

BWq = 20e6;
nq = ceil(Sampling_frequency/2/BWq);
SNR = 10^(12/20);
Power = (SNR^2.*Sampling_frequency/2)./(10.^(Envelope_Schreier/10));

subplot(3,1,1)
semilogx(Sampling_frequency, Envelope_Schreier);
hold on
subplot(3,1,2)
loglog(Sampling_frequency, Power);

Pqubit = Power./nq;

subplot(3,1,3)
loglog(Sampling_frequency, Pqubit);
xlim([40e6 1000000000000.00])