clear all; clc; close all;

%**************************************************************************
% Things to change
%**************************************************************************
load_system('Readout_spin_NO_Mixer');
%SET
signal_dBm = -125;  %-125                          %[dBm]
noise_dBmHz = -201;     % -201

%Single sin
random_sq = false;
amp = sqrt((10^(signal_dBm/10)*1e-3)*100);   %[Vpeak]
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
seed_LNALNA = 1;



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
Tn = 1;                 %noise temperature of LNA
Nres = 2*1.38e-23*50*290;   %Resistor noise
linearity_yes = false;
noise_yes = false;


%Mixer
amp2 = 1;
f2 = f/2;
phase_I = 0;

%Filter
n = 4;                                       %Order Filter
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
nbit = 8;
fsample = 2e9;



%**************************************************************************
tic
niter = 1;
m = 1;
if niter == 1
    plot_yes = true;
else
    plot_yes = false;
end

%plot_yes = false;
filename = 'Workspace_Tn_0K_7K';
for Tn = 0.5:0.5:0.5
    Tmax = 5*tduration;
   b = 1
    for i = 1:niter
        a = 1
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
        seed_LNA = randi(1e6);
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
        quant_interval = UpLim/2^nbit;
        omega2 = 2*pi*f2;
        Sample_time2 = Sample_time;
        
        %Decimation
        alpha = Tmax/(2*tduration);
        alpha = 1;
        dsample2 = dsample*alpha/2;
        dsample2 = 1;
        %**************************************************************************
        %% Simulator options
        set_param('Readout_spin_NO_Mixer', 'StopTime', num2str(Tmax))
        options = simset('SrcWorkspace','current', 'Solver', 'ode45');
        sim('Readout_spin_NO_Mixer',[],options);
        
        %% Demultiplexing of the many channels
        if switch1 == -1
            freq2 = fstart+(1:1:Nch)*spacing;
            BW = 15e6;
            gain = 1;
            n = 3;
            for k = 1:Nch
                after_mixer(:,k) = ADC_out_I.*sin(2*pi*freq2(k)*t');
                after_filter(:,k) = LPfilter(after_mixer(:,k),BW,fsample,gain, n);
            end
        else
            freq2 = f2;
            BW = 15e6;
            gain = 1;
            n = 2;
            before_mixer = LPfilter(ADC_out_I, 500e6, fs, gain, 4);
            %before_mixer = ADC_out_I;
            after_mixer = before_mixer.*sin(2*pi*freq2*t' - 0/180*pi);
            after_filter = LPfilter(after_mixer,BW,fs,gain, n);
            %after_filter = after_mixer;
        end
        %% Detection
        %Make template
        [c, index] = min(abs(t - tduration));
        [c, index2] = min(abs(t - 2*tduration));
        t1 = index;
        t2 = index2;
        amp2 = 3.9305e-04;
        template = (amp2*y_no_rand(t1:t2));
        
        %Matched filter
        b = conj(flipud(template));
        b = downsample(b, dsample2);
        Demux_dsample = downsample(after_filter, dsample);
        filt = filter(b,1,Demux_dsample);
        filt_dsample = downsample(filt, dsample2);
        
        
        % Set a detection threshold
        thresh = 0.5*dot(template,template);
        t_dsample = downsample(t, dsample);
        t_dsample2 = downsample(t_dsample, dsample2);
        [c, index3] = min(abs(t_dsample2 - t(index2)));
        t2_dsample = index3;
        peak(m,i) = filt_dsample(t2_dsample,1);
        peak2(m,i) = filt_dsample(2*t2_dsample,1);
        matches(m,i) = peak(m,i)>thresh;
        matches2(m,i) = peak2(m,i)>thresh;
        if i == niter
            errors(m) = length(find(matches(m,:) == 0));
            errors2(m) = length(find(matches2(m,:) == 0));
        end
        
        %**************************************************************************
        %% FFT
        %**************************************************************************
        if plot_yes == true
            t = tout;
            L = length(t);
            freq = linspace(0,fs,L)-fs/2;
            
            fft_input_sig = abs(fft(Input_sig)/L);
            fft_lna = abs(fft(LNA_out)/L);
            fft_gain_bb = abs(fft(Gain_bb_out_I)/L);
            fft_adc = abs(fft(ADC_out_I)/L);
            fft_down_conv = abs(fft(Down_conv)/L);
            fft_filter = abs(fft(filt)/L);
            
            % dB
            fft_input_sig = 20*log10(fftshift(fft_input_sig));
            fft_lna = 20*log10(fftshift(fft_lna));
            fft_gain_bb = 20*log10(fftshift(fft_gain_bb));
            fft_adc = 20*log10(fftshift(fft_adc));
            fft_down_conv = 20*log10(fftshift(fft_down_conv));
            fft_filter = 20*log10(fftshift(fft_filter));
            
            
            %**************************************************************************
            %% Plot
            %**************************************************************************
            xlim_t = [0 t(end)];
            % xlim_fft = [-fs/2 fs/2];
            xlim_fft = [-4*f 4*f];
            
            subplot(5,2,1)
            plot(t,Input_sig,'r', 'LineWidth', 2);
            title('')
            xlabel('')
            ylabel('Input signal')
            grid on;
            hold on
            xlim(xlim_t)
            
            subplot(5,2,2)
            plot(freq, fft_input_sig,'r', 'LineWidth', 2);
            title('')
            xlabel('')
            grid on;
            hold on
            xlim(xlim_fft)
            
            subplot(5,2,3)
            plot(t,LNA_out,'b', 'LineWidth', 2);
            % set(findall(gcf, 'Type', 'text'),'Visible','off')
            title('')
            xlabel('')
            ylabel('LNA_{out}')
            grid on;
            xlim(xlim_t)
            
            subplot(5,2,4)
            plot(freq, fft_lna,'b', 'LineWidth', 2);
            title('')
            xlabel('')
            grid on;
            hold on
            %plot([freq(1) freq(end)], [-44 -44],'r', 'LineWidth', 2)
            xlim(xlim_fft)
            
            subplot(5,2,5)
            plot(t,Down_conv,'k', 'LineWidth', 2);
            title('')
            ylabel('Mixer_{out}')
            grid on;
            hold on
            xlim(xlim_t)
            
            
            
            subplot(5,2,6)
            plot(freq, fft_down_conv,'k', 'LineWidth', 2);
            title('')
            xlabel('Frequency [Hz]')
            grid on;
            hold on
            
            
            xlim(xlim_fft)
            
            subplot(5,2,7)
            plot(t,Gain_bb_out_I,'b', 'LineWidth', 2);
            title('')
            xlabel('')
            ylabel('GainBB_{out}')
            grid on;
            hold on
            % plot([t(1) t(end)],[0.5 0.5],'r', 'LineWidth', 2);
            xlim(xlim_t)
            
            subplot(5,2,8)
            plot(freq, fft_gain_bb,'b', 'LineWidth', 2);
            title('')
            xlabel('')
            grid on;
            xlim(xlim_fft)
            
            
            
            subplot(5,2,9)
            
            plot(t,ADC_out_I,'r', 'LineWidth', 2);
            title('')
            ylabel('ADC_{out}')
            grid on;
            hold on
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
            
            subplot(5,2,10)
            
            plot(freq, fft_adc,'r', 'LineWidth', 2);
            title('')
            xlabel('Frequency [Hz]')
            grid on;
            hold on
            xlim(xlim_fft)
            plot(downsample(freq, dsample), fft_filter,'k', 'LineWidth', 2);
            plot(freq, 20*log10(fftshift(abs(fft(after_filter)/length(after_mixer)))),'b', 'LineWidth', 2);
            
            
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
            
            figure(2)
            
            plot(freq, fft_adc,'r', 'LineWidth', 2);
            
            xlabel('Frequency [Hz]')
            grid on;
            hold on
            xlim(xlim_fft)
            %plot(downsample(freq, dsample), fft_filter,'k', 'LineWidth', 2);
            plot(freq, 20*log10(fftshift(abs(fft(after_filter)/length(after_mixer)))),'m', 'LineWidth', 2);
            plot(freq, 20*log10(fftshift(abs(fft(after_mixer)/length(after_mixer)))),'b', 'LineWidth', 2);
            plot(freq, 20*log10(fftshift(abs(fft(before_mixer)/length(after_mixer)))),'k', 'LineWidth', 2);
            
            legend('ADC','LPF','mixer', 'before_mixer')
            
            grid on;
            hold on
            %plot(downsample(t, round(fs/fsample)),downsample(ADC_out_I, round(fs/fsample)),'ko', 'LineWidth', 2);
            %plot(t, y, 'b--', 'LineWidth', 2);
            %plot(downsample(t, round(fs/fsample)),downsample(y, round(fs/fsample)),'bo', 'LineWidth', 2, 'MarkerSize', 20);
            
            
            if switch1 == -1
                figure(2)
                subplot(5,2,1)
                plot(t_dsample,filt(:,1)/max(filt(:,1)),'k', 'LineWidth', 2);
                hold on
                plot([t(1) t(end)], [thresh thresh]/max(filt(:,1)), 'b--', 'LineWidth', 3);
                plot(t_dsample2(t2_dsample), filt_dsample(t2_dsample,1)/max(filt(:,1)), 'bo', 'MarkerSize', 10);
                plot(t_dsample2(2*t2_dsample), filt_dsample(2*t2_dsample,1)/max(filt(:,1)), 'ko', 'MarkerSize', 10)
                
                subplot(5,2,2)
                plot(t_dsample,filt(:,2)/max(filt(:,1)),'k', 'LineWidth', 2);
                hold on
                plot([t(1) t(end)], [thresh thresh]/max(filt(:,1)), 'b--', 'LineWidth', 3);
                plot(t_dsample2(t2_dsample), filt_dsample(t2_dsample,1)/max(filt(:,1)), 'bo', 'MarkerSize', 10);
                plot(t_dsample2(2*t2_dsample), filt_dsample(2*t2_dsample,1)/max(filt(:,1)), 'ko', 'MarkerSize', 10)
                
                subplot(5,2,3)
                plot(t_dsample,filt(:,3)/max(filt(:,1)),'k', 'LineWidth', 2);hold on
                plot([t(1) t(end)], [thresh thresh]/max(filt(:,1)), 'b--', 'LineWidth', 3);
                plot(t_dsample2(t2_dsample), filt_dsample(t2_dsample,1)/max(filt(:,1)), 'bo', 'MarkerSize', 10);
                plot(t_dsample2(2*t2_dsample), filt_dsample(2*t2_dsample,1)/max(filt(:,1)), 'ko', 'MarkerSize', 10)
                
                subplot(5,2,4)
                plot(t_dsample,filt(:,4)/max(filt(:,1)),'k', 'LineWidth', 2);hold on
                plot([t(1) t(end)], [thresh thresh]/max(filt(:,1)), 'b--', 'LineWidth', 3);
                plot(t_dsample2(t2_dsample), filt_dsample(t2_dsample,1)/max(filt(:,1)), 'bo', 'MarkerSize', 10);
                plot(t_dsample2(2*t2_dsample), filt_dsample(2*t2_dsample,1)/max(filt(:,1)), 'ko', 'MarkerSize', 10)
                
                subplot(5,2,5)
                plot(t_dsample,filt(:,5)/max(filt(:,1)),'k', 'LineWidth', 2);hold on
                plot([t(1) t(end)], [thresh thresh]/max(filt(:,1)), 'b--', 'LineWidth', 3);
                plot(t_dsample2(t2_dsample), filt_dsample(t2_dsample,1)/max(filt(:,1)), 'bo', 'MarkerSize', 10);
                plot(t_dsample2(2*t2_dsample), filt_dsample(2*t2_dsample,1)/max(filt(:,1)), 'ko', 'MarkerSize', 10)
                
                subplot(5,2,6)
                plot(t_dsample,filt(:,6)/max(filt(:,1)),'k', 'LineWidth', 2);hold on
                plot([t(1) t(end)], [thresh thresh]/max(filt(:,1)), 'b--', 'LineWidth', 3);
                plot(t_dsample2(t2_dsample), filt_dsample(t2_dsample,1)/max(filt(:,1)), 'bo', 'MarkerSize', 10);
                plot(t_dsample2(2*t2_dsample), filt_dsample(2*t2_dsample,1)/max(filt(:,1)), 'ko', 'MarkerSize', 10)
                
                subplot(5,2,7)
                plot(t_dsample,filt(:,7)/max(filt(:,1)),'k', 'LineWidth', 2);hold on
                plot([t(1) t(end)], [thresh thresh]/max(filt(:,1)), 'b--', 'LineWidth', 3);
                plot(t_dsample2(t2_dsample), filt_dsample(t2_dsample,1)/max(filt(:,1)), 'bo', 'MarkerSize', 10);
                plot(t_dsample2(2*t2_dsample), filt_dsample(2*t2_dsample,1)/max(filt(:,1)), 'ko', 'MarkerSize', 10)
                
                subplot(5,2,8)
                plot(t_dsample,filt(:,8)/max(filt(:,1)),'k', 'LineWidth', 2);hold on
                plot([t(1) t(end)], [thresh thresh]/max(filt(:,1)), 'b--', 'LineWidth', 3);
                plot(t_dsample2(t2_dsample), filt_dsample(t2_dsample,1)/max(filt(:,1)), 'bo', 'MarkerSize', 10);
                plot(t_dsample2(2*t2_dsample), filt_dsample(2*t2_dsample,1)/max(filt(:,1)), 'ko', 'MarkerSize', 10)
                
                subplot(5,2,9)
                plot(t_dsample,filt(:,9)/max(filt(:,1)),'k', 'LineWidth', 2);hold on
                plot([t(1) t(end)], [thresh thresh]/max(filt(:,1)), 'b--', 'LineWidth', 3);
                plot(t_dsample2(t2_dsample), filt_dsample(t2_dsample,1)/max(filt(:,1)), 'bo', 'MarkerSize', 10);
                plot(t_dsample2(2*t2_dsample), filt_dsample(2*t2_dsample,1)/max(filt(:,1)), 'ko', 'MarkerSize', 10)
                
                subplot(5,2,10)
                plot(t_dsample,filt(:,10)/max(filt(:,1)),'k', 'LineWidth', 2);hold on
                plot([t(1) t(end)], [thresh thresh]/max(filt(:,1)), 'b--', 'LineWidth', 3);
                plot(t_dsample2(t2_dsample), filt_dsample(t2_dsample,1)/max(filt(:,1)), 'bo', 'MarkerSize', 10);
                plot(t_dsample2(2*t2_dsample), filt_dsample(2*t2_dsample,1)/max(filt(:,1)), 'ko', 'MarkerSize', 10)
                
                % Format figure
                figure(2)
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
        %
        %% SNR check
        
        
        % sign_snr = amp*sin(omega*t+phase);
        % noise_snr = noise_q*randn(1,length(t));
        % R = snr(sign_snr, noise_snr')
        % R2 = 20*log10(rms(sign_snr)/noise_q)
        [i Tn]
        
    end
    m = m+1;
end
BER = (errors+errors2)/(2*length(peak))
toc
if niter ~= 1
    save(filename)
end

%plot(500:100:700, BER,'ro--', 'LineWidth', 2)