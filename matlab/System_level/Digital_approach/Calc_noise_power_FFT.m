clc; close all; clear fft_noise fft_noise_dB
fft_noise = fft((out{1}.noise_block)/(G1*L));
%fft_noise = fft(after_filter/L);

fft_noise_dB = 20*log10(fftshift(abs(fft_noise)));

[c, indexfft] = min(abs(freq - (100e6)));
[c, indexfft2] = min(abs(freq - (120e6)));
noise_bins = freq(indexfft:indexfft2);
plot(freq, fft_noise_dB,'r', 'LineWidth', 2)
hold on
plot(freq(indexfft:indexfft2), fft_noise_dB(indexfft:indexfft2),'b', 'LineWidth', 2)
noisepower = fft_noise.*conj(fft_noise);
noisepower = sum(noisepower(indexfft:indexfft2))
noisepower_dBm = 10*log10(noisepower/50/1e-3)