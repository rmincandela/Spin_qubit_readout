function [errors, filt,t4] =  calc_BER(t, tduration, y_no_rand, after_filter, after_filter_nn, fsample, fsim, parallel_yes)

if parallel_yes == true
    after_filter = cell2mat(after_filter);
    after_filter_nn = cell2mat(after_filter_nn);
    y_no_rand = cell2mat(y_no_rand);
    t = cell2mat(t);
end
%% Detection

%Make template

[~, index] = min(abs(t - tduration));
[~, index2] = min(abs(t - 2*tduration));

t1 = index;
t2 = index2;


amp_templ = 1;  
y_no_rand = downsample(y_no_rand, round(fsim/fsample));
template = (amp_templ*y_no_rand(t1:t2));

%Matched filter
b = conj(flipud(template));
filt = filter(b,1,after_filter);
filt_nn = filter(b,1,after_filter_nn);
%t4 = (1:9)*t2 +t3;

max_filt = max(abs(filt_nn)); %this changes everytime vout_ADC without noise changes
filt_norm = filt; %normalize filt so that the thresh is always 0.5
[~, index_filt] = min(abs(t - 3*tduration));
[~, index_max] = max(filt_nn(1:index_filt)); %this finds the index of the first peak that should be at 2*tduration but sometimes is shifted because of filtering and slow settling etc.

t3 = index_max;



peak(1,1:9) = filt_norm(1,(1:9)*(t2)+t3-t2);
t4 = (1:9)*(t2)+t3-t2;
%t4 = [20331,40332,60333,80334,100335,120336,140337,160338,180339]; %this changes everytime you change sampling frequency

% Set a detection threshold
thresh = max_filt/2;

matches(1:2:9) = peak(1:2:9)>thresh;
matches(2:2:9) = peak(2:2:9)>thresh;
errors = length(find(matches(:) == 0));

if parallel_yes == true
    filt = num2cell(filt_norm,2);
end
end