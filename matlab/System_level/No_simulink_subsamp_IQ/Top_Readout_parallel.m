%% Simulator settings
clear all; clc; close all;
%%
setenv('TMP', '<WORK_DIR>')
temp_folder = tempdir;

if strcmp(temp_folder, '<WORK_DIR>/') == 0
    error('Set the TMP folder to your working directory (<WORK_DIR>)')
end
%%
parallel_yes = true;
plot_yes = false;
detection = true;
linearity_yes = false;

[~,tduration,fsim,~,~,~,~,~,~,fmix,~,~,~,~,~,~,~,~] = parameters();

%fsample_temp = ([20/19 20/18 20/16 20/15 20/13]*1e9)/2;
fsample_temp = 10/10*1e9;
nbit_temp = 1:10;
%sigma_mismatch_temp = [1 10 100 1000]*1e-5;
sigma_mismatch_temp = 0;
f1_temp = 0.8e9;
f2_temp = 0.71e9;
phase_temp_1 = 0;
phase_temp_2 = 50;
g2 =0;
g3 =0;
%% Simulation
tic
niter =0.5e4;

for j = 1:length(fsample_temp)
    phase_1 = phase_temp_1(1);
    phase_2 = phase_temp_2(1);
    f1 = f1_temp(1);
    f2 = f2_temp(1);
    fsample = fsample_temp(j);
    Tstop = 20*tduration;
    t = (0:round(Tstop*fsim)-1)/(fsim); %time vector used for receiver simulation
    for k = 1:length(nbit_temp)
        sigma_mismatch = sigma_mismatch_temp(1);
        nbit = nbit_temp(k);
        parfor (i = 1:niter)
            
            [tdsample{i}, vout_ADC_I{i}, vout_ADC_nonoise_I{i}, vout_ADC_Q{i}, vout_ADC_nonoise_Q{i}, y_no_rand{i}, sequence1{i}, sequence2{i}] = signal_flow(parallel_yes, t, fsample, nbit, f1, f2, g2, g3, sigma_mismatch,linearity_yes);
            %% Channel selection and downconversion. Here fsim = fsample
            %Ch1
            freq2_1 = f1-fmix;  %Frequency of the digital mix to downconvert the channel to 0
            f3db_1 = 10e6;   %Freq of the LPF after the mixer, before the matched filter
            [after_filter_1{i}, before_mixer{i}] = chan_sel(vout_ADC_I{i},vout_ADC_Q{i}, freq2_1, f3db_1, tdsample{i}, fsample,phase_1, parallel_yes);
            [after_filter_nn_1{i}, ~] = chan_sel(vout_ADC_nonoise_I{i},vout_ADC_nonoise_Q{i}, freq2_1, f3db_1, tdsample{i}, fsample,phase_1, parallel_yes);
             %[after_filter_nn_1{i}, ~] = chan_sel(downsample(vout_gainstage_nonoise_I{i}, round(fsim/fsample)),downsample(vout_gainstage_nonoise_Q{i}, round(fsim/fsample)), freq2_1, f3db_1, tdsample{i}, fsample,phase_1, parallel_yes);

            %Ch2
            freq2_2 = f2-500e6;  %Frequency of the digital mix to downconvert the channel to 0
            f3db_2 = 10e6;   %Freq of the LPF after the mixer, before the matched filter
            [after_filter_nn2{i}, ~] = chan_sel2(vout_ADC_nonoise_I{i}, freq2_2, f3db_2, tdsample{i}, fsample,phase_2, parallel_yes, linearity_yes);
            [after_filter2{i}, ~] = chan_sel2(vout_ADC_I{i}, freq2_2, f3db_2, tdsample{i}, fsample,phase_2, parallel_yes, linearity_yes);
            
            
            %% Detection
            %Ch1
            [errors1(i), filt1{i},t2_1(:,i), max_filt_1(i)] = calc_BER(tdsample{i}, tduration, y_no_rand{i}, after_filter_1{i}, after_filter_nn_1{i},sequence1{i}, fsample, fsim, parallel_yes);
            %Ch2
            [errors2(i), filt2{i},t2_2(:,i), max_filt_2(i)] = calc_BER2(tdsample{i}, tduration, y_no_rand{i}, after_filter2{i}, after_filter_nn2{i},sequence2{i}, fsample, fsim, parallel_yes, linearity_yes);
            
