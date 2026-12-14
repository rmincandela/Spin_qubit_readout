function [after_filter, before_mixer] = chan_sel(vout_ADC_I,vout_ADC_Q, freq2, f3db, t, fsim,phase,parallel_yes)
%The phase of the sinusoid affects a lot the BER.
gain = 1;

if parallel_yes == true
    vout_ADC_I = cell2mat(vout_ADC_I);
    vout_ADC_Q = cell2mat(vout_ADC_Q);
    t = cell2mat(t);
end
vout_ADC = vout_ADC_I-1i*vout_ADC_Q;

before_mixer = BPFilter_c(vout_ADC, [freq2-10e6 freq2+10e6], fsim, gain, 4);
after_mixer = before_mixer.*exp(-1i*2*pi*freq2*t+phase/180*pi);
after_filter = LPfilter2(after_mixer,f3db,fsim,gain, 4);

if parallel_yes == true
after_filter = num2cell(after_filter,2);
before_mixer = num2cell(before_mixer,2);
end
end