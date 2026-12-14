clear all; clc; close all;
% for kk = 1:10
% clearvars -except kk; clc; close all;
%**************************************************************************
% Things to change
%**************************************************************************

setenv('TMP', '<WORK_DIR>')
temp_folder = tempdir;

if strcmp(temp_folder, '<WORK_DIR>/') == 0
    error('Set the TMP folder to your working directory (<WORK_DIR>)')
end
load_system('Readout_spin_NO_Mixer');
%a = 1
%parpool(10);
%SET
signal_dBm = -125;  %-125                          %[dBm]
noise_dBmHz = -201;     % -201

%Single sin
random_sq = false;
amp = sqrt((10^(signal_dBm/10)*1e-3)*100);   %[Vpeak]
%amp = amp*25;
%amp = 1;
f = 1e9;
phase = 0;

%Multiple sin
Nch = 20;
fstart = 500e6;
spacing = 100e6;



%Input Signal
switch1 = 1;        %if 1 it passes the single sin, if -1 multiple sin

if switch1==1
    fs = f*10;
else
    fs = (fstart+spacing*Nch)*50;
end

Sample_time = 1/fs;    %This is both in the random number gen for the noise and in the input sinusoid

%Noise SET
BW_noise = fs;
noise_q = (sqrt((10^(noise_dBmHz/10)*1e-3)*50))*sqrt(BW_noise/2);%*sqrt(fs/BW_noise))^1; %[Vrms]
noise_q = noise_q^2;
noise_q = 0;




%Square wave
tduration = 10e-6; %duration of pulse


%Filter for noise
Inp_n = 1;                                       %Order Filter
if switch1 == 1
    Inp_ffilt = [400e6 1.1e9];                                %Cutoff frequency
else
    Inp_ffilt = [fstart-10e6 fstart+spacing*Nch+10e6];                                %Cutoff frequency
end

%LNA
G_dB = 60;          %Gain in dB
G1 = 10^(G_dB/20);         %Gain
Tn = 0;                 %noise temperature of LNA
Nres = 2*1.38e-23*50*290;   %Resistor noise
linearity_yes = false;
noise_yes = true;


%Mixer
amp2 = 1;
f2 = f/2;
phase_I = 0;

%Filter
n = 2;                                       %Order Filter
ffilt = 500e6;                                %Cutoff frequency

%Gain Baseband
G1_bb_dB = 40;
%noise_bb = 1;      %[V^2]   %Input noise of baseband gain
linearity_bb_yes = false;
noise_bb_yes = false;


%Limiter (Input range of ADC 0 - 1 V)
UpLim = 0.5;
LowLim = -0.5;

%ADC
nbit = 500;
fsample = 1.1e9;



%**************************************************************************
tic
niter = 1000;
if niter == 1
    plot_yes = true;
else
    plot_yes = false;
