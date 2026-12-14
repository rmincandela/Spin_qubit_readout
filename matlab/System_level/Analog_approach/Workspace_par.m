
clear all; clc; close all;
%**************************************************************************
%Simulator settings
%**************************************************************************
Tmax = 1e-6;
set_param('Readout_spin_with_Mixer', 'StopTime', num2str(Tmax))
options = simset('SrcWorkspace','base', 'Solver', 'ode45','ReturnWorkspaceOutputs', 'on');


%**************************************************************************
%% Core
%**************************************************************************
%Single sinusoid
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
f = 200e6;
fs = 1e12;
phase = 0;

omega = 2*pi*f;
tduration = 50e-9; %duration of pulse
random_sq = false;
t = 0:1/fs:Tmax;
y = Square_wave(t, tduration,random_sq);
% y = ones(1,length(t));
Sin1 = timeseries(amp*sin(omega*t+phase).*y + noise_q*randn(1,length(t)),t);
%**************************************************************************
%Simulator options
N = 50;
tic
count_errors = 0;
fsample = 20e6;
dsample = fs/fsample;
for M = 1:10
    for i = 1:N
        Sin1 = timeseries(amp*sin(omega*t+phase).*y + noise_q*randn(1,length(t)),t, 'name', strcat('ts_', num2str(i)));
        Sin12{i} = Sin1;
    end
    tsc = tscollection(Sin12,'name','tsc');
    
    parfor (i = 1:N)
        assignin('base', 'Sin1', get(tsc, strcat('ts_', num2str(i))));
        out{i} = sim('Readout_spin_with_Mixer',[],options);
    end
    
    %**************************************************************************
    %
    
    
    for i = 1:N
        ADC_out_I = out{i}.ADC_out_I;
        Filter_out_I = out{i}.Filter_out_I;
        Gain_bb_out_I = out{i}.Gain_bb_out_I;
        Input_sig = out{i}.Input_sig;
        LNA_out = out{i}.LNA_out;
        LO_I = out{i}.LO_I;
        Mixer_out_I= out{i}.Mixer_out_I;
        tout = out{i}.tout;
        
        
        % Detection
        final = downsample(ADC_out_I, dsample);
        inp_sqW = downsample(y, dsample);
        matches = final == inp_sqW';
        check = find(matches<1);
        if isempty(check)
            count_errors = count_errors+0;
            
        else
            count_errors = count_errors+length(check);
        end
        alpha(M*i) = length(check);
        i
    end
end
toc