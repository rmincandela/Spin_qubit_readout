function [tdsample, vout, signal_out, noise_out] = ADC(vin, signal,noise, Nbit,fs,fsim, t,sigma_mismatch)
% Model of an ADC
% Paramters
% fs (Hz): ADC sample-rate
% Nbit : ADC number of bits
% fsim (Hz): simulation sample rate

%sample the data and quantize it, VFS=1V

LSB = 1/(2^Nbit-1)*(1+sigma_mismatch*randn(1));
%vout = LSB*round(upsample(downsample(vin,round(fsim/fs))/LSB, round(fsim/fs)));
%vout = LSB*round(downsample(vin,round(fsim/fs))/LSB);
vout = quant(downsample(vin,round(fsim/fs)), LSB);
signal_out = quant(downsample(signal, round(fsim/fs)), LSB);
%signal_out = LSB*round(downsample(signal,round(fsim/fs))/LSB);
noise_out = LSB*round(downsample(noise,round(fsim/fs))/LSB);

tdsample = downsample(t, round(fsim/fs));
%tdsample = t;
end