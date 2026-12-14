function [after_filter] = chan_sel(vout_ADC, freq2, f3db, t, fsim,parallel_yes)

gain = 1;
if parallel_yes == true
    vout_ADC = cell2mat(vout_ADC);
    t = cell2mat(t);
end
before_mixer = LPfilter2(vout_ADC, [490e6 510e6], fsim, gain, 2);
after_mixer = before_mixer.*sin(2*pi*freq2*t - 0/180*pi);
after_filter = LPfilter2(after_mixer,f3db,fsim,gain, 1);

if parallel_yes == true
after_filter = num2cell(after_filter,2);
end
end