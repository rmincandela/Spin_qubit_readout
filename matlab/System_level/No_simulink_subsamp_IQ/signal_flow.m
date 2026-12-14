function [tdsample,vout_ADC_I, vout_ADC_nonoise_I,vout_ADC_Q, vout_ADC_nonoise_Q, y_no_rand, sequence1, sequence2] = signal_flow(parallel_yes,t, fsample,nbit,f1, f2,g2,g3,sigma_mismatch, linearity_yes)

[random_sq,tduration,fsim,~,amp_SET,noise_q,gain_LNA,Tn,ampmix,fmix,gain_mixer, order_filt_LPF, ffilt_LPF,gain_LPF,gain_stages,~,~,BW_noise] = parameters();
if linearity_yes == true
    amp_SET2 = amp_SET;
else
    amp_SET2 = 0;
end
%% Define the signal flow
[y, y_no_rand, sequence1] = Square_wave(t, tduration,random_sq);

[y2, ~, sequence2] = Square_wave(t, tduration,random_sq);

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


if parallel_yes == true
    vout_ADC_I = num2cell(vout_ADC_I,2);
    %vout_ADC_nonoise_I = num2cell(vout_ADC_nonoise_I,2);
    vout_ADC_nonoise_I = num2cell(downsample(vout_gainstage_nonoise_I, round(fsim/fsample)),2);
    vout_ADC_Q = num2cell(vout_ADC_Q,2);
    %vout_ADC_nonoise_Q = num2cell(vout_ADC_nonoise_Q,2);
    vout_ADC_nonoise_Q = num2cell(downsample(vout_gainstage_nonoise_Q, round(fsim/fsample)),2);
    y_no_rand = num2cell(y_no_rand,2);
    tdsample = num2cell(tdsample,2);
    sequence1 = num2cell(sequence1,2);
    sequence2 = num2cell(sequence2,2);
end