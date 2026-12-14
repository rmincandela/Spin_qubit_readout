function [vout, signal_out, noise_out] = LNA(vin ,signal, noise, gain, Tn, BW_noise)
% Simplified model of an LNA.
% Parameters explanation:
% gain (dB) : LNA gain
% NF (dB) : LNA NF
%adding noise to vin according to NF
Nres = 4*1.38e-23*50*290;    %Resistor noise
sigma_out = sqrt(Tn/290*(Nres/4)*(BW_noise/2))*10^(gain/20);
noise_LNA = sigma_out*randn(1,length(vin));

%applying the RF gain
vout = 10^(gain/20) * vin+noise_LNA;
signal_out = 10^(gain/20) * signal;
noise_out =10^(gain/20) * noise + noise_LNA; %this is valid because the sum of the variances is equal to the variance of the sum if the processes are uncorrelated
end



