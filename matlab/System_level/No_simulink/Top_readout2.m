%% Simulator settings
clear all; clc; close all;
%%
setenv('TMP', '<WORK_DIR>')
temp_folder = tempdir;

if strcmp(temp_folder, '<WORK_DIR>/') == 0
    error('Set the TMP folder to your working directory (<WORK_DIR>)')
end
%%
parallel_yes = false;
plot_yes = true;
detection = false;
linearity_yes = true;
[random_sq,tduration,fsim,f0,amp_SET,noise_q,gain_LNA,Tn,ampmix,fmix,gain_mixer,order_filt_BPF, order_filt_LPF,ffilt_BPF, ffilt_LPF,gain_LPF,gain_stages,nbit,fsample,BW_noise] = parameters();
amp_SET2 = 0;
%fsample_temp = fliplr([20/18 20/16 20/15 20/13.8 20/13 20/12 20/10]*1e9);
fsample_temp = 20/15*1e9;
nbit_temp = fliplr([100]);
f1_temp = 0.72e9;
f2_temp = 0.6e9;
phase_temp_1 = -10;
phase_temp_2 = 60;
g2 = 0e4;
g3 = 0;
%% Simulation
tic
niter = 1;

for j = 1:length(fsample_temp)
    phase_1 = phase_temp_1(1);
    phase_2 = phase_temp_2(1);
    f1 = f1_temp(1);
    f2 = f2_temp(1);
    fsample = fsample_temp(j);
    Tstop = 100*tduration;
    t = (0:round(Tstop*fsim)-1)/(fsim); % time vector used for receiver simulation
    for k = 1:length(nbit_temp)
        nbit = nbit_temp(k);

            %% Define the signal flow
[y, y_no_rand, sequence1] = Square_wave(t, tduration,random_sq);

[y2, ~, sequence2] = Square_wave(t, tduration,random_sq);

vin = amp_SET*sin(2*pi*f1*t).*y+ amp_SET2*sin(2*pi*f2*t).*y2;
noise_SET = noise_q*randn(1,length(t));
v_LO = ampmix*sin(2*pi*fmix*t);
[vout_LNA, vout_LNA_nonoise, LNA_noise_out] = LNA(vin+noise_SET,vin, noise_SET, gain_LNA, Tn, BW_noise); %Input to LNA
[vout_BPF, vout_BPF_nonoise, BPF_noise_out] = LPfilter(vout_LNA, vout_LNA_nonoise, LNA_noise_out,ffilt_BPF,fsim,gain_LPF, order_filt_BPF); %LNA to BPF
[vout_mix, vout_mix_nonoise, mix_noise_out] = mixer(vout_BPF, vout_BPF_nonoise, BPF_noise_out,v_LO,gain_mixer); %BPF to mixer
[vout_LPF, vout_LPF_nonoise, LPF_noise_out] = LPfilter(vout_mix, vout_mix_nonoise, mix_noise_out,ffilt_LPF,fsim,gain_LPF, order_filt_LPF); %mixer to LPF
[v_gainStage, vout_gainstage_nonoise, gainstage_noise_out] = gain_stage(vout_LPF, vout_LPF_nonoise, LPF_noise_out, gain_stages,g2,g3);
[tdsample,vout_ADC, vout_ADC_nonoise, ~] = ADC(v_gainStage, vout_gainstage_nonoise,gainstage_noise_out,nbit,fsample,fsim,t); %LPF to ADC

            %% Channel selection and downconversion. Here fsim = fsample
            %Ch1
            freq2_1 = f1-500e6;  %Frequency of the digital mix to downconvert the channel to 0
            f3db_1 = 10e6;   %Freq of the LPF after the mixer, before the matched filter
            [after_filter_1, ~] = chan_sel(vout_ADC, freq2_1, f3db_1, tdsample, fsample,phase_1, parallel_yes);
            [after_filter_nn_1, ~] = chan_sel(vout_ADC_nonoise, freq2_1, f3db_1, tdsample, fsample,phase_1, parallel_yes);
            
            %Ch2
            freq2_2 = f2-500e6;  %Frequency of the digital mix to downconvert the channel to 0
            f3db_2 = 10e6;   %Freq of the LPF after the mixer, before the matched filter
            [after_filter_nn2, ~] = chan_sel2(vout_ADC_nonoise, freq2_2, f3db_2, tdsample, fsample,phase_2, parallel_yes, linearity_yes);
            [after_filter2, ~] = chan_sel2(vout_ADC, freq2_2, f3db_2, tdsample, fsample,phase_2, parallel_yes, linearity_yes);
            
            
            %% Detection
            %Ch1
            [errors1, filt1,t2_1, max_filt_1] = calc_BER(tdsample, tduration, y_no_rand, after_filter_1, after_filter_nn_1,sequence1, fsample, fsim, parallel_yes);
            %Ch2
            [errors2, filt2,t2_2, max_filt_2] = calc_BER2(tdsample, tduration, y_no_rand, after_filter2, after_filter_nn2,sequence2, fsample, fsim, parallel_yes, linearity_yes);
            

            
        end
        %filt_store{j,k} = filt;
        last = round(max(t)/tduration/2) - 1;
        BER_1(j,k) = (sum(errors1))/(18*niter)  % 9 is the number of points I check for every iteration
        if linearity_yes == true
            BER_2(j,k) = (sum(errors2))/(18*niter)  % 9 is the number of points I check for every iteration
        end
        if plot_yes == false
            clear after_filter_1 after_filter_nn_1 filt1 t2_1 tdsample vout_ADC vout_ADC_nonoise y_no_rand
            clear after_filter2 after_filter_nn2 filt2 t2_2 sequence1 sequence2
        end
    