%             if max_filt_1(i) == 0 || max_filt_1(i)<0
%                 errors1(i) = 16;
%                 disp('max_filt1 = 0')
%             end
            
        end
        %filt_store{j,k} = filt;
        sprintf('nbit = %d; fsample = %f GHz', nbit, fsample/1e9)
        sum(errors1)
        BER_1(j,k) = (sum(errors1))/(16*niter)  % 9 is the number of points I check for every iteration
        if linearity_yes == true
            BER_2(j,k) = (sum(errors2))/(16*niter)  % 9 is the number of points I check for every iteration
        end
        if plot_yes == false
            clear after_filter_1 after_filter_nn_1 filt1 t2_1 tdsample vout_ADC_I vout_ADC_Q vout_ADC_nonoise_I vout_ADC_nonoise_Q y_no_rand
            clear after_filter2 after_filter_nn2 filt2 t2_2 sequence1 sequence2 before_mixer
        end
    end
end
%% Plots
if plot_yes == true
    fsim = 20e9;
    xlim_fft = [-4*max(f1,f2) 4*max(f1,f2)];
    L = length(t);
    faxis = linspace(0,fsim,L)-fsim/2;
    filt1 = cell2mat(filt1{1});
    before_mixer = cell2mat(before_mixer{1});
    tdsample = cell2mat(tdsample{1});
    vout_ADC_I = cell2mat(vout_ADC_I{1});
    vout_ADC_Q = cell2mat(vout_ADC_Q{1});
    after_filter_1 = cell2mat(after_filter_1{1});
    
    Ldsample = length(tdsample);
