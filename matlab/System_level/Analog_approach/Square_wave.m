function [y_rand, y_no_rand] = Square_wave(t, tduration, random_yes)

% Nsq = 50;
% tduration = t(end)/Nsq;

    for n = 2:floor(t(end)/tduration)
        [c, index] = min(abs(t - tduration));
        deltaIndex = index;
%         deltaIndex = deltaIndex(end);
        y_rand(deltaIndex*(n-1):deltaIndex*n) = round(rand(1,1));    %This must be rand, because the probability is uniform for 0 and 1
        if mod(n,2) == 0
            y_no_rand(deltaIndex*(n-1):deltaIndex*n) = 1;
        else
            y_no_rand(deltaIndex*(n-1):deltaIndex*n) = 0;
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


if random_yes == false
    y_rand = y_no_rand;
end
%y_rand = zeros(1, length(t));
end
