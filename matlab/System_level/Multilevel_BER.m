clear all; clc; close all;

n = 2;                  %number of bits
nlev = 2^n;             %number of level
Amin = 1/(2^n - 1);     %amplitude of each level

sigma0 = 0.1;           %sigma of the noise power
Plev = 1/nlev;          %probability of the levels to happen. They have equal probability for this assumption
dx = 0.001;
x = -0.5:dx:1.5;        %x axis for the pdf

Aold = 0;

for i = 1:(nlev)
    if i == 1
        A(i) = 0;
    else
        A(i) = Aold + Amin;
        VT(i-1) = (A(i) - A(i-1))/2 + A(i-1);
    end
    f(i,:) = normpdf(x, A(i), sigma0);
    
    Aold = A(i);
    
    plot(x, f(i,:))
    if i > 1
        plot([VT(i-1) VT(i-1)],[0 max(f(1,:))], 'k--');
    end
    hold on
end


%Evaluate error probability for a certain number of levels, sigma and
%amplitude.
% for i = 1:nlev
%     xpos = (VT(i) - A(i))/sigma0;
%     Qpos = 1/(nlev)*qfunc(xpos);
%     if i==1
%         xneg = 0;
%         Qneg = 0;
%     else
%         xneg = (A(i)-VT(i-1))/sigma0;
%         Qneg = 1/nlev*qfunc(xneg);
%     end
%     Perror(i) = Qpos + Qneg;
% end
Eb = Amin^2/nlev;
N0 = 2*sigma0^2;

figure(2)
EbN0 = 0.1:0.1:100;
for n = 1:10
    nlev = 2^n;
    Perror = 2*(nlev-1)/nlev*qfunc(sqrt(nlev/2*EbN0));
    semilogy(10*log10(EbN0), Perror)
    i = nlev;
    hold on
end
N = 1:10;
legendCell = cellstr(num2str(N', 'n=%-d'))'
legend(legendCell)



