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
plot_yes = false;
detection = true;
linearity_yes = false;

[~,tduration,fsim,~,~,~,~,~,~,~,~,~,~,~,~,~,~,~] = parameters();

%fsample_temp = ([20/19 20/18 20/16 20/15 20/13]*1e9);
fsample_temp = 0.5*1e9;
nbit_temp = ([3]);
f1_temp = 0.8e9;
f2_temp = 0.8e9;
phase_temp_1 = 0;
phase_temp_2 = 50;
g2 =0;
g3 =0;
%% Simulation
tic
niter =1;

for j = 1:length(phase_temp_1)
    phase_1 = phase_temp_1(j);
    phase_2 = phase_temp_2(1);
    f1 = f1_temp(1);
    f2 = f2_temp(1);
    fsample = fsample_temp(1);
    Tstop = 20*tduration;
    t = (0:round(Tstop*fsim)-1)/(fsim); %time vector used for receiver simulation
    for k = 1:length(nbit_temp)
        nbit = nbit_temp(k);
        
        %% Signal flow
        [random_sq,tduration,fsim,~,amp_SET,noise_q,gain_LNA,Tn,ampmix,fmix,gain_mixer, order_filt_LPF, ffilt_LPF,gain_LPF,gain_stages,~,~,BW_noise] = parameters();
        amp_SET2 = 0;
        [y, y_no_rand, sequence1] = Square_wave(t, tduration,random_sq);
        
        [y2, ~, sequence2] = Square_wave(t, tduration,random_sq);
        sigma_mismatch = 0;
        vin = amp_SET*cos(2*pi*f1*t).*y+ amp_SET2*cos(2*pi*f2*t).*y2;
        noise_SET = noise_q*randn(1,length(t));
        v_LO_I = ampmix*cos(2*pi*fmix*t);
        v_LO_Q = ampmix*sin(2*pi*fmix*t);
        [vout_LNA, vout_LNA_nonoise, LNA_noise_out] = LNA(vin+noise_SET,vin, noise_SET, gain_LNA, Tn, BW_noise); %Input to LNA
        %I
        [vout_mix_I, vout_mix_nonoise_I, mix_noise_out_I] = mixer(vout_LNA, vout_LNA_nonoise, LNA_noise_out,v_LO_I,gain_mixer); %BPF to mixer
        [vout_LPF_I, vout_LPF_nonoise_I, LPF_noise_out_I] = LPfilter(vout_mix_I, vout_mix_nonoise_I, mix_noise_out_I,ffilt_LPF,fsim,gain_LPF, order_filt_LPF); %mixer to LPF
        [v_gainStage_I, vout_gainstage_nonoise_I, gainstage_noise_out_I] = gain_stage(vout_LPF_I, vout_LPF_nonoise_I, LPF_noise_out_I, gain_stages,g2,g3);
        [~,vout_ADC_I, vout_ADC_nonoise_I, ~] = ADC(v_gainStage_I, vout_gainstage_nonoise_I,gainstage_noise_out_I,nbit,fsample,fsim,t,sigma_mismatch); %LPF to ADC
        %Q
        [vout_mix_Q, vout_mix_nonoise_Q, mix_noise_out_Q] = mixer(vout_LNA, vout_LNA_nonoise, LNA_noise_out,v_LO_Q,gain_mixer); %BPF to mixer
        [vout_LPF_Q, vout_LPF_nonoise_Q, LPF_noise_out_Q] = LPfilter(vout_mix_Q, vout_mix_nonoise_Q, mix_noise_out_Q,ffilt_LPF,fsim,gain_LPF, order_filt_LPF); %mixer to LPF
        [v_gainStage_Q, vout_gainstage_nonoise_Q, gainstage_noise_out_Q] = gain_stage(vout_LPF_Q, vout_LPF_nonoise_Q, LPF_noise_out_Q, gain_stages,g2,g3);
        [tdsample,vout_ADC_Q, vout_ADC_nonoise_Q, ~] = ADC(v_gainStage_Q, vout_gainstage_nonoise_Q,gainstage_noise_out_Q,nbit,fsample,fsim,t,sigma_mismatch); %LPF to ADC
        
        
        
        %% Channel selection and downconversion. Here fsim = fsample
        %Ch1
        freq2_1 = f1-fmix;  %Frequency of the digital mix to downconvert the channel to 0
        f3db_1 = 10e6;   %Freq of the LPF after the mixer, before the matched filter
        [after_filter_1, before_mixer] = chan_sel(vout_ADC_I,vout_ADC_Q, freq2_1, f3db_1, tdsample, fsample,phase_1, parallel_yes);
        [after_filter_nn_1, ~] = chan_sel(downsample(vout_gainstage_nonoise_I, round(fsim/fsample)),downsample(vout_gainstage_nonoise_Q, round(fsim/fsample)), freq2_1, f3db_1, tdsample, fsample,phase_1, parallel_yes);
        %[after_filter_nn_1, ~] = chan_sel(vout_ADC_nonoise_I,vout_ADC_nonoise_Q, freq2_1, f3db_1, tdsample, fsample,phase_1, parallel_yes);

        %Ch2
        freq2_2 = f2-500e6; %Frequency of the digital mix to downconvert the channel to 0
        f3db_2 = 10e6;   %Freq of the LPF after the mixer, before the matched filter
        [after_filter_nn2, ~] = chan_sel2(vout_ADC_nonoise_I, freq2_2, f3db_2, tdsample, fsample,phase_2, parallel_yes, linearity_yes);
        [after_filter2, ~] = chan_sel2(vout_ADC_I, freq2_2, f3db_2, tdsample, fsample,phase_2, parallel_yes, linearity_yes);
        
        
        %% Detection
        %Ch1
        [errors1, filt1,t2_1, max_filt_1] = calc_BER(tdsample, tduration, y_no_rand, after_filter_1, after_filter_nn_1, sequence1, fsample, fsim, parallel_yes);
        %Ch2
        [errors2, filt2,t2_2, max_filt_2] = calc_BER2(tdsample, tduration, y_no_rand, after_filter2, after_filter_nn2, sequence2, fsample, fsim, parallel_yes, linearity_yes);
        
