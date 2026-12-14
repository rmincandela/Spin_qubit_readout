function [random_sq,tduration,fsim,f0,amp_SET,noise_q,gain_LNA,Tn,ampmix,fmix,gain_mixer,order_filt_BPF, order_filt_LPF,ffilt_BPF, ffilt_LPF,gain_LPF,gain_stages,nbit,fsample,BW_noise] = parameters()
%% Define the parameters here

%Square wave
tduration = 2e-6;                 %duration of pulse
random_sq = true;

f0 = 0e9;
              %(sec) simulation stop time
fsim = 20e9;                       %(Hz) simulation sample rate
%t = (0:round(Tstop*fsim)-1)/(fsim); % time vector used for receiver simulation

%Input signal
%SET
signal_dBm = -125;      % -125  signal at input of LNA                  %[dBm]
noise_dBmHz = -201;     % -201 = -131 dBm - 70 dB %Noise at input of LNA
amp_SET = sqrt((10^(signal_dBm/10)*1e-3)*100)*1;   %[Vpeak]

%Noise SET
BW_noise = 0; %To compute 40e6
noise_q = (sqrt((10^(noise_dBmHz/10)*1e-3)*50))*sqrt(BW_noise/2);%*sqrt(fs/BW_noise))^1; %[Vrms]

%LNA
gain_LNA = 63;          %Gain in dB [V/V]
Tn = 1;                 %noise temperature of LNA

%Filter
order_filt_BPF = 2; %Try 1,2,3 with max fsample and max nbit                                      %Order Filter
ffilt_BPF =[500e6 1e9];     %500e6                          %Cutoff frequency


%Mixer
ampmix = 1;
fmix = 500e6;
gain_mixer = 0; %dB

%Filter
order_filt_LPF = 3; %Try 1,2,3 with max fsample and max nbit                                      %Order Filter
ffilt_LPF =500e6;     %500e6                          %Cutoff frequency
gain_LPF = 1;   %linear
%Gain Baseband
gain_stages = 30;

% %Limiter (Input range of ADC 0 - 1 V)
% UpLim = 15;
% LowLim = -15;

%ADC
nbit = 100;
fsample = fsim;
end