faxis_dsample = linspace(0,fsample,Ldsample)-fsample/2;
    figure(1)
    subplot(1,2,1)
    plot(tdsample,vout_ADC_I,'r')
    hold on
    plot(tdsample,vout_ADC_Q, 'g')
    plot(tdsample,real(before_mixer),'m', 'LineWidth', 2);
    plot(tdsample,real(after_filter_1)/max(abs(after_filter_1))*max(abs(vout_ADC_I)),'b', 'LineWidth', 2);
    plot(tdsample,imag(after_filter_1)/max(abs(after_filter_1))*max(abs(vout_ADC_I)),'b--', 'LineWidth', 2);
    plot(tdsample,real(filt1)/max(abs(filt1))*max(abs(vout_ADC_I)),'k', 'LineWidth', 2);
    plot(tdsample(t2_1(:)), real(filt1(t2_1(:)))/max(abs(filt1))*max(abs(vout_ADC_I)), 'bo', 'MarkerSize', 10);
    plot([tdsample(1) tdsample(end)],[0.5*max_filt_1/max(abs(filt1))*max(vout_ADC_I) 0.5*max_filt_1/max(abs(filt1))*max(vout_ADC_I)],'r--', 'LineWidth', 2);



    xlabel('')
    ylabel('ADC_{out}')
    grid on
 legend('ADC outI','ADC outQ','Before mixer','After filter','Matched filt', 'location', 'southwest')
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
   
    
    
    
    
    
%     Ldsample = length(tdsample);
%     %[amp_SET,noise_q,gain_LNA,Tn,ampmix,fmix,gain_mixer,order_filt,ffilt,gain_LPF,gain_stages,nbit,fsample] = parameters(fsim,f0);
%     
%     faxis_dsample = linspace(0,fsample,Ldsample)-fsample/2;
%     figure(1)
%     subplot(1,2,1)
%     plot(tdsample,vout_ADC)
%     hold on
%     plot(tdsample,filt1/max(abs(filt1))*max(abs(vout_ADC)),'k', 'LineWidth', 2);
%     plot([tdsample(1) tdsample(end)], [max_filt_1/2/max(abs(filt1))*max(abs(vout_ADC)) max_filt_1/2/max(abs(filt1))*max(abs(vout_ADC))],'r--', 'Linewidth', 2);
%     plot(tdsample,after_filter_1/max(abs(after_filter_1))*max(abs(vout_ADC)),'b', 'LineWidth', 2);
%     plot(tdsample(t2_1(:,1)), filt1(t2_1(:,1))/max(abs(filt1))*max(abs(vout_ADC)), 'bo', 'MarkerSize', 10);
%     %plot([tdsample(1) tdsample(end)],[0.5/max(filt)*max(vout_ADC) 0.5/max(filt)*max(vout_ADC)],'r--', 'LineWidth', 2);
%     plot(tdsample,before_mixer,'m', 'LineWidth', 2);
%     
%     xlabel('')
%     ylabel('ADC_{out}')
%     grid on
%     
%    % legend('ADC out', 'Matched Filt','before matched')
%     
%     subplot(1,2,2)
%     plot(tdsample,vout_ADC)
%     hold on
%     if linearity_yes == true
%         after_filter2 = cell2mat(after_filter2{1});
%         filt2 = cell2mat(filt2{1});
%         
%         plot(tdsample,filt2/max(abs(filt2))*max(abs(vout_ADC)),'k', 'LineWidth', 2);
%         plot(tdsample,after_filter2/max(abs(after_filter2))*max(abs(vout_ADC)),'b', 'LineWidth', 2);
%         plot(tdsample(t2_2(:,1)), filt2(t2_2(:,1))/max(abs(filt2))*max(abs(vout_ADC)), 'bo', 'MarkerSize', 10);
%         %plot([tdsample(1) tdsample(end)],[0.5/max(filt)*max(vout_ADC) 0.5/max(filt)*max(vout_ADC)],'r--', 'LineWidth', 2);
%         % plot(t,before_mixer,'m', 'LineWidth', 2);
%     end
%     xlabel('')
%     ylabel('ADC_{out}')
%     grid on
%     
%     legend('ADC out', 'Matched Filt','before matched')
%     
%     figure(2)
%     subplot(1,2,1)
%     [fbin, fftADC, fftADC_dBm] = plot_PSD(vout_ADC,tdsample,fsample,xlim_fft,faxis_dsample);
%     hold on
%     %[fbin, fftADC, fftADC_dBm] = plot_PSD(before_mixer1,tdsample,fsample,xlim_fft,faxis_dsample);
%     [fbin, fftADC, fftADC_dBm] = plot_PSD(after_filter_1,tdsample,fsample,xlim_fft,faxis_dsample);
%     [fbin, fftADC, fftADC_dBm] = plot_PSD(filt1,tdsample,fsample,xlim_fft,faxis_dsample);
%     grid on
%     legend('ADC out','Before matched','Matched filt')
%     
%     
%     subplot(1,2,2)
%     [fbin, fftADC, fftADC_dBm] = plot_PSD(vout_ADC,tdsample,fsample,xlim_fft,faxis_dsample);
%     hold on
%     if linearity_yes == true
%         %[fbin, fftADC, fftADC_dBm] = plot_PSD(before_mixer2,tdsample,fsample,xlim_fft,faxis_dsample);
%         [fbin, fftADC, fftADC_dBm] = plot_PSD(after_filter2,tdsample,fsample,xlim_fft,faxis_dsample);
%         [fbin, fftADC, fftADC_dBm] = plot_PSD(filt2,tdsample,fsample,xlim_fft,faxis_dsample);
%     end
%     grid on
%     legend('ADC out','Before matched','Matched filt')
    
  
end
toc