clear all; clc; close all


k = physconst('Boltzmann');
T = 255e-3; %250 mK
e = 1.60217662e-19;
h = 6.62607004e-34;
N = 0.234; %0.234, 0.09, 0.229, 0
i = 1;
for V = -300:1:300
S(i) = 2*(e*e)/h*N*(e*V*1e-6*coth(e*V*1e-6/(2*k*T)) - 2*k*T);
i = i+1;
end

plot(-300:1:300, S, 'r', 'LineWidth', 2)
hold on;
xlabel('V_{QPC} [\mu V]')
ylabel('Shot Noise [A^2/Hz]')


BW = 10e6;
figure(2)
P = 10*log10(0.25*S*BW*50/1e-3);
plot(-300:1:300,P, 'b', 'LineWidth', 2)
hold on;
xlabel('V_{QPC} [\mu V]')
ylabel('P [dBm]')


figure(3)
Tn = 0.25*S*50/k;
plot(-300:1:300,Tn/1e-3, 'b', 'LineWidth', 2)
xlabel('V_{QPC} [\mu V]')
ylabel('T_{noise} [mK]')

figure(4)
plot(-300:300, sqrt(S*10e6), 'r', 'LineWidth', 2)
xlabel('V_{QPC} [\mu V]')
ylabel('Shot Noise in 10 MHz [A_{rms}]')