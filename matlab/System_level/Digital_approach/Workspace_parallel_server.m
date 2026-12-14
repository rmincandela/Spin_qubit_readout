
    clear all; clc; close all;
    
    
    %**************************************************************************
    % Things to change
    %**************************************************************************
    
    setenv('TMP', '<WORK_DIR>')
    temp_folder = tempdir;
    
    if strcmp(temp_folder, '<WORK_DIR>/') == 0
        error('Set the TMP folder to your working directory (<WORK_DIR>)')
    end
    
    load_system('Readout_spin_NO_Mixer');
    %parpool(8)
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
    
    fs = f*21;
    
    Sample_time = 1/fs;    %This is both in the random number gen for the noise and in the input sinusoid
    
    %Noise SET
    BW_noise = fs;
    noise_q = (sqrt((10^(noise_dBmHz/10)*1e-3)*50))*sqrt(BW_noise/2);%*sqrt(fs/BW_noise))^1; %[Vrms]
    noise_q = noise_q^2;
    %noise_q = 0;
    
    
    
    %Square wave
    tduration = 5e-6; %duration of pulse
    
    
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
    UpLim = 15;
    LowLim = -15;
    
    %ADC
    nbit = 100;
    fsample = fs;
    
    
    
    %**************************************************************************
    tic
    niter = 112;
    if niter == 1
        plot_yes = true;
    else
        plot_yes = false;
    end
    Tmax = 20*tduration;
    %plot_yes = false;
    
    
    filename = strcat('LPF2_fsample1_4_Tn1_nbit100_5us');
    m = 1;
    tduration_temp = [0.1 0.5 1 2 5 7 10]*1e-6;
    fsample_temp = (1:0.3:4)*1e9;
    nbit_temp = 7:2:11;
    
    for m = 1:length(fsample_temp)
        
        %tduration = tduration_temp(m);
        fsample = fsample_temp(m);
        %fsample = fs;
        %nbit = nbit_temp(m);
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
        quant_interval = (1)/2^nbit;
        
        
        
        %**************************************************************************
        %% Simulator options
        %load_system('Readout_spin_NO_Mixer');
        
        set_param('Readout_spin_NO_Mixer', 'StopTime', num2str(Tmax))
        options = simset('SrcWorkspace','base', 'Solver', 'ode45','ReturnWorkspaceOutputs', 'on');
        %save_system('Readout_spin_NO_Mixer');
        %dsample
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
        
        for i = 1:niter
            ADC_out_I = out{i}.ADC_out_I;
            Down_conv = out{i}.Down_conv;
            After_LPF = out{i}.after_LPF;
            freq2 = f2;
            f3db = 1/tduration + 0.1/tduration;
            gain = 1;
            before_mixer = LPfilter(ADC_out_I, [freq2-100e6 freq2+100e6], fs, gain, 1);
            %before_mixer = ADC_out_I;
            after_mixer = before_mixer.*sin(2*pi*freq2*t' - 0/180*pi);
            after_filter = LPfilter(after_mixer,f3db,fs,gain, 2);
            %after_filter = after_mixer;
            
            %% Detection
            %Make template
            [c, index] = min(abs(t - tduration));
            [c, index2] = min(abs(t - 2*tduration));
            [c, index3] = min(abs(t - 0.11*2*tduration));
            t1 = index;
            t2 = index2;
            t3 = index3;
            dsample = 1;
            %ampl_temp_temp(z) = max(after_filter);
            %This is ampl_templ when nbit = 100, fsample (1:0.2:2)*1e9
            %ampl_temp_temp = [0.000297919919009860,0.000541389484369647,0.00119012649602000,0.00141488383349922,0.00185963497714424,0.00244983046240170];
            amp_templ = 0.0033;  %This is the amplitude of the pulse 'after_filter'
            template = (amp_templ*y_no_rand(t1:t2));
            
            %Matched filter
            b = conj(flipud(template));
            filt = filter(b,1,after_filter);
            
            t4 = (1:9)*t2 +t3;
            peak(m,1+9*(i-1):9*i) = filt((1:9)*(t2)+t3,1);
            % Set a detection threshold
            
            %This is when sweep tduration = [0.1 0.5 1 2 5 7 10]*1e-6;
            %thresh_temp = [0.00334282020643499,0.0363375022795901,0.0774230638051973,0.159580196863234,0.406042182405988,0.570349070206052,0.816809066852899];
            
            %This is when sweep fsample (1:0.2:2)*1e9 and nbit = 100;
            %thresh_temp = [0.0432999769043575,0.0787265601905098,0.172977781842946,0.205657487462246,0.270289399914751,0.356064580455825];
            %this is with nbit = 100 and fsample 2.2:0.2:3 GHz
            %thresh_temp = [0.331086502767899,0.358980886834768,0.358980886834768,0.384667680813342,0.384667680813342];
            %this is with nbit = 100 and fsample 3.2:0.2:4 GHz
            %thresh_temp = [0.407779020602878,0.407779020602878,0.407779020602878,0.427981001148882,0.427981001148882];
            %This is when sweep fsample (1:0.2:2)*1e9 and nbit = 7;
            %thresh_temp = [0,0.0238775941123034,0.0842734701516190,0.143658445124422,0.207902032912770,0.345337846880171];
            %nbit = 8
            %thresh_temp = [0,0.0734777393395557,0.148027169855516,0.191373068029324,0.251378171484052,0.345293643692492];
            %nbit = 9
            %thresh_temp = [4.12482943066781e-05,0.0716810837873604,0.140751087789645,0.180150723236953,0.235075362454608,0.259000429687131];
            %nbit = 10
            %thresh_temp = [4.12486079298633e-05,0.0626352900219393,0.146208284121472,0.170463771772719,0.225668665832983,0.302156610447084];
            %This is for nbit = 7:2:11 and fsample = 4 GHz
            %thresh_temp = [0.403542172558302,0.431851047950887,0.430458688078481];
            %This is with fsample=1:0.5:4; nbit = 100; tduration = 10us
            %thresh_temp = [0.0835844291532349,0.396913851803481,0.687268290235735,0.692891972089328,0.742473052470808,0.787082037869314,0.826076077414711];
            %this is for nbit = 7:2:11; fsample = 3 GHz
            %thresh_temp = [0.741045382978349,0.748436061133196,0.752144333542186];
            %This is for fsample = 1.1:0.3:4; nbit = 100;
            %thresh_temp = [0.0495237106040886,0.171869600393048,0.269466092134448,0.301052062726575,0.360451318234013,0.387497778689244,0.412306893489286,0.412306893489286,0.434553028769552,0.434553028769552];
            %this is for fsample 1:0.3:4; nbit = 100; Tdur = 5us; nLPF = 4;
            %thresh_temp = [-0.642843907884775,-0.363457109402387,-0.353121484835946,-0.329063944999724,-0.311956384469418,-0.268195347861199,-0.268195347861199,-0.241920492859603,-0.213040676254847,-0.213040676254847,-0.181847887881270];
            %this is is for fsample 1:0.3:4; nbit = 100; Tdur = 5us; nLPF = 2;
            thresh_temp = [0.0474823841716247,0.105203187231901,0.202640354038040,0.268137518585253,0.299865254749061,0.359311909954861,0.359311909954861,0.386282999683136,0.410953403878771,0.410953403878771,0.433007171195322];
            %thresh_temp(m) = peak(m,1)/2
           
            thresh = thresh_temp(m); %for tduration = 1us
            %thresh = 0.474;
            
            
            matches(m,1+9*(i-1):2:9*i) = peak(m,1+9*(i-1):2:9*i)>thresh;
            matches(m,1+9*(i-1)+1:2:9*i) = peak(m,1+9*(i-1)+1:2:9*i)>thresh;
            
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
                plot(t,filt/max(abs(filt))*max(abs(ADC_out_I)),'k', 'LineWidth', 2);
                plot(t(t4), filt(t4)/max(abs(filt))*max(abs(ADC_out_I)), 'bo', 'MarkerSize', 10);
                %plot(t(2*t3), filt(2*t3)/max(filt)*max(ADC_out_I), 'ko', 'MarkerSize', 10);
                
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
        BER_temp = (errors(m))/(length(peak));
        [100*BER_temp nbit fsample/1e9]
       
        %close_system('Readout_spin_NO_Mixer', 0);
        clear out;
        
        %delete(gcp('nocreate'))
    end
    
    BER = (errors)/(length(peak))
    toc

   % delete(gcp('nocreate'))



if niter ~= 1
    save(filename)
end


