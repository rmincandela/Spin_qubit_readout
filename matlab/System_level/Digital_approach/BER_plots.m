clear all; clc; close all;

tduration = [0.1 0.5 1 2 5 7 10]*1e-6;  %Only SET
BER_Tn0 = [32.1212 1.4141 0.1010 0 0 0 0];
BER_Tn1 = [42.1212 21.1111 13.1313 3.7374 0.1010 0 0];
BER_Tn2 = [44.3452 29.3651 18.1548 10.0198 2.1825 0.3968 0.0992];
BER_Tn3 = [45.0397 37.6984 25.4960 17.1627 6.2500 3.6706 1.5873];

%5us
fsample = [1:0.2:2 4];
BER_nbit7 = [0.3581 0.2897 0.1310 0.1141 0.0784 0.0764 0.002];
BER_nbit9 = [0.4107 0.3482 0.1974 0.1815 0.1161 0.0486 0.003]; 
BER_nbit100 = [0.4345,0.3343,0.1835,0.13598,0.0664,0.0376, 0];

fsample2 = 1:0.2:2;
BER_nbit8 = [0.3938 0.3631 0.1845 0.1905 0.1300 0.0823];
BER_nbit10 = [0.3948 0.3710 0.2272 0.1835 0.0933 0.0466];

%10us
fsample_10us = 1:0.5:4;
BER_nbit100_10us = [42.7579 9.4246 0.2976 0.5952 0.0992 0 0]; %the first three are not saved anywhere

nbit = 7:2:11;
BER_fsample_3GHz_7_11_10us = [0.0992 0.0992 0.0992];
BER_fsample_4GHz_7_11_5us = [0.002 0.003 0.004];

figure(3)
plot(fsample, BER_nbit7*100, 'ro--', 'LineWidth', 2)
hold on
plot(fsample, BER_nbit8*100, 'bo--', 'LineWidth', 2)
plot(fsample, BER_nbit9*100, 'go--', 'LineWidth', 2)
plot(fsample, BER_nbit10*100, 'ko--', 'LineWidth', 2)
plot(fsample, BER_nbit100*100, 'mo--', 'LineWidth', 2)
legend('nbit = 7','nbit = 8','nbit = 9','nbit = 10','nbit = 100')

figure(1)
semilogx(1./tduration, BER_Tn0, 'ro--', 'LineWidth', 2)
hold on
semilogx(1./tduration, BER_Tn1, 'bo--', 'LineWidth', 2)
semilogx(1./tduration, BER_Tn2, 'ko--', 'LineWidth', 2)
semilogx(1./tduration, BER_Tn3, 'go--', 'LineWidth', 2)
xlabel('Readout bandwidth [MHz]')
grid on
legend('Tn = 0','Tn = 1','Tn = 2','Tn = 3')

figure(2)
plot(tduration, BER_Tn0, 'ro--', 'LineWidth', 2)
hold on
plot(tduration, BER_Tn1, 'bo--', 'LineWidth', 2)
plot(tduration, BER_Tn2, 'ko--', 'LineWidth', 2)
plot(tduration, BER_Tn3, 'go--', 'LineWidth', 2)
xlabel('Integration time [\mus')
grid on
legend('Tn = 0','Tn = 1','Tn = 2','Tn = 3')
