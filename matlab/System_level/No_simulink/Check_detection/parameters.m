function [amp_SET,noise_q,gain_LNA,Tn,nbit,fsample,BW_noise] = parameters(fsim,~)
%% Define the parameters here
%Input signal
%SET
signal_dBm = -125;      % -125  signal at input of LNA                  %[dBm]
noise_dBmHz = -50;     % -201 = -131 dBm - 70 dB %Noise at input of LNA
%amp_SET = sqrt((10^(signal_dBm/10)*1e-3)*100);   %[Vpeak]
amp_SET = 1;

%Noise SET
BW_noise = fsim; %To compute 40e6
noise_q = (sqrt((10^(noise_dBmHz/10)*1e-3)*50))*sqrt(BW_noise/2);%*sqrt(fs/BW_noise))^1; %[Vrms]
noise_q = sqrt((0.5e-9*50)*BW_noise/2);
%LNA
gain_LNA = 0;          %Gain in dB [V/V]
Tn = 0;                 %noise temperature of LNA


% %Limiter (Input range of ADC 0 - 1 V)
% UpLim = 15;
% LowLim = -15;

%ADC
nbit = 100;
fsample = fsim/1;
end