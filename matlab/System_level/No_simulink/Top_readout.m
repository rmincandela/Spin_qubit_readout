%% Simulator settings
clear all; clc; close all;
parallel_yes = false;
plot_yes = true;
detection = true;
SNR = false;


fsample = 20/10*1e9;
nbit_temp = [100];
for j = 1:length(nbit_temp)
    nbit = nbit_temp(j);
%% Define parameters
[random_sq,tduration,fsim,f0,amp_SET,noise_q,gain_LNA,Tn,ampmix,fmix,gain_mixer,order_filt,ffilt,gain_LPF,gain_stages,~,~,BW_noise] = parameters();
    Tstop = 20*tduration;
    t = (0:round(Tstop*fsim)-1)/(fsim); % time vector used for receiver simulation
%% Define the signal flow
[y, y_no_rand] = Square_wave(t, tduration,random_sq);
vin = amp_SET*sin(2*pi*f0*t).*y;
noise_SET = noise_q*randn(1,length(t));
v_LO = ampmix*sin(2*pi*fmix*t);
[vout_LNA, vout_LNA_nonoise, LNA_noise_out] = LNA(vin+noise_SET,vin, noise_SET, gain_LNA, Tn, BW_noise); %Input to LNA
[vout_mix, vout_mix_nonoise, mix_noise_out] = mixer(vout_LNA, vout_LNA_nonoise, LNA_noise_out,v_LO,gain_mixer); %LNA to mixer
[vout_LPF, vout_LPF_nonoise, LPF_noise_out] = LPfilter(vout_mix, vout_mix_nonoise, mix_noise_out,ffilt,fsim,gain_LPF, order_filt); %mixer to LPF
[v_gainStage, vout_gainstage_nonoise, gainstage_noise_out] = gain_stage(vout_LPF, vout_LPF_nonoise, LPF_noise_out, gain_stages);
[tdsample,vout_ADC, vout_ADC_nonoise, ADC_noise_out] = ADC(v_gainStage, vout_gainstage_nonoise,gainstage_noise_out,nbit,fsample,fsim,t); %LPF to ADC

%% Channel selection and downconversion
%To be parallelized
if detection == true
    freq2 = f0-500e6;   %Frequency of the digital mix to downconvert the channel to 0
    %freq2 = 487.5e6; 
    f3db = 20e6;   %Freq of the LPF after the mixer, before the matched filter
    [after_filter] = chan_sel(vout_ADC, freq2, f3db, tdsample, fsample, parallel_yes);
    [after_filter_nn] = chan_sel(vout_ADC_nonoise, freq2, f3db, tdsample, fsample, parallel_yes);
    [after_filter_noise] = chan_sel(ADC_noise_out, freq2, f3db, tdsample, fsample, parallel_yes);
    %% Detection
    [errors, filt,t2, max_filt]=  calc_BER(tdsample, tduration, y_no_rand, after_filter,after_filter_nn, fsample, fsim, parallel_yes);
    [~, filt_nn,~,~]=  calc_BER(tdsample, tduration, y_no_rand, after_filter_nn,after_filter_nn, fsample, fsim, parallel_yes);    
    [~, filt_noise,~,~]=  calc_BER(tdsample, tduration, y_no_rand, after_filter_noise,after_filter_nn, fsample, fsim, parallel_yes);   
    if max_filt == 0
        errors = max(t)/tduration/2-1;
    end
    last = round(max(t)/tduration/2) -1
    BER = (sum(errors))/(last)
end
%% Compute SNR
if SNR == true
    [SNR_LNA] = compute_SNR(vout_LNA_nonoise, LNA_noise_out)+10*log10(2)
    [SNR_mix] = compute_SNR(vout_mix_nonoise, mix_noise_out)+3
    [SNR_LPF] = compute_SNR(vout_LPF_nonoise, LPF_noise_out)+3
    [SNR_ADC] = compute_SNR(vout_ADC_nonoise, ADC_noise_out)+3
    [SNR_beforeMatched] = compute_SNR(after_filter_nn, after_filter_noise)+10*log10(2)
    [SNR_Matched] = compute_SNR(filt_nn, filt_noise)+10*log10(2)
    SNR_Matched - SNR_beforeMatched
    BER_expected = qfunc(10^((SNR_beforeMatched)/20))
end
%     xlim_fft = [-4*f0 4*f0];
%     L = length(t);
%     faxis = linspace(0,fsim,L)-fsim/2;
%     Ldsample = length(tdsample);
% faxis_dsample = linspace(0,fsample,Ldsample)-fsample/2;
% [fbin, fftADC, fftADC_dBm] = plot_PSD(after_filter,tdsample,fsim,xlim_fft,faxis_dsample);
Sigpow =  sum(ADC_noise_out.^2)/length(vout_ADC_nonoise);
plot(tdsample, after_filter)
[nbit Sigpow];
hold on
%plot(tdsample, downsample(y_no_rand,round(fsim/fsample))*max(after_filter))
end
%[m i Tn nbit]
%% Plots
if plot_yes == true
    xlim_fft = [-4*f0 4*f0];
    L = length(t);
    faxis = linspace(0,fsim,L)-fsim/2;
%% Plot LNA
    figure(2)
    subplot(5,2,1)
    plot(t, vout_LNA)
    xlabel('')
    ylabel('LNA_{out}')
    
    subplot(5,2,2)
    [fftLNA, fftLNA_dBm] = plot_PSD(vout_LNA,t,fsim,xlim_fft,faxis);
%% Plot Mixer and LO
    
    subplot(5,2,3)
    plot(t, v_LO)
    xlabel('')
    ylabel('Local Oscillator')
    
    subplot(5,2,4)
    plot_PSD(v_LO,t,fsim,xlim_fft,faxis);
    
    subplot(5,2,5)
    plot(t, vout_mix)
    
    xlabel('')
    ylabel('Mixer_{out}')
    
    subplot(5,2,6)
    [fbin, fftMix, fftMix_dBm] = plot_PSD(vout_mix,t,fsim,xlim_fft,faxis);
%% Plot LPF
    subplot(5,2,7)
    plot(t,v_gainStage)
    xlabel('')
    ylabel('LPF_{out}')
    ylabel('GainBB_{out}')

    subplot(5,2,8)
    [fbin, fftLPF, fftLPF_dBm] = plot_PSD(vout_LPF,t,fsim,xlim_fft,faxis);
%% Plot ADC
%faxis_dsample = downsample(faxis, round(fsim/fsample));
Ldsample = length(tdsample);
faxis_dsample = linspace(0,fsample,Ldsample)-fsample/2;

    subplot(5,2,9)
    plot(tdsample,vout_ADC)
    hold on
    plot(tdsample,filt/max(abs(filt))*max(abs(vout_ADC)),'k', 'LineWidth', 2);
    plot(tdsample(t2), filt(t2)/max(abs(filt))*max(abs(vout_ADC)), 'bo', 'MarkerSize', 10);
    %plot(tdsample(2*t2), filt(2*t2)/max(filt)*max(vout_ADC), 'ko', 'MarkerSize', 10);
    % plot(t,before_mixer,'m', 'LineWidth', 2);
    plot(tdsample,after_filter/max(abs(after_filter))*max(abs(vout_ADC)),'b', 'LineWidth', 2);
    xlabel('')
    ylabel('ADC_{out}')
    
    subplot(5,2,10)
    [fbin, fftADC, fftADC_dBm] = plot_PSD(vout_ADC,tdsample,fsim,xlim_fft,faxis_dsample);
    hold on
    [fbin, fftADC, fftADC_dBm] = plot_PSD(after_filter,tdsample,fsim,xlim_fft,faxis_dsample);
    [fbin, fftADC, fftADC_dBm] = plot_PSD(filt,tdsample,fsim,xlim_fft,faxis_dsample);
    legend('ADC','Before Matc', 'Match', 'location','southeastoutside')
    
    
%     p = [-1919 1 1920 1004];
%     set(0, 'DefaultFigurePosition', p)
end



