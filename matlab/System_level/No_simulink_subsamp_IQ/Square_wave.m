function [y_rand, y_no_rand, sequence] = Square_wave(t, tduration, random_sq)

% Nsq = 50;
% tduration = t(end)/Nsq;
i = 0;
for n = 2:floor(t(end)/tduration)
    [~, index] = min(abs(t - tduration));
    deltaIndex = index;
    %         deltaIndex = deltaIndex(end);
    temp = round(rand(1,1));
    if n == 2
    y_rand(deltaIndex*(n-1):deltaIndex*n) = 1;
    sequence(n-1)= 1;
    elseif n == 3
    y_rand(deltaIndex*(n-1):deltaIndex*n) = 0;
    sequence(n-1)= 0;
    else
    y_rand(deltaIndex*(n-1):deltaIndex*n) = temp;     %This must be rand, because the probability is uniform for 0 and 1
    sequence(n-1)= temp;
    end
    if mod(n,2) == 0
        if mod(i,2) == 0
            y_no_rand(deltaIndex*(n-1):deltaIndex*n) = 1;
            sequence_norand(n-1) =1;
            i = i+1;
        else
            y_no_rand(deltaIndex*(n-1):deltaIndex*n) = 1;
            sequence_norand(n-1)=1;
            i = i+1;
        end
    else
        y_no_rand(deltaIndex*(n-1):deltaIndex*n) = 0;
        sequence_norand(n-1)=0;
    end
   
end


if(length(y_rand)<length(t))
    y_rand = [y_rand zeros(1,abs(length(y_rand)-length(t)))];
end
y_rand(length(t)+1:end) = [];

if(length(y_no_rand)<length(t))
    y_no_rand = [y_no_rand zeros(1,abs(length(y_no_rand)-length(t)))];
end
y_no_rand(length(t)+1:end) = [];



if random_sq == false
    y_rand = y_no_rand;
    sequence = sequence_norand;
end

sequence(1:2) = []; %This is to remove the first two samples, since they are not random because I use the first part of the variable after_filter_nn to determine the template for the matched filter

%y_rand = zeros(1, length(t));
% 
% y_no_rand = ones(1, length(t));
% y_rand = y_no_rand;
end