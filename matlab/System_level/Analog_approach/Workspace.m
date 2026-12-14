clear all; clc; close all;
%**************************************************************************
% Things to change
%**************************************************************************
Tmax = 2.5e-6;
f = 200e6;
fs = f*50;
Sample_time = 1/fs;    %This is both in the random number gen for the noise and in the input sinusoid

%SET
signal_dBm = -125;                          %[dBm]
noise_dBmHz = -201;     % -201
BW_noise = fs;
noise_q = (sqrt((10^(noise_dBmHz/10)*1e-3)*50))*sqrt(BW_noise/2);%*sqrt(fs/BW_noise))^1; %[Vrms]
noise_q = 0;
%Input Signal
switch1 = 1;        %if 1 it passes the single sin, if -1 multiple sin

%Single sin
random_sq = false;
amp = sqrt((10^(signal_dBm/10)*1e-3)*100);   %[Vpeak]
f = 200e6;
phase = 0;

%Multiple sin
Nch = 10;
fstart = 100e6;
spacing = 20e6;

%Square wave
tduration = 0.5e-6; %duration of pulse

%LNA
G_dB = 50;          %Gain in dB
Tn = 1;                 %noise temperature of LNA
Nres = 2*1.38e-23*50*290;   %Resistor noise
linearity_yes = false;
noise_yes = false;
seed_LNA = randi(1e6);
%Mixer
amp2 = 1;
f2 = f;
phase_I = 0;
phase_Q = pi/2;
%Filter
n = 2;                                       %Order Filter
ffilt = 20e6;                                %Cutoff frequency
%Gain Baseband
G1_bb_dB = 70;
noise_bb = 1;      %[V^2]   %Input noise of baseband gain
linearity_bb_yes = false;
noise_bb_yes = false;
seed_bb = randi(1e6);
%Limiter (Input range of ADC 0 - 1 V)
UpLim = 10;
LowLim = -10;
%ADC
nbit = 100;
fsample = fs;



% Other variables
count_errors = 0;

tic
niter = 1;
m = 1;
if niter == 1
    plot_yes = true;
else
    plot_yes = false;
end

