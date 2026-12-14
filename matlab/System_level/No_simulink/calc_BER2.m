function [errors, filt,t4, max_filt] =  calc_BER2(t, tduration, y_no_rand, after_filter, after_filter_nn,sequence, fsample, fsim, parallel_yes, linearity_yes)

if linearity_yes == true
    if parallel_yes == true
        after_filter = cell2mat(after_filter);
        after_filter_nn = cell2mat(after_filter_nn);
        y_no_rand = cell2mat(y_no_rand);
        sequence = cell2mat(sequence);
        t = cell2mat(t);
    end
    %% Detection
    
    %Make template
    
    [~, index] = min(abs(t - 1*tduration));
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
    [~, index_max] = max(filt_nn(1:index_filt));
    
    t3 = index_max;
    
    last = length(sequence);
    
    peak(1,1:last) = filt_norm(1,(1:last)*(t1)+t3-t2+t1);
    t4 = (1:last)*(t1)+t3-t2+t1;
    
    % Set a detection threshold
    thresh = max_filt/2;
    
    
    matches1 = peak(sequence == 1)>thresh;
    matches0 = peak(sequence == 0)<thresh;
    
    errors1 = length(find(matches1(:) == 0));
    errors0 = length(find(matches0(:) == 0));
    
    errors = errors1+errors0;
    if parallel_yes == true
        filt = num2cell(filt_norm,2);
    end
else
    errors = 0;
    filt = 0;
    t4 = 0;
    max_filt = 0;
end

end