function [tdsample,vout_ADC, vout_ADC_nonoise, y_no_rand, sequence1, sequence2] = signal_flow(parallel_yes,t, fsample,nbit,f1, f2,g2,g3, linearity_yes)

[random_sq,tduration,fsim,~,amp_SET,noise_q,gain_LNA,Tn,ampmix,fmix,gain_mixer,order_filt_BPF, order_filt_LPF,ffilt_BPF, ffilt_LPF,gain_LPF,gain_stages,~,~,BW_noise] = parameters();
if linearity_yes == true
    amp_SET2 = amp_SET;
else
    amp_SET2 = 0;
end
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


if parallel_yes == true
    vout_ADC = num2cell(vout_ADC,2);
    vout_ADC_nonoise = num2cell(vout_ADC_nonoise,2);
    y_no_rand = num2cell(y_no_rand,2);
    tdsample = num2cell(tdsample,2);
    sequence1 = num2cell(sequence1,2);
    sequence2 = num2cell(sequence2,2);
end