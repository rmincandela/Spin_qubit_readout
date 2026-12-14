function [SNR] = compute_SNR(signal, noise)
    
SNR = snr(signal, noise);
    Sigpow =  sum(signal.^2)/length(signal) %[V^2]
    noisepow =  sum(noise.^2)/length(noise) %[V^2]
    SNR_check = 10*log10(Sigpow/noisepow);
    if abs(SNR-SNR_check)>0.001
        sprintf('SNR = %f', SNR)
        sprintf('SNR_check= %f', SNR_check)
        error('SNR error!!')
    end
    
end