%         if max_filt_1 == 0 || max_filt_1<0
%             errors1 = 16;
%             disp('max_filt1 = 0')
%         end
        
        %filt_store{j,k} = filt;
        sprintf('nbit = %d; fsample = %f GHz', nbit, fsample/1e9)
        sum_errors = sum(errors1)
        BER_1(j,k) = (sum(errors1))/(16*niter)  % 9 is the number of points I check for every iteration
        if linearity_yes == true
            BER_2(j,k) = (sum(errors2))/(16*niter)  % 9 is the number of points I check for every iteration
        end
        
    end
end
%% Plots
fsim = 20e9;
xlim_fft = [-4*max(f1,f2) 4*max(f1,f2)];
L = length(t);
faxis = linspace(0,fsim,L)-fsim/2;
Ldsample = length(tdsample);
faxis_dsample = linspace(0,fsample,Ldsample)-fsample/2;
    figure(1)
    subplot(1,2,1)
    plot(tdsample,vout_ADC_I,'r')
    hold on
    plot(tdsample,vout_ADC_Q, 'g')
    plot(tdsample,real(before_mixer),'m', 'LineWidth', 2);
    plot(tdsample,real(after_filter_1)/max(abs(after_filter_1))*max(abs(vout_ADC_I)),'b', 'LineWidth', 2);
    %plot(tdsample,imag(after_filter_1)/max(abs(after_filter_1))*max(abs(vout_ADC_I)),'b--', 'LineWidth', 2);
    plot(tdsample,real(filt1)/max(abs(filt1))*max(abs(vout_ADC_I)),'k', 'LineWidth', 2);
    plot(tdsample(t2_1(:)), real(filt1(t2_1(:)))/max(abs(filt1))*max(abs(vout_ADC_I)), 'bo', 'MarkerSize', 10);
    plot([tdsample(1) tdsample(end)],[0.5*max_filt_1/max(abs(filt1))*max(vout_ADC_I) 0.5*max_filt_1/max(abs(filt1))*max(vout_ADC_I)],'r--', 'LineWidth', 2);
    plot(tdsample,real(after_filter_nn_1)/max(abs(after_filter_nn_1))*max(abs(vout_ADC_I)),'r', 'LineWidth', 2);

    xlabel('')
    ylabel('ADC_{out}')
    grid on
 legend('ADC outI','ADC outQ','Before mixer','After filter','Matched filt', 'location','southeast')
