

%**************************************************************************
% Things to change
%**************************************************************************

setenv('TMP', '<WORK_DIR>')
temp_folder = tempdir;

if strcmp(temp_folder, '<WORK_DIR>/') == 0
    error('Set the TMP folder to your working directory (<WORK_DIR>)')
end

load_system('Readout_spin_NO_Mixer');

%SET
signal_dBm = -125;      % -125                          %[dBm]
noise_dBmHz = -201;     % -201 = -131 dBm - 70 dB

%Single sin
random_sq = false;
amp = sqrt((10^(signal_dBm/10)*1e-3)*100);   %[Vpeak]
%amp = amp*25;
%amp = 0;
f = 1e9;
phase = 0;

fs = f*20;

Sample_time = 1/fs;    %This is both in the random number gen for the noise and in the input sinusoid

%Noise SET
BW_noise = fs;
noise_q = (sqrt((10^(noise_dBmHz/10)*1e-3)*50))*sqrt(BW_noise/2);%*sqrt(fs/BW_noise))^1; %[Vrms]
noise_q = noise_q^2;
%noise_q = 0;



%Square wave
tduration = 0.1e-6; %duration of pulse


%LNA
G_dB = 60;          %Gain in dB
G1 = 10^(G_dB/20);         %Gain
Tn = 1;                 %noise temperature of LNA
Nres = 4*1.38e-23*50*290;   %Resistor noise
noise_yes = true;


%Mixer
amp2 = 1;
f2 = f/2;
phase_I = 0;

%Filter
n = 2;                                       %Order Filter
ffilt = 500e6;     %500e6                           %Cutoff frequency

%Gain Baseband
G1_bb_dB = 40;


%Limiter (Input range of ADC 0 - 1 V)
UpLim = 100;
LowLim = -100;

%ADC
nbit = 100;
fsample =fs;



%**************************************************************************
tic
niter = 110;
if niter == 1
    plot_yes = true;
else
    plot_yes = false;
end
Tmax = 20*tduration;
plot_yes = false;


filename = strcat('trial_1us_Tn_1');
m = 1;
tduration_temp = [0.1 0.5 1 2 5 7 10]*1e-6;
for z = 1:1%length(tduration_temp)
    
    tduration = tduration_temp(z);
    
    Tmax = 20*tduration;
    %% Core
    %**************************************************************************
    %Single sinusoid
    omega = 2*pi*f;
    t = 0:1/fs:Tmax;
    [y, y_no_rand] = Square_wave(t, tduration,random_sq);
    % y = zeros(1,length(t));
    Sin1 = timeseries(amp*sin(omega*t+phase).*y,t);
    
    
    
    
    seed_LNALNA= randi(1e6, 1, niter);
    %LNA
    G1 = 10^(G_dB/20);         %Gain
    seed_LNA = randi(1e6, 1, niter);
    
    if noise_yes == 1
        noise_LNA_out = Tn/290*Nres*BW_noise/2*G1^2;
        %noise_LNA_out = 1;    %[V^2]
        
    else
        noise_LNA_out = 0;
    end
    
    %DownConversion
    omega2 = 2*pi*f2;
    Sample_time2 = Sample_time;
    Sample_time3 = Sample_time2;
    %Filter
    [zb,pb,kb] = butter(n,2*pi*ffilt,'s');
    [bb,ab] = zp2tf(zb,pb,kb);
    numerator_Filt = bb; %%bb
    denominator_Filt = ab; %%ab
    
    
    %Gain baseband
    G1_bb = 10^(G1_bb_dB/20);         %Gain
    
    %ADC
    dsample = round(fs/fsample);
    quant_interval = (UpLim-LowLim)/2^nbit;
    
    
    
    %**************************************************************************
    %% Simulator options
    %load_system('Readout_spin_NO_Mixer');
    
    set_param('Readout_spin_NO_Mixer', 'StopTime', num2str(Tmax))
    options = simset('SrcWorkspace','base', 'Solver', 'ode45','ReturnWorkspaceOutputs', 'on');
    save_system('Readout_spin_NO_Mixer');
    parfor (i = 1:niter)
        
        %Inp signal
        assignin('base', 'Sin1', Sin1);
        
        assignin('base', 'noise_q', noise_q);
        assignin('base', 'seed_LNALNA', seed_LNALNA(i));
        
        %LNA
        assignin('base', 'G1', G1);
        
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
    %% Demultiplexing of the many channels
    freq2 = f2;
    %f3db = 1.5e6;
    f3db = 1/tduration + 0.1/tduration;
    gain = 1;
    %Make template
    [c, index] = min(abs(t - tduration));
    [c, index2] = min(abs(t - 2*tduration));
    t1 = index;
    t2 = index2;
    dsample = 1;
    amp_templ = 0.0033;  %This is the amplitude of the pulse 'after_filter'
    template = (amp_templ*y_no_rand(t1:t2));
    b = conj(flipud(template));
    % Set a detection threshold
    thresh_temp = [0.00334282020643499,0.0363375022795901,0.0774230638051973,0.159580196863234,0.406042182405988,0.570349070206052,0.816809066852899];
    %thresh = 0.0033; %for tduration = 0.1us
    thresh = thresh_temp(z); %for tduration = 1us
    
    ADC_out_I(:,1:niter) = out{1:niter}.ADC_out_I;
        before_mixer(:,1:niter) = LPfilter(ADC_out_I(:,1:niter), [495e6 505e6], fs, gain, 2);
        %before_mixer = ADC_out_I;
        after_mixer(:,1:niter) = before_mixer(:,1:niter).*sin(2*pi*freq2*t' - 0/180*pi);
        after_filter(:,1:niter) = LPfilter(after_mixer(:,1:niter),f3db,fs,gain, 2);
        %after_filter = after_mixer;
        
        %% Detection
        
        
        %Matched filter
        
        filt(:,1:niter) = filter(b,1,after_filter(:,1:niter));
        
   
        peak(m,1+9*((1:niter)-1):9*(1:niter)) = filt((1:9)*t2,1:niter);
        matches(m,1+9*((1:niter)-1):2:9*(1:niter)) = peak(m,1+9*((1:niter)-1):2:9*(1:niter))>thresh;
        matches(m,1+9*((1:niter)-1)+1:2:9*(1:niter)) = peak(m,1+9*((1:niter)-1)+1:2:9*(1:niter))>thresh;

    %[m i Tn nbit]
    
    %% FFT
    %**************************************************************************
    if plot_yes == true
        %t = tout;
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
        xlim(xlim_t)
        plot(t,filt/max(filt)*max(ADC_out_I),'k', 'LineWidth', 2);
        plot(t(t2), filt(t2)/max(filt)*max(ADC_out_I), 'bo', 'MarkerSize', 10);
        plot(t(2*t2), filt(2*t2)/max(filt)*max(ADC_out_I), 'ko', 'MarkerSize', 10);
        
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

%clear out;


errors(m) = length(find(matches(m,:) == 0));
BER_temp = (errors(m))/(length(peak));
[100*BER_temp nbit fsample/1e9]
m = m+1;
%close_system('Readout_spin_NO_Mixer', 0);
clear out;

delete(gcp('nocreate'))

end
BER = (errors)/(length(peak))
toc

delete(gcp('nocreate'))



if niter ~= 1
    save(filename)
end