end
Tmax = 5*tduration;
%plot_yes = true;
flag = 0;
for fsample = 2e9:-0.2e9:1e9
    filename = strcat('10us_nbit_7_10_Tn_1_fsample_', num2str(fsample/1e8));
    m = 1;
    
    for nbit = 7:10
        flag = 0;
        %% Core
        %**************************************************************************
        %Single sinusoid
        omega = 2*pi*f;
        t = 0:1/fs:Tmax;
        [y, y_no_rand] = Square_wave(t, tduration,random_sq);
        % y = zeros(1,length(t));
        Sin1 = timeseries(amp*sin(omega*t+phase).*y,t);
        
        %Multiple sinusoids
        SumSin = makeSinusoidsSimul(amp, Nch, fstart, spacing, t, y);
        Sample_time3 = Sample_time;
        
        
        %Filter for noise SET. This emulates the matching network
        [zb2,pb2,kb2] = butter(Inp_n,2*pi*Inp_ffilt,'s');
        [bb2,ab2] = zp2tf(zb2,pb2,kb2);
        Inp_numerator_Filt = bb2; %%bb
        Inp_denominator_Filt = ab2; %%ab
        
        %LNA
        G1 = 10^(G_dB/20);         %Gain
        
        if linearity_yes == true
            G2 = 0;
            G3 = 0;
        else
            G2 = 0;
            G3 = 0;
        end
        if noise_yes == 1
            noise_LNA_out = Tn/290*Nres*BW_noise*G1^2;    %[V^2]
        else
            noise_LNA_out = 0;
        end
        
        %DownConversion
        
        
        %Filter
        [zb,pb,kb] = butter(n,2*pi*ffilt,'s');
        [bb,ab] = zp2tf(zb,pb,kb);
        numerator_Filt = bb; %%bb
        denominator_Filt = ab; %%ab
        
        
        %Gain baseband
        G1_bb = 10^(G1_bb_dB/20);         %Gain
        seed_bb = randi(1e6);
        if linearity_bb_yes == true
            G2_bb = 0;
            G3_bb = 0;
        else
            G2_bb = 0;
            G3_bb = 0;
        end
        if noise_bb_yes == true
            noise_power_bb = noise_bb*G1_bb^2;    %[V^2]
        else
            noise_power_bb = 0;
        end
        
        %ADC
        dsample = round(fs/fsample);
        quant_interval = (UpLim-LowLim)/2^nbit;
        omega2 = 2*pi*f2;
        Sample_time2 = Sample_time;
        
        %Decimation
        alpha = Tmax/(2*tduration);
        alpha = 1;
        dsample2 = dsample*alpha;
        dsample2 = 1;
        %**************************************************************************
        %% Simulator options
        %load_system('Readout_spin_NO_Mixer');
        if flag == 0
            %% Simulator options
            noise_q = 0;
            Tn = 0;
            noise_LNA_out = Tn/290*Nres*BW_noise*G1^2;    %[V^2]
            seed_LNALNA = 1;
            seed_LNA = 1;
            clear ADC_out_I
            set_param('Readout_spin_NO_Mixer', 'StopTime', num2str(Tmax))
            options = simset('SrcWorkspace','current', 'Solver', 'ode45');
            sim('Readout_spin_NO_Mixer',[],options);
            
            freq2 = f2;
            f3db = 15e6;
            gain = 1;
            before_mixer = LPfilter(ADC_out_I, [495e6 505e6], fs, gain, 2);
            after_mixer = before_mixer.*sin(2*pi*freq2*t' - 0/180*pi);
            after_filter = LPfilter(after_mixer,f3db,fs,gain, 2);
            
            
            %% Detection
            %Make template
            [c, index] = min(abs(t - tduration));
            [c, index2] = min(abs(t - 2*tduration));
            t1 = index;
            t2 = index2;
            dsample = 1;
            %template = downsample((amp*y_no_rand(t1:t2)*G1*G1_bb/4/2), dsample);
            
            amp_templ = max(after_filter);  %This is the amplitude of the pulse 'after_filter'
            %template = (amp2*y_no_rand(t1:t2));
            template = downsample((amp_templ*y_no_rand(t1:t2)), dsample);
            
            %Matched filter
            b = conj(flipud(template));
            %b = downsample(b, dsample);
            Demux_dsample = downsample(after_filter, dsample);
            filt = filter(b,1,Demux_dsample);
            filt_dsample = downsample(filt, dsample2);
            
            
            % Set a detection threshold
            
            %thresh = 0.4743/dsample; %iThis changes based on the sample frequency because i am downsampling template.
            t_dsample = downsample(t, dsample);
            t_dsample2 = downsample(t_dsample, dsample2);
            [c, index3] = min(abs(t_dsample2 - t(index2)));
            t2_dsample = index3;
            
            peak_1 = filt_dsample(t2_dsample,1)
            thresh = peak_1/2
            flag = 1;
        end
        if flag == 1
            noise_q = (sqrt((10^(noise_dBmHz/10)*1e-3)*50))*sqrt(BW_noise/2);%*sqrt(fs/BW_noise))^1; %[Vrms]
            noise_q = noise_q^2;
            seed_LNALNA= randi(1e6, 1, niter);
            
            Tn = 1;
            noise_LNA_out = Tn/290*Nres*BW_noise*G1^2;    %[V^2]
            seed_LNA= randi(1e6, 1, niter);
            set_param('Readout_spin_NO_Mixer', 'StopTime', num2str(Tmax))
            options = simset('SrcWorkspace','base', 'Solver', 'ode45','ReturnWorkspaceOutputs', 'on');
            
            parfor (i = 1:niter)
                %Inp signal
                assignin('base', 'Sin1', Sin1);
                assignin('base', 'switch1', switch1);
                assignin('base', 'SumSin', SumSin);
                assignin('base', 'noise_q', noise_q);
                assignin('base', 'seed_LNALNA', seed_LNALNA(i));
                assignin('base', 'Inp_numerator_Filt', Inp_numerator_Filt);
                assignin('base', 'Inp_denominator_Filt', Inp_denominator_Filt);
                %LNA
                assignin('base', 'G1', G1);
                assignin('base', 'G2', G2);
                assignin('base', 'G3', G3);
                assignin('base', 'noise_LNA_out', noise_LNA_out);
                assignin('base', 'seed_LNA', seed_LNA(i));
                %Mixer
                assignin('base', 'amp2', amp2);
                assignin('base', 'omega2', omega2);
                assignin('base', 'phase_I', phase_I);
                %LPF
                assignin('base', 'numerator_Filt', numerator_Filt);
                assignin('base', 'denominator_Filt', denominator_Filt);
                %GainBB
                assignin('base', 'G1_bb', G1_bb);
                assignin('base', 'G2_bb', G2_bb);
                assignin('base', 'G3_bb', G3_bb);
                assignin('base', 'seed_bb', seed_bb);
                
                assignin('base', 'noise_power_bb', noise_power_bb);
                %Limiter
                assignin('base', 'UpLim', UpLim);
                assignin('base', 'LowLim', LowLim);
                %ADC
                assignin('base', 'quant_interval', quant_interval);
                assignin('base', 'dsample', dsample);
                %Others
                assignin('base', 'Sample_time3', Sample_time3);
                assignin('base', 'Sample_time', Sample_time);
                assignin('base', 'Sample_time2', Sample_time2);
                
                out{i} = sim('Readout_spin_NO_Mixer',[],options);
            end
        end
        %% Demultiplexing of the many channels
        
        for i = 1:niter
            ADC_out_I = out{i}.ADC_out_I;
            tout = out{i}.tout;
            freq2 = f2;
            f3db = 15e6;
            gain = 1;
            %n = 2;
            before_mixer = LPfilter(ADC_out_I, [495e6 505e6], fs, gain, 2);
            %before_mixer = ADC_out_I;
            after_mixer = before_mixer.*sin(2*pi*freq2*t' - 0/180*pi);
            after_filter = LPfilter(after_mixer,f3db,fs,gain, 2);
            %after_filter = after_mixer;
            %t = tout;
            %         after_mixer = ADC_out_I.*sin(2*pi*freq2*t');
            %         after_filter = LPfilter(after_mixer,f3db,fs,1, n);
            
            %% Detection
            %Make template
            [c, index] = min(abs(t - tduration));
            [c, index2] = min(abs(t - 2*tduration));
            t1 = index;
            t2 = index2;
            dsample = 1;
            %template = downsample((amp*y_no_rand(t1:t2)*G1*G1_bb/4/2), dsample);
            
            %amp_templ = 3.08e-3;  %This is the amplitude of the pulse 'after_filter'
            %template = (amp2*y_no_rand(t1:t2));
            template = downsample((amp_templ*y_no_rand(t1:t2)), dsample);
            
            %Matched filter
            b = conj(flipud(template));
            %b = downsample(b, dsample);
            Demux_dsample = downsample(after_filter, dsample);
            filt = filter(b,1,Demux_dsample);
            filt_dsample = downsample(filt, dsample2);
            
            
            % Set a detection threshold
            %thresh = 0.5*dot(template,template);
            %thresh = 0.4743/dsample; %iThis changes based on the sample frequency because i am downsampling template.
            t_dsample = downsample(t, dsample);
            t_dsample2 = downsample(t_dsample, dsample2);
            [c, index3] = min(abs(t_dsample2 - t(index2)));
            t2_dsample = index3;
            %t2_dsample = find(t_dsample2 == t(index2));
            peak(m,i) = filt_dsample(t2_dsample,1);
            peak2(m,i) = filt_dsample(2*t2_dsample,1);
            matches(m,i) = peak(m,i)>thresh;
            matches2(m,i) = peak2(m,i)>thresh;
            %[m i Tn nbit]
            
            %% FFT
            %**************************************************************************
            if plot_yes == true
                t = tout;
                L = length(t);
                freq = linspace(0,fs,L)-fs/2;
                
                %             fft_input_sig = abs(fft(Input_sig)/L);
                %             fft_lna = abs(fft(LNA_out)/L);
                %             fft_gain_bb = abs(fft(Gain_bb_out_I)/L);
                fft_adc = abs(fft(ADC_out_I)/L);
                %             fft_down_conv = abs(fft(Down_conv)/L);
                fft_filter = abs(fft(filt)/L);
                
                % dB
                %             fft_input_sig = 20*log10(fftshift(fft_input_sig));
                %             fft_lna = 20*log10(fftshift(fft_lna));
                %             fft_gain_bb = 20*log10(fftshift(fft_gain_bb));
                fft_adc = 20*log10(fftshift(fft_adc));
                %             fft_down_conv = 20*log10(fftshift(fft_down_conv));
                fft_filter = 20*log10(fftshift(fft_filter));
                
                
                %**************************************************************************
                %% Plot
                %**************************************************************************
                xlim_t = [0 t(end)];
                % xlim_fft = [-fs/2 fs/2];
                xlim_fft = [-4*f 4*f];
                
                %             subplot(5,2,1)
                %             plot(t,Input_sig,'r', 'LineWidth', 2);
                %             title('')
                %             xlabel('')
                %             ylabel('Input signal')
                %             grid on;
                %             hold on
                %             xlim(xlim_t)
                %
                %             subplot(5,2,2)
                %             plot(freq, fft_input_sig,'r', 'LineWidth', 2);
                %             title('')
                %             xlabel('')
                %             grid on;
                %             hold on
                %             xlim(xlim_fft)
                %
                %             subplot(5,2,3)
                %             plot(t,LNA_out,'b', 'LineWidth', 2);
                %             % set(findall(gcf, 'Type', 'text'),'Visible','off')
                %             title('')
                %             xlabel('')
                %             ylabel('LNA_{out}')
                %             grid on;
                %             xlim(xlim_t)
                %
                %             subplot(5,2,4)
                %             plot(freq, fft_lna,'b', 'LineWidth', 2);
                %             title('')
                %             xlabel('')
                %             grid on;
                %             hold on
                %             %plot([freq(1) freq(end)], [-44 -44],'r', 'LineWidth', 2)
                %             xlim(xlim_fft)
                %
                %             subplot(5,2,5)
                %             plot(t,Down_conv,'k', 'LineWidth', 2);
                %             title('')
                %             ylabel('Mixer_{out}')
                %             grid on;
                %             hold on
                %             xlim(xlim_t)
                %
                %
                %
                %             subplot(5,2,6)
                %             plot(freq, fft_down_conv,'k', 'LineWidth', 2);
                %             title('')
                %             xlabel('Frequency [Hz]')
                %             grid on;
                %             hold on
                %
                %
                %             xlim(xlim_fft)
                %
                %             subplot(5,2,7)
                %             plot(t,Gain_bb_out_I,'b', 'LineWidth', 2);
                %             title('')
                %             xlabel('')
                %             ylabel('GainBB_{out}')
                %             grid on;
                %             hold on
                %             % plot([t(1) t(end)],[0.5 0.5],'r', 'LineWidth', 2);
                %             xlim(xlim_t)
                %
                %             subplot(5,2,8)
                %             plot(freq, fft_gain_bb,'b', 'LineWidth', 2);
                %             title('')
                %             xlabel('')
                %             grid on;
                %             xlim(xlim_fft)
                %
                figure(m)
                %subplot(5,2,9)
                xlim_t = [0 t(end)];
                plot(t,ADC_out_I,'r', 'LineWidth', 2);
                title('')
                ylabel('ADC_{out}')
                grid on;
                hold on
                plot(t,before_mixer,'m', 'LineWidth', 2);
                plot(t,after_filter,'b', 'LineWidth', 2);
                %plot(downsample(t, round(fs/fsample)),downsample(ADC_out_I, round(fs/fsample)),'ko', 'LineWidth', 2);
                %plot(t, y, 'b--', 'LineWidth', 2);
                %plot(downsample(t, round(fs/fsample)),downsample(y, round(fs/fsample)),'bo', 'LineWidth', 2, 'MarkerSize', 20);
                xlim(xlim_t)
                plot(t_dsample,filt/max(filt)*max(ADC_out_I),'k', 'LineWidth', 2);
                %plot([t(1) t(end)], [thresh thresh]/max(filt)*max(ADC_out_I), 'b--', 'LineWidth', 3);
                plot(t_dsample2(t2_dsample), filt_dsample(t2_dsample)/max(filt)*max(ADC_out_I), 'bo', 'MarkerSize', 10);
                plot(t_dsample2(2*t2_dsample), filt_dsample(2*t2_dsample)/max(filt)*max(ADC_out_I), 'ko', 'MarkerSize', 10);
                %plot(t_dsample, filt_dsample, 'b-');
                
                % figure(2)
                %             plot(freq, fft_adc,'r', 'LineWidth', 2);
                %             title('')
                %             xlabel('Frequency [Hz]')
                %             grid on;
                %             hold on
                %             xlim(xlim_fft)
                %             plot(downsample(freq, dsample), fft_filter,'k', 'LineWidth', 2);
                %             plot(freq, 20*log10(fftshift(abs(fft(after_filter)/length(after_mixer)))),'b', 'LineWidth', 2);
                %             plot(freq, 20*log10(fftshift(abs(fft(before_mixer)/length(after_mixer)))),'m', 'LineWidth', 2);
                
                
                % Format figure
                figure(1)
                fig = gcf;
                set(findall(gca,'Type','Line'), 'LineWidth', 2)
                set(findall(gca,'Type','text'), 'FontWeight', 'bold')
                set(findall(gcf,'Type','Line'),'LineWidth',2)
                set(findall(gcf,'Type','text'),'FontSize',20)
                set(findall(gcf,'Type','text'),'FontWeight','bold')
                set(findall(gcf, 'Type', 'text'),'Fontname','Arial narrow')
                set(findall(gca,'Type', 'text'),'Fontname','Arial narrow');
                %set(findall(gcf,'Type','Line'),'MarkerSize',40)
                set(findall(gca,'Type', 'text'), 'FontSize', 20)
                set(gca, 'XColor', 'k')
                set(gca, 'YColor', 'k')
            end
        end
        %clear out;
        
        errors(m) = length(find(matches(m,:) == 0));
        errors2(m) = length(find(matches2(m,:) == 0));
        BER_temp = (errors(m)+errors2(m))/(2*length(peak));
        [BER_temp nbit fsample/1e9]
        m = m+1;
        %close_system('Readout_spin_NO_Mixer', 0);
        clear out;
        %     filenam2 = strcat('fsample_',num2str(fsample))
        %     save(filenam2)
        
    end
    BER = (errors+errors2)/(2*length(peak))
    toc
    %clear out;
    if niter ~= 1
        save(filename)
    end
end



%delete(gcp('nocreate'))
%plot(500:100:700, BER,'ro--', 'LineWidth', 2)