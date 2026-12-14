close all; clc; clear all;

nbit = 1:10;
lost_amp = 0.5/12.2e-3;
actual_BW = 250e6/500e3;
SQNR = 6.02*nbit+1.76-20*log10(lost_amp)+10*log10(actual_BW);
SNR = 8.6;
BER = [0.5 0.5 0.0038 3.9375e-4 2.875e-4 1.8125e-4 1.5625e-4 1.5625e-4 2.1875e-4 2.25e-4];
plotyy(nbit, SQNR,nbit, BER*100)
hold on
plot([nbit(1) nbit(end)], [SNR SNR], 'b', 'LineWidth', 1.5)
plot([nbit(1) nbit(end)], [SNR+10 SNR+10], 'k--', 'LineWidth', 1.5)
grid on
legend('SQNR','SNR','SNR+10','BER')

figure(2)
[ax, h1, h2] = plotyy(nbit(3:end), SQNR(3:end),nbit(3:end), BER(3:end)*100)
h1.Color = 'r';
h2.Color = 'g';
h1.LineWidth = 2;
h2.LineWidth = 2;
ylabel(ax(1), 'SQNR, SNR [dB]');
ylabel(ax(2), 'BER [%]');
xlabel('nbit')
hold on
plot([nbit(1) nbit(end)], [SNR SNR], 'b', 'LineWidth', 1.5)
plot([nbit(1) nbit(end)], [SNR+10 SNR+10], 'k--', 'LineWidth', 1.5)
grid on
legend('SQNR','SNR','SNR+10','BER')