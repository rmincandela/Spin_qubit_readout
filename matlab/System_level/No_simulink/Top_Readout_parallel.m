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

[~,tduration,fsim,~,~,~,~,~,~,~,~,~,~,~,~,~,~,~,~,~] = parameters();

%fsample_temp = ([20/19 20/18 20/16 20/15 20/13]*1e9);
fsample_temp = 20/18*1e9;
nbit_temp = ([1:10 100]);
f1_temp = 0.7e9;
f2_temp = 0.71e9;
phase_temp_1 = 50;
phase_temp_2 = 50;
g2 =190e2;
g3 = 2e8;
%% Simulation
tic
niter =1e4;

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
        parfor (i = 1:niter)
            
            [tdsample{i}, vout_ADC{i}, vout_ADC_nonoise{i}, y_no_rand{i}, sequence1{i}, sequence2{i}] = signal_flow(parallel_yes, t, fsample, nbit, f1, f2, g2, g3, linearity_yes);
            %% Channel selection and downconversion. Here fsim = fsample
            %Ch1
            freq2_1 = f1-500e6;  %Frequency of the digital mix to downconvert the channel to 0
            f3db_1 = 10e6;   %Freq of the LPF after the mixer, before the matched filter
            [after_filter_1{i}, ~] = chan_sel(vout_ADC{i}, freq2_1, f3db_1, tdsample{i}, fsample,phase_1, parallel_yes);
            [after_filter_nn_1{i}, ~] = chan_sel(vout_ADC_nonoise{i}, freq2_1, f3db_1, tdsample{i}, fsample,phase_1, parallel_yes);
            
            %Ch2
            freq2_2 = f2-500e6;  %Frequency of the digital mix to downconvert the channel to 0
            f3db_2 = 10e6;   %Freq of the LPF after the mixer, before the matched filter
            [after_filter_nn2{i}, ~] = chan_sel2(vout_ADC_nonoise{i}, freq2_2, f3db_2, tdsample{i}, fsample,phase_2, parallel_yes, linearity_yes);
            [after_filter2{i}, ~] = chan_sel2(vout_ADC{i}, freq2_2, f3db_2, tdsample{i}, fsample,phase_2, parallel_yes, linearity_yes);
            
            
            %% Detection
            %Ch1
            [errors1(i), filt1{i},t2_1(:,i), max_filt_1(i)] = calc_BER(tdsample{i}, tduration, y_no_rand{i}, after_filter_1{i}, after_filter_nn_1{i},sequence1{i}, fsample, fsim, parallel_yes);
            %Ch2
            [errors2(i), filt2{i},t2_2(:,i), max_filt_2(i)] = calc_BER2(tdsample{i}, tduration, y_no_rand{i}, after_filter2{i}, after_filter_nn2{i},sequence2{i}, fsample, fsim, parallel_yes, linearity_yes);
            
            if max_filt_1(i) == 0 || max_filt_1(i)<0
                errors1(i) = 18;
                disp('max_filt1 = 0')
            end
            
        end
        %filt_store{j,k} = filt;
        sprintf('nbit = %d; fsample = %f GHz', nbit, fsample/1e9)
        sum(errors1)
        BER_1(j,k) = (sum(errors1))/(18*niter)  % 9 is the number of points I check for every iteration
        if linearity_yes == true
            BER_2(j,k) = (sum(errors2))/(18*niter)  % 9 is the number of points I check for every iteration
        end
        if plot_yes == false
            clear after_filter_1 after_filter_nn_1 filt1 t2_1 tdsample vout_ADC vout_ADC_nonoise y_no_rand
            clear after_filter2 after_filter_nn2 filt2 t2_2 sequence1 sequence2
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
    
    tdsample = cell2mat(tdsample{1});
    vout_ADC = cell2mat(vout_ADC{1});
    after_filter_1 = cell2mat(after_filter_1{1});
    
    Ldsample = length(tdsample);
    %[amp_SET,noise_q,gain_LNA,Tn,ampmix,fmix,gain_mixer,order_filt,ffilt,gain_LPF,gain_stages,nbit,fsample] = parameters(fsim,f0);
    
    faxis_dsample = linspace(0,fsample,Ldsample)-fsample/2;
    figure(1)
    subplot(1,2,1)
    plot(tdsample,vout_ADC)
    hold on
    plot(tdsample,filt1/max(abs(filt1))*max(abs(vout_ADC)),'k', 'LineWidth', 2);
    plot([tdsample(1) tdsample(end)], [max_filt_1/2/max(abs(filt1))*max(abs(vout_ADC)) max_filt_1/2/max(abs(filt1))*max(abs(vout_ADC))],'r--', 'Linewidth', 2);
   % plot(tdsample,after_filter_1/max(abs(after_filter_1))*max(abs(vout_ADC)),'b', 'LineWidth', 2);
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
    if linearity_yes == true
        after_filter2 = cell2mat(after_filter2{1});
        filt2 = cell2mat(filt2{1});
        
        plot(tdsample,filt2/max(abs(filt2))*max(abs(vout_ADC)),'k', 'LineWidth', 2);
        plot(tdsample,after_filter2/max(abs(after_filter2))*max(abs(vout_ADC)),'b', 'LineWidth', 2);
        plot(tdsample(t2_2(:,1)), filt2(t2_2(:,1))/max(abs(filt2))*max(abs(vout_ADC)), 'bo', 'MarkerSize', 10);
        %plot([tdsample(1) tdsample(end)],[0.5/max(filt)*max(vout_ADC) 0.5/max(filt)*max(vout_ADC)],'r--', 'LineWidth', 2);
        % plot(t,before_mixer,'m', 'LineWidth', 2);
    end
    xlabel('')
    ylabel('ADC_{out}')
    grid on
    
    legend('ADC out', 'Matched Filt','before matched')
    
    figure(2)
    subplot(1,2,1)
    [fbin, fftADC, fftADC_dBm] = plot_PSD(vout_ADC,tdsample,fsample,xlim_fft,faxis_dsample);
    hold on
    %[fbin, fftADC, fftADC_dBm] = plot_PSD(before_mixer1,tdsample,fsample,xlim_fft,faxis_dsample);
    [fbin, fftADC, fftADC_dBm] = plot_PSD(after_filter_1,tdsample,fsample,xlim_fft,faxis_dsample);
    [fbin, fftADC, fftADC_dBm] = plot_PSD(filt1,tdsample,fsample,xlim_fft,faxis_dsample);
    grid on
    legend('ADC out','Before matched','Matched filt')
    
    
    subplot(1,2,2)
    [fbin, fftADC, fftADC_dBm] = plot_PSD(vout_ADC,tdsample,fsample,xlim_fft,faxis_dsample);
    hold on
    if linearity_yes == true
        %[fbin, fftADC, fftADC_dBm] = plot_PSD(before_mixer2,tdsample,fsample,xlim_fft,faxis_dsample);
        [fbin, fftADC, fftADC_dBm] = plot_PSD(after_filter2,tdsample,fsample,xlim_fft,faxis_dsample);
        [fbin, fftADC, fftADC_dBm] = plot_PSD(filt2,tdsample,fsample,xlim_fft,faxis_dsample);
    end
    grid on
    legend('ADC out','Before matched','Matched filt')
    
  
end
toc