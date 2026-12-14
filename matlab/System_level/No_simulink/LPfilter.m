function [vout,signal_out, noise_out] = LPfilter(vin, signal, noise,BW,fsim,gain, n)
% Model of a first order low pass filter
% Paramters
% BW (Hz): -3db bandwidth of filter
% fsim (Hz): simulation sample rate

    
[B,A] = butter(n,BW/(0.5*fsim));
%[B,A] = cheby1(n,3,BW/(0.5*fsim));
vout=filter(B,A,vin)*gain;
signal_out=filter(B,A,signal)*gain;
noise_out=filter(B,A,noise)*gain;

end