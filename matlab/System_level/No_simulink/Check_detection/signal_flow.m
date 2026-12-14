function [tdsample,vout_ADC, vout_ADC_nonoise, ADC_noise,y_no_rand, fsample] = signal_flow(t,tduration,f0, fsim,random_sq, parallel_yes)

[amp_SET,noise_q,gain_LNA,Tn,nbit,fsample,BW_noise] = parameters(fsim,f0);

%% Define the signal flow
[y, y_no_rand] = Square_wave(t, tduration,random_sq);
vin = amp_SET.*y;
noise_SET = noise_q*randn(1,length(t));

[vout_LNA, vout_LNA_nonoise, LNA_noise_out] = LNA(vin+noise_SET,vin, noise_SET, gain_LNA, Tn, BW_noise); %Input to LNA
[tdsample,vout_ADC, vout_ADC_nonoise, ADC_noise] = ADC(vout_LNA, vout_LNA_nonoise,LNA_noise_out,nbit,fsample,fsim,t); %LPF to ADC

if parallel_yes == true
    vout_ADC = num2cell(vout_ADC,2);
    vout_ADC_nonoise = num2cell(vout_ADC_nonoise,2);
    y_no_rand = num2cell(y_no_rand,2);
    tdsample = num2cell(tdsample,2);
end