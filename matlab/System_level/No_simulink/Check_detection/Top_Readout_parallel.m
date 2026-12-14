%% Simulator settings
clear all; clc; close all;

setenv('TMP', '<WORK_DIR>')
temp_folder = tempdir;

if strcmp(temp_folder, '<WORK_DIR>/') == 0
    error('Set the TMP folder to your working directory (<WORK_DIR>)')
end

parallel_yes = true;
plot_yes = false;
detection = true;

%Square wave
tduration = 0.1e-6;                 %duration of pulse
random_sq = false;

f0 = 1e9;
Tstop = 20*tduration;               %(sec) simulation stop time
fsim = 20e9;                        %(Hz) simulation sample rate
t = (0:round(Tstop*fsim)-1)/(fsim); % time vector used for receiver simulation



xlim_fft = [-4*f0 4*f0];
L = length(t);
faxis = linspace(0,fsim,L)-fsim/2;
%% Simulation
tic
niter = 1000;
for j = 1:100
parfor (i = 1:niter)
    [tdsample{i}, vout_ADC{i}, vout_ADC_nonoise{i},ADC_noise{i}, y_no_rand{i}, fsample] = signal_flow(t,tduration,f0, fsim,random_sq, parallel_yes);
    %% Detection
    [errors(i), filt{i},t2(:,i)]=  calc_BER(tdsample{i}, tduration, y_no_rand{i}, vout_ADC{i}, vout_ADC_nonoise{i}, fsample, fsim, parallel_yes);
    %[100*BER nbit fsample/1e9];
end
BER(j) = (sum(errors))/(9*niter)  % 9 is the number of points I check for every iteration
end

if niter ==1
    vout_ADC_nonoise = cell2mat(vout_ADC_nonoise{1});
    ADC_noise = cell2mat(ADC_noise);
    [SNR_ADC] = compute_SNR(vout_ADC_nonoise, ADC_noise)
end

%% Plots
if plot_yes == true
    filt = cell2mat(filt{1});
    tdsample = cell2mat(tdsample{1});
    vout_ADC = cell2mat(vout_ADC{1});

    %% Plot ADC
    Ldsample = length(tdsample);
   [amp_SET,noise_q,gain_LNA,Tn,nbit,fsample] = parameters(fsim,f0);
    
    faxis_dsample = linspace(0,fsample,Ldsample)-fsample/2;
    
    subplot(1,2,1)
    plot(tdsample,vout_ADC, 'LineWidth', 2)
    hold on
    plot(tdsample,filt/max(filt)*max(vout_ADC),'k', 'LineWidth', 2);
    plot(tdsample(t2(:,1)), filt(t2(:,1))/max(filt)*max(vout_ADC), 'bo', 'MarkerSize', 10);
    plot([tdsample(1) tdsample(end)],[0.5/max(filt)*max(vout_ADC) 0.5/max(filt)*max(vout_ADC)],'r--', 'LineWidth', 2);
    % plot(t,before_mixer,'m', 'LineWidth', 2);
    %plot(tdsample,after_filter,'b', 'LineWidth', 2);
    xlabel('')
    ylabel('ADC_{out}')
    grid on
    
    
    
    subplot(1,2,2)
    [fbin, fftADC, fftADC_dBm] = plot_PSD(vout_ADC,tdsample,fsim,xlim_fft,faxis_dsample);
    hold on
    
    %[fbin, fftADC, fftADC_dBm] = plot_PSD(after_filter,tdsample,fsim,xlim_fft,faxis_dsample);
    [fbin, fftADC, fftADC_dBm] = plot_PSD(filt,tdsample,fsim,xlim_fft,faxis_dsample);
    legend('ADC', 'matched filter')
    grid on
    
    
    %     p = [-1919 1 1920 1004];
    %     set(0, 'DefaultFigurePosition', p)
end
toc


