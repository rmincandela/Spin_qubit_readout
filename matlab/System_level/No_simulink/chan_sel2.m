function [after_filter, before_mixer] = chan_sel2(vout_ADC, freq2, f3db, t, fsim,phase,parallel_yes, linearity_yes)
%The phase of the sinusoid affects a lot the BER.
gain = 1;
if linearity_yes == true
    if parallel_yes == true
        vout_ADC = cell2mat(vout_ADC);
        t = cell2mat(t);
    end
    before_mixer = LPfilter2(vout_ADC, [freq2-1e6 freq2+1e6], fsim, gain, 4);
    after_mixer = before_mixer.*sin(2*pi*freq2*t + phase/360*2*pi);
    after_filter = LPfilter2(after_mixer,f3db,fsim,gain, 4);
    
    if parallel_yes == true
        after_filter = num2cell(after_filter,2);
    end
else
    after_filter = 0;
    before_mixer = 0;
end