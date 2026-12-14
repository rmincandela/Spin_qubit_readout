function [vout] = LPfilter2(vin,BW,fsim,gain, n)
% Model of a first order low pass filter
% Paramters
% BW (Hz): -3db bandwidth of filter
% fsim (Hz): simulation sample rate

[B,A] = butter(n,BW/(0.5*fsim));
%[B,A] = cheby1(n,3,BW/(0.5*fsim));
vout=filter(B,A,vin)*gain;

end