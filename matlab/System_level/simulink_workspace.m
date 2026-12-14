%**************************************************************************
% Things to change
%**************************************************************************
Tmax = 1e-6;
fs = 1e12;
Sample_time = 1/fs;    %This is both in the random number gen for the noise and in the input sinusoid

%SET
signal_dBm = -125;                          %[dBm]
noise_dBm = -131;
BW_noise = 10e6;
noise_q = (sqrt((10^(noise_dBm/10)*1e-3)*50)*sqrt(fs/BW_noise))^1; %[Vrms]
%Input Signal
switch1 = 1;        %if 1 it passes the single sin, if -1 multiple sin
%Single sin
random_sq = false;
amp = sqrt((10^(signal_dBm/10)*1e-3)*100);   %[Vpeak]

% noise_q = 0;
f = 200e6;
phase = 0;
%Multiple sin
Nch = 10;
fstart = 100e6;
spacing = 20e6;
%Square wave
tduration = 50e-9; %duration of pulse
%LNA
G_dB = 40;          %Gain in dB
Tn = 0.7;                 %noise temperature of LNA
Nres = 2*1.38e-23*50*290;   %Resistor noise
linearity_yes = false;
noise_yes = false;
%Mixer
amp2 = 1;
f2 = f;
phase_I = 0;
phase_Q = pi/2;
%Filter
n = 2;                                       %Order Filter
ffilt = 20e6;                                %Cutoff frequency
%Gain Baseband
G1_bb_dB = 100;
noise_bb = 1;      %[V^2]   %Input noise of baseband gain
linearity_bb_yes = false;
noise_bb_yes = false;
%Limiter (Input range of ADC 0 - 1 V)
UpLim = 1;
LowLim = 0;
%ADC
nbit = 0;
fsample = 20e6;



% Other variables
count_errors = 0;

% %**************************************************************************
% %Simulator settings
% %**************************************************************************
% 
% set_param('Readout_spin_with_Mixer', 'StopTime', num2str(Tmax))
% options = simset('SrcWorkspace','current', 'Solver', 'ode45');


%**************************************************************************
%% Core
%**************************************************************************
%Single sinusoid
omega = 2*pi*f;
t = 0:1/fs:Tmax;
y = Square_wave(t, tduration,random_sq);
% y = ones(1,length(t));
% Sin1 = timeseries(amp*sin(omega*t+phase).*y + noise_q*randn(1,length(t)),t);
%Multiple sinusoids
SumSin = makeSinusoidsSimul(amp, fs, Nch, fstart, spacing, Tmax);
Sample_time3 = Sample_time;

% xlim_fft = [-fs/2 fs/2];
xlim_fft = [-4*f 4*f];

%LNA
G1 = 10^(G_dB/20);         %Gain
if linearity_yes == true
    G2 = 0;
    G3 = 0;
else
    G2 = 0;
    G3 = 0;
end
if noise_yes == true
    noise_power = Tn/290*Nres*fs;    %[V^2]
else
    noise_power = 0;
end

%Mixer
omega2 = 2*pi*f2;
Sample_time2 = Sample_time;

%Filter
[zb,pb,kb] = butter(n,2*pi*ffilt,'s');
[bb,ab] = zp2tf(zb,pb,kb);
numerator_Filt = bb; %%bb
denominator_Filt = ab; %%ab

%Gain baseband
G1_bb = 10^(G1_bb_dB/20);         %Gain
if linearity_bb_yes == true
    G2_bb = 0;
    G3_bb = 0;
else
    G2_bb = 0;
    G3_bb = 0;
end
if noise_bb_yes == true
    noise_power_bb = noise_bb;    %[V^2]
else
    noise_power_bb = 0;
end



%ADC
dsample = round(fs/fsample);
quant_interval = UpLim/2^nbit;