vout_ADC = vout_ADC_I-1i*vout_ADC_Q;
    subplot(1,2,2)
        [~, ~, ~] = plot_PSD(vout_ADC_I,tdsample,fsample,xlim_fft,faxis_dsample);
    hold on
        [~, ~, ~] = plot_PSD(vout_ADC_Q,tdsample,fsample,xlim_fft,faxis_dsample);
        [~, ~, ~] = plot_PSD(vout_ADC,tdsample,fsample,xlim_fft,faxis_dsample);
    [fbin, fftADC, fftADC_dBm] = plot_PSD(before_mixer,tdsample,fsample,xlim_fft,faxis_dsample);
    [~, ~, ~] = plot_PSD(after_filter_1,tdsample,fsample,xlim_fft,faxis_dsample);
    [~, ~, ~] = plot_PSD(filt1,tdsample,fsample,xlim_fft,faxis_dsample);
    grid on
    legend('ADC outI','ADC outQ','IQ combined','Before mixer','After filter','Matched filt')
   

%     figure(2)
%     subplot(1,2,1)
%        [~, ~, ~] = plot_PSD(vout_ADC,tdsample,fsample,xlim_fft,faxis_dsample);
%     hold on
%     %[fbin, fftADC, fftADC_dBm] = plot_PSD(before_mixer1,tdsample,fsample,xlim_fft,faxis_dsample);
%     [~, ~, ~] = plot_PSD(after_filter_1,tdsample,fsample,xlim_fft,faxis_dsample);
%     [~, ~, ~] = plot_PSD(filt1,tdsample,fsample,xlim_fft,faxis_dsample);
%     grid on
%     legend('ADC out','Before matched','Matched filt')
% 
% 
%     subplot(1,2,2)
%     [~, ~, ~] = plot_PSD(vout_ADC,tdsample,fsample,xlim_fft,faxis_dsample);
%     hold on
%     if linearity_yes == true
%         %[fbin, fftADC, fftADC_dBm] = plot_PSD(before_mixer2,tdsample,fsample,xlim_fft,faxis_dsample);
%         [~, ~, ~] = plot_PSD(after_filter2,tdsample,fsample,xlim_fft,faxis_dsample);
%         [~, ~, ~] = plot_PSD(filt2,tdsample,fsample,xlim_fft,faxis_dsample);
%     end
%     grid on
%     legend('ADC out','Before matched','Matched filt')


%%Plot LNA
figure(3)
subplot(4,2,1)
plot(t, vout_LNA)
xlabel('')
ylabel('LNA_{out}')

subplot(4,2,2)
[fftLNA, fftLNA_dBm] = plot_PSD(vout_LNA,t,fsim,xlim_fft,faxis);
%%Plot Mixer and LO

subplot(4,2,3)
plot(t, vout_mix_I)

xlabel('')
ylabel('Mixer_{out}')

subplot(4,2,4)
[fbin, fftMix, fftMix_dBm] = plot_PSD(vout_mix_I,t,fsim,xlim_fft,faxis);

%%Plot LPF
subplot(4,2,5)
plot(t,v_gainStage_I)
xlabel('')
ylabel('LPF_{out}')
ylabel('GainBB_{out}')

subplot(4,2,6)
[~, fftLPF, fftLPF_dBm] = plot_PSD(vout_LPF_I,t,fsim,xlim_fft,faxis);
%%Plot ADC
%faxis_dsample = downsample(faxis, round(fsim/fsample));
Ldsample = length(tdsample);
faxis_dsample = linspace(0,fsample,Ldsample)-fsample/2;

subplot(4,2,7)
plot(tdsample,vout_ADC_I)
hold on
plot(tdsample,real(filt1)/max(abs(real(filt1)))*max(abs(vout_ADC_I)),'k', 'LineWidth', 2);
plot(tdsample(t2_1), real(filt1(t2_1))/max(abs(real(filt1)))*max(abs(vout_ADC_I)), 'bo', 'MarkerSize', 10);
%plot(tdsample(2*t2), filt(2*t2)/max(filt)*max(vout_ADC), 'ko', 'MarkerSize', 10);
% plot(t,before_mixer,'m', 'LineWidth', 2);
plot(tdsample,abs(after_filter_1)/max(abs(after_filter_1))*max(abs(vout_ADC_I)),'b', 'LineWidth', 2);
xlabel('')
ylabel('ADC_{out}')

subplot(4,2,8)
[~, ~, ~] = plot_PSD(vout_ADC_I,tdsample,fsim,xlim_fft,faxis_dsample);
hold on
[~, ~, ~] = plot_PSD(after_filter_1,tdsample,fsim,xlim_fft,faxis_dsample);
[~, ~, ~] = plot_PSD(filt1,tdsample,fsim,xlim_fft,faxis_dsample);
legend('ADC','Before Matc', 'Match', 'location','southeastoutside')

toc