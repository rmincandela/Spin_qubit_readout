clear all; clc; close all;

fs = 1e12;
dt = 1/fs;
fin = 1e8:1e8:10e8;
tmax = 10./(min(fin));
t = 0:dt:tmax;
A = 150e-12;
sigma = 50e-12;
noise = sigma*randn(1, length(t));
for i = 1:length(fin)
    ytemp = A*sin(2*pi*fin(i)*t)+noise;
    if i == 1
        ysum = ytemp;
    else
        ysum = ysum + ytemp;
    end
end
y = A*sin(2*pi*fin(1)*t)+noise;
% window = kaiser(length(y),5)';
window = 1;
faxis = 0:1/tmax:fs;
ffty = 20*log10(abs(fft(y.*window)/length(y)*2));
fftysum = 20*log10(abs(fft(ysum.*window)/length(ysum)*2));
BW_q = 10e6;
Npts = length(t);
fbin = 1/(Npts*dt);
nr_periods = round(BW_q/2/fbin);
% maintone    = floor(length(fftADC_dBm)/2);                   % pointer to main tone
maintone    = nr_periods + floor(length(ffty)/2);
signal_bins = [maintone-2 : maintone+2];        % width of Kaiser(20) window's main lobe
inband_bins = [maintone-BW_q/fbin/2 : BW_q/fbin/2+maintone];                      % pointer to inband bins
noise_bins  = setdiff(inband_bins,signal_bins); % pointer to noise bins



subplot(2,2,1)
plot(t, ysum,'b', 'LineWidth',2)
% subplot(2,2,2)
% xlim([0 fs/2])
subplot(2,2,3)
plot(t, y,'r', 'LineWidth',2)
subplot(2,2,[2 4])
semilogx(faxis(1:round(end/2)), fftysum(1:round(end/2)),'b', 'LineWidth',2)
hold on
semilogx(faxis(1:round(end/2)), ffty(1:round(end/2)),'k', 'LineWidth',2)

% plot(faxis(signal_bins), ffty(signal_bins), '--r', 'MarkerFaceColor', 'r', 'LineWidth', 3)
% plot(faxis(inband_bins), ffty(inband_bins), '--g', 'MarkerFaceColor', 'g', 'LineWidth', 3)
% plot(faxis(noise_bins), ffty(noise_bins), '--c', 'MarkerFaceColor', 'c', 'LineWidth', 3)

xlim([0 fs/2])
