function [vout] = BPFilter_c(vin,BW,fsim,gain, n)
% Model of a first order low pass filter
% Paramters
% BW (Hz): -3db bandwidth of filter
% fsim (Hz): simulation sample rate
BW_LP = abs(BW(2)-BW(1));
[B,A] = butter(n,BW_LP/(0.5*fsim));
[num,den] = iirlp2bpc(B,A,BW_LP/(0.5*fsim),BW/(0.5*fsim));
vout=filter(num,den,vin)*gain;

end