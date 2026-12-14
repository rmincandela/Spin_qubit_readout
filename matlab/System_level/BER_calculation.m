clear all; close all;
x_matched = 0.1:0.1:100;
BER_matched = qfunc(sqrt(x_matched));

%if B of the LPF is exactly 2/T, then
BER_LPF4 = qfunc(sqrt(x_matched/4));
BER_LPF8 = qfunc(sqrt(x_matched/8));
BER_LPF16 = qfunc(sqrt(x_matched/16));

semilogy(10*log10(x_matched), BER_matched);
hold on
semilogy(10*log10(x_matched), BER_LPF4);
semilogy(10*log10(x_matched), BER_LPF8);
semilogy(10*log10(x_matched), BER_LPF16);
legend('Matched filter','LPF4', 'LPF8', 'LPF16')