for tduration = 500e-9:100e-9:500e-9
    for i = 1:niter
        %**************************************************************************
        %% Core
        %**************************************************************************
        %Single sinusoid
        omega = 2*pi*f;
        t = 0:1/fs:Tmax;
        [y, y_no_rand] = Square_wave(t, tduration,random_sq);
        % y = ones(1,length(t));
        Sin1 = timeseries(amp*sin(omega*t+phase).*y + noise_q*randn(1,length(t)),t);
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
            noise_power = Tn/290*Nres*fs*G1^2;    %[V^2]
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
            noise_power_bb = noise_bb*G1_bb^2;    %[V^2]
        else
            noise_power_bb = 0;
        end
        
        
        
        %ADC
        dsample = round(fs/fsample);
        quant_interval = UpLim/2^nbit;
        
        %DownConversion and decimation
        alpha = Tmax/(2*tduration);
        alpha = 1;
        dsample2 = dsample*alpha;
        %**************************************************************************
        %% Simulator options
        set_param('Readout_spin_with_Mixer', 'StopTime', num2str(Tmax))
        options = simset('SrcWorkspace','current', 'Solver', 'ode45');
        sim('Readout_spin_with_Mixer',[],options);
        %% Detection
        [c, index] = min(abs(t - tduration));
        [c, index2] = min(abs(t - 2*tduration));
        t1 = index;
        t2 = index2;
        template = (amp*y_no_rand(t1:t2)*G1*G1_bb/2);
        b = conj(flipud(template));
        b = downsample(b, dsample);
        ADC_out_dsample = downsample(ADC_out_I, dsample);
        filt = filter(b,1,ADC_out_dsample);
        % filt = filt/max(filt)/2;
        filt_dsample = downsample(filt, dsample2);
        %         n = 1:length(t);
        
        % Set a detection threshold
        % thresh = 0.5*amp*G1*G1_bb*length(b);
        thresh = 0.5*dot(template, template);
        t_dsample = downsample(t, dsample);
        t_dsample2 = downsample(t_dsample, dsample2);
        t2_dsample = find(t_dsample2 == t(index2));
        peak(m,i) = filt_dsample(t2_dsample);
        matches(m,i) = peak(m,i)>thresh;
        if i == niter
            errors(m) = length(find(matches(m,:) == 0));
        end
        if plot_yes == true
            %**************************************************************************
            %% FFT
            % %**************************************************************************
            t = tout;
            L = length(t);
            freq = linspace(0,fs,L)-fs/2;
            
            % fft_input_sig = fft(getdatasamples(Input_sig, 1:1:L))/L;
            % fft_lna = fft(getdatasamples(LNA_out, 1:1:L))/L;
            % fft_mixer = fft(getdatasamples(Mixer_out, 1:1:L))/L;
            % fft_filter = fft(getdatasamples(Filter_out, 1:1:L))/L;
            % fft_adc = fft(getdatasamples(ADC_out, 1:1:L))/L;
            
            fft_input_sig = abs(fft(Input_sig)/L);
            fft_lna = abs(fft(LNA_out)/L);
            fft_mixer = abs(fft(Mixer_out_I)/L);
            fft_filter = abs(fft(Filter_out_I)/L);
            fft_gain_bb = abs(fft(Gain_bb_out_I)/L);
            fft_adc = abs(fft(ADC_out_I)/L);
            
            % dB
            fft_input_sig = 20*log10(fftshift(fft_input_sig));
            fft_lna = 20*log10(fftshift(fft_lna));
            fft_mixer = 20*log10(fftshift(fft_mixer));
            fft_filter = 20*log10(fftshift(fft_filter));
            fft_gain_bb = 20*log10(fftshift(fft_gain_bb));
            fft_adc = 20*log10(fftshift(fft_adc));
            %
            % %**************************************************************************
            %% Plot
            % % %**************************************************************************
            subplot(5,2,1)
            plot(t,Input_sig,'r', 'LineWidth', 2);
            title('')
            xlabel('')
            ylabel('Input signal')
            grid on;
            hold on
            
            
            subplot(5,2,2)
            plot(freq, fft_input_sig,'r', 'LineWidth', 2);
            title('')
            xlabel('')
            grid on;
            xlim(xlim_fft)
            
            subplot(5,2,3)
            plot(t,LNA_out,'b', 'LineWidth', 2);
            % set(findall(gcf, 'Type', 'text'),'Visible','off')
            title('')
            xlabel('')
            ylabel('LNA_{out}')
            grid on;
            
            subplot(5,2,4)
            plot(freq, fft_lna,'b', 'LineWidth', 2);
            title('')
            xlabel('')
            grid on;
            hold on
            plot([freq(1) freq(end)], [-44 -44],'r', 'LineWidth', 2)
            xlim(xlim_fft)
            
            subplot(5,2,5)
            plot(t,Mixer_out_I,'k', 'LineWidth', 2);
            title('')
            xlabel('')
            ylabel('Mixer_{out}')
            grid on;
            
            subplot(5,2,6)
            plot(freq, fft_mixer,'k', 'LineWidth', 2);
            title('')
            xlabel('')
            grid on;
            xlim(xlim_fft)
            
            subplot(5,2,7)
            plot(t,Gain_bb_out_I,'b', 'LineWidth', 2);
            title('')
            xlabel('')
            ylabel('GainBB_{out}')
            grid on;
            hold on
            plot([t(1) t(end)],[0.5 0.5],'r', 'LineWidth', 2);
            
            subplot(5,2,8)
            plot(freq, fft_gain_bb,'b', 'LineWidth', 2);
            title('')
            xlabel('')
            grid on;
            xlim(xlim_fft)
            
            subplot(5,2,9)
            plot(t,ADC_out_I,'k', 'LineWidth', 2);
            title('')
            ylabel('ADC_{out}')
            grid on;
            hold on
            plot(t_dsample,filt/max(filt)*max(ADC_out_I),'r', 'LineWidth', 2);
            plot(t_dsample2(t2_dsample), filt_dsample(t2_dsample)/max(filt)*max(ADC_out_I), 'bo', 'MarkerSize', 10);
            plot([t(1) t(end)], [thresh thresh]/max(filt)*max(ADC_out_I), 'b--', 'LineWidth', 3);
            %         plot(t, y, 'b--', 'LineWidth', 2);
            %         plot(downsample(t, round(fs/fsample)),downsample(y, round(fs/fsample)),'bo', 'LineWidth', 2, 'MarkerSize', 20);
            
            subplot(5,2,10)
            plot(freq, fft_adc,'r', 'LineWidth', 2);
            title('')
            xlabel('Frequency [Hz]')
            grid on;
            xlim(xlim_fft)
            
            % Format figure
            figure(1)
            fig = gcf;
            %fig.PaperUnits = 'centimeters';
            %fig.OuterPosition = [0 0 6*4 6*4]; %6-10 or 8-14      width height
            set(findall(gca,'Type','Line'), 'LineWidth', 2)
            set(findall(gca,'Type','text'), 'FontWeight', 'bold')
            % set(gca, 'YMinorGrid', 'off')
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
    m = m+1;
end
BER = errors/length(peak)
toc
if niter ~= 1
    save Workspace_mixer_tduration_50ns_500ns
end