end
%% Plots
if plot_yes == true
    fsim = 20e9;
    xlim_fft = [-4*max(f1,f2) 4*max(f1,f2)];
    L = length(t);
    faxis = linspace(0,fsim,L)-fsim/2;
   
    

    
    Ldsample = length(tdsample);
    %[amp_SET,noise_q,gain_LNA,Tn,ampmix,fmix,gain_mixer,order_filt,ffilt,gain_LPF,gain_stages,nbit,fsample] = parameters(fsim,f0);
    
    faxis_dsample = linspace(0,fsample,Ldsample)-fsample/2;
    figure(1)
    subplot(1,2,1)
    plot(tdsample,vout_ADC)
    hold on
    plot(tdsample,filt1/max(abs(filt1))*max(abs(vout_ADC)),'k', 'LineWidth', 2);
    plot(tdsample,after_filter_1/max(abs(after_filter_1))*max(abs(vout_ADC)),'b', 'LineWidth', 2);
    plot(tdsample(t2_1(:,1)), filt1(t2_1(:,1))/max(abs(filt1))*max(abs(vout_ADC)), 'bo', 'MarkerSize', 10);
    %plot([tdsample(1) tdsample(end)],[0.5/max(filt)*max(vout_ADC) 0.5/max(filt)*max(vout_ADC)],'r--', 'LineWidth', 2);
    % plot(t,before_mixer,'m', 'LineWidth', 2);
    
    xlabel('')
    ylabel('ADC_{out}')
    grid on
    
    legend('ADC out', 'Matched Filt','before matched')
    
    subplot(1,2,2)
    plot(tdsample,vout_ADC)
    hold on

        
        plot(tdsample,filt2/max(abs(filt2))*max(abs(vout_ADC)),'k', 'LineWidth', 2);
        plot(tdsample,after_filter2/max(abs(after_filter2))*max(abs(vout_ADC)),'b', 'LineWidth', 2);
        plot(tdsample(t2_2(:,1)), filt2(t2_2(:,1))/max(abs(filt2))*max(abs(vout_ADC)), 'bo', 'MarkerSize', 10);
        %plot([tdsample(1) tdsample(end)],[0.5/max(filt)*max(vout_ADC) 0.5/max(filt)*max(vout_ADC)],'r--', 'LineWidth', 2);
        % plot(t,before_mixer,'m', 'LineWidth', 2);

    xlabel('')
    ylabel('ADC_{out}')
    grid on
    
    legend('ADC out', 'Matched Filt','before matched')
    
    figure(2)
    subplot(1,2,1)
    [~, ~, ~] = plot_PSD(vout_ADC,tdsample,fsample,xlim_fft,faxis_dsample);
    hold on
    %[fbin, fftADC, fftADC_dBm] = plot_PSD(before_mixer1,tdsample,fsample,xlim_fft,faxis_dsample);
    [~, ~, ~] = plot_PSD(after_filter_1,tdsample,fsample,xlim_fft,faxis_dsample);
    [~, ~, ~] = plot_PSD(filt1,tdsample,fsample,xlim_fft,faxis_dsample);
    grid on
    legend('ADC out','Before matched','Matched filt')
    
    
    subplot(1,2,2)
    [~, ~, ~] = plot_PSD(vout_ADC,tdsample,fsample,xlim_fft,faxis_dsample);
    hold on
    if linearity_yes == true
        %[fbin, fftADC, fftADC_dBm] = plot_PSD(before_mixer2,tdsample,fsample,xlim_fft,faxis_dsample);
        [~, ~, ~] = plot_PSD(after_filter2,tdsample,fsample,xlim_fft,faxis_dsample);
        [~, ~, ~] = plot_PSD(filt2,tdsample,fsample,xlim_fft,faxis_dsample);
    end
    grid on
    legend('ADC out','Before matched','Matched filt')
    %% Plots

