function [y] = makeSinusoids(A, Nch, fstart, spacing, t)


% Nch = 32;
% spacing = 20e6;
% fstart = 100e6;
fvector = fstart:spacing:(fstart+(Nch-1)*spacing);

%fs = 10*fvector(end);
% Tstep = 1/fs;
% Tmax = 1e-7;
% L = Tmax/Tstep;
% t = (0:L-1)*Tstep;

for i = 1:Nch
    if i == 1
        y = A*sin(2*pi*fvector(i)*t);
        yold = y;
    else
        y = yold + A*sin(2*pi*fvector(i)*t);
        yold = y;
    end
end
% y = timeseries(y, t);
end
