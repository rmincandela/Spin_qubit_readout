clear all; clc; close all;
colormap = ['r','b','g','k'];
signal_dBm = -125;   
noise_dBmHz = -201;
amp_SET = sqrt((10^(signal_dBm/10)*1e-3)*100);   %[Vpeak]
Vpp = amp_SET;
BW_noise = logspace(4,8,100);
BER = [1e-3 1e-4 1e-5 1e-6]
for m = 1:length(BER)
for i = 1:length(BW_noise)

sigma_SET = (sqrt((10^(noise_dBmHz/10)*1e-3)*50))*sqrt(BW_noise(i));%*sqrt(fs/BW_noise))^1; %[Vrms]

sigma_tot = Vpp/(2*qfuncinv(BER(m)));
sigma_LNA2 = sigma_tot^2-sigma_SET^2;
Nres = 4*1.38e-23*50*290;    %Resistor noise

Tn(i) = 290*sigma_LNA2/((Nres/4)*BW_noise(i));
end
% semilogx(BW_noise, Tn,'color', colormap(m), 'Linewidth',2)
% hold on
end
% plot([BW_noise(1) BW_noise(end)],[1 1],'k--', 'Linewidth',2)
% plot([762e3 762e3],[0 100],'k--', 'Linewidth',2)
% xlabel('Bandwidth qubit [Hz]')
% ylabel('T_{noise} system [K]')
% ylim([0 100])
% grid on;
% legend('BER = 1e-3 --> 99.9%','BER = 1e-4 --> 99.99%','BER = 1e-5 --> 99.999%','BER = 1e-6 --> 99.9999%')


%%

BW_noise = [1e7:1e6:1e7];
Tn = 0:0.1:0;
for m = 1:length(BW_noise)
for i = 1:length(Tn)
sigma_SET = sqrt((10^(noise_dBmHz/10)*1e-3)*50)*sqrt(BW_noise(m));%*sqrt(fs/BW_noise))^1; %[Vrms]
sigma_LNA = sqrt(Tn(i)/290*(Nres/4)*(BW_noise(m)));
sigma = sqrt(sigma_SET^2 + sigma_LNA^2);
BER2(i) = qfunc(Vpp/2/sigma)
SNR = 20*log10(Vpp/2/sigma) - 3
end
% figure(2)
% plot(Tn, BER2, 'o--','Linewidth',2)
% ylabel('BER [-]')
% xlabel('T_{noise} system [K]')
% hold on
end