%%Plot LNA
    figure(3)
    subplot(5,2,1)
    plot(t, vout_LNA)
    xlabel('')
    ylabel('LNA_{out}')
    
    subplot(5,2,2)
    [fftLNA, fftLNA_dBm] = plot_PSD(vout_LNA,t,fsim,xlim_fft,faxis);
%%Plot Mixer and LO
    
    subplot(5,2,3)
    plot(t, vout_BPF)
    xlabel('')
    ylabel('BPF_{out}')
    
    subplot(5,2,4)
    plot_PSD(vout_BPF,t,fsim,xlim_fft,faxis);
    
    subplot(5,2,5)
    plot(t, vout_mix)
    
    xlabel('')
    ylabel('Mixer_{out}')
    
    subplot(5,2,6)
    [fbin, fftMix, fftMix_dBm] = plot_PSD(vout_mix,t,fsim,xlim_fft,faxis);
%%Plot LPF
    subplot(5,2,7)
    plot(t,vout_LPF)
    xlabel('')
    ylabel('LPF_{out}')
    ylabel('GainBB_{out}')

    subplot(5,2,8)
    [~, fftLPF, fftLPF_dBm] = plot_PSD(vout_LPF,t,fsim,xlim_fft,faxis);
%%Plot ADC
%faxis_dsample = downsample(faxis, round(fsim/fsample));
Ldsample = length(tdsample);
faxis_dsample = linspace(0,fsample,Ldsample)-fsample/2;

    subplot(5,2,9)
    plot(tdsample,vout_ADC)
    hold on
    plot(tdsample,filt1/max(abs(filt1))*max(abs(vout_ADC)),'k', 'LineWidth', 2);
    plot(tdsample(t2_1), filt1(t2_1)/max(abs(filt1))*max(abs(vout_ADC)), 'bo', 'MarkerSize', 10);
    %plot(tdsample(2*t2), filt(2*t2)/max(filt)*max(vout_ADC), 'ko', 'MarkerSize', 10);
    % plot(t,before_mixer,'m', 'LineWidth', 2);
    plot(tdsample,after_filter_1/max(abs(after_filter_1))*max(abs(vout_ADC)),'b', 'LineWidth', 2);
    xlabel('')
    ylabel('ADC_{out}')
    
    subplot(5,2,10)
    [~, ~, ~] = plot_PSD(vout_ADC,tdsample,fsim,xlim_fft,faxis_dsample);
    hold on
    [~, ~, ~] = plot_PSD(after_filter_1,tdsample,fsim,xlim_fft,faxis_dsample);
    [~, ~, ~] = plot_PSD(filt1,tdsample,fsim,xlim_fft,faxis_dsample);
    legend('ADC','Before Matc', 'Match', 'location','southeastoutside')
  
end
toc