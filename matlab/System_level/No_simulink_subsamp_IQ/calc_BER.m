function [errors, filt,t4, max_filt] =  calc_BER(t, tduration, y_no_rand, after_filter, after_filter_nn, sequence, fsample, fsim, parallel_yes)

if parallel_yes == true
    after_filter = cell2mat(after_filter);
    after_filter_nn = cell2mat(after_filter_nn);
    y_no_rand = cell2mat(y_no_rand);
    sequence = cell2mat(sequence);
    t = cell2mat(t);
end
%% Detection

%Make template

[~, index_template] = min(abs(t - 0.5*tduration));
[~, index2_template] = min(abs(t - 2.5*tduration));
t1_template = index_template;
t2_template = index2_template;

[~, index] = min(abs(t - 1*tduration));
[~, index2] = min(abs(t - 2*tduration));
t1 = index;
t2 = index2;


amp_templ = 1;
template = (amp_templ*after_filter_nn(t1_template:t2_template));
%y_no_rand = downsample(y_no_rand, round(fsim/fsample));
%template = (amp_templ*(y_no_rand(t1:t2)-1i*y_no_rand(t1:t2)));

%Matched filter
b = conj(flipud(template));
filt = filter(b,1,after_filter);
filt_nn = filter(b,1,after_filter_nn);


max_filt = max(real(filt_nn)); %this changes everytime vout_ADC without noise changes
filt_real = real(filt); %normalize filt so that the thresh is always 0.5
[~, index_filt] = min(abs(t - 3*tduration));
[~, index_max] = max(real(filt_nn(1:index_filt)));

t3 = index_max;
%t3 = 2046;
last = length(sequence);
t4 = (3:last+2)*(t1)+t3-t2+t1;
peak(1,1:last) = filt_real(1,t4);

% Set a detection threshold
thresh = max_filt/2;
%thresh = mean(peak(sequence(1:end) == 1))/2;


matches1 = peak(sequence(1:end) == 1)>thresh;
matches0 = peak(sequence(1:end) == 0)<thresh;

errors1 = length(find(matches1(:) == 0));
errors0 = length(find(matches0(:) == 0));

errors = errors1+errors0;
if parallel_yes == true
    filt = num2cell(filt_real,2);
end
end