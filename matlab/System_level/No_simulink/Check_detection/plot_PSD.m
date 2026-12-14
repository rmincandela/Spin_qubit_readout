function [fbin, fft_out, fftout_dB] = plot_PSD(vin,t,fsim, xlim_fft, faxis)
L = length(t);
        fbin = 1/(L/fsim);
        [c, indexfft1] = min(abs(faxis - (xlim_fft(1))));
        [c, indexfft2] = min(abs(faxis - (xlim_fft(2))));
        %noise_bins_shift = faxis(indexfft5:indexfft6);
        fft_out = abs(fft(vin)/L);
        % dB
        fftout_dB = 20*log10(fft_out);
        fftout_dB_shift = fftshift(fftout_dB);
        plot(faxis(indexfft1:indexfft2), fftout_dB_shift(indexfft1:indexfft2), 'LineWidth', 2);
           %plot( fftout_dB, 'LineWidth', 2);

        
      

end
