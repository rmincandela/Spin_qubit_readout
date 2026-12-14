function [y] = makeSinusoidsSimul(A, Nch, fstart, spacing, t, sq_Wave)


% Nch = 32;
% spacing = 20e6;
% fstart = 100e6;
fvector = fstart:spacing:(fstart+(Nch-1)*spacing);

for i = 1:Nch
    if i == 1
        y = A*sin(2*pi*fvector(i)*t);
        yold = y;
    else
        y = yold + A*sin(2*pi*fvector(i)*t);
        yold = y;
    end
end
y = timeseries(y.*sq_Wave, t);
end
