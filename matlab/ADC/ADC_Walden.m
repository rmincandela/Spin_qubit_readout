clear all; clc; close all
%load ADC_Walden

% Specifications of the system
Fsamp = logspace(2, 12, 1000)';
fcorn = 3e8;
Env = 1.18*sqrt(1+(Fsamp/fcorn).^2);

fstart = 500e6;
BWq = 40e6;
ENOB = 6;
nq = Fsamp/2/BWq;
nq_bandpass = Fsamp/(2*BWq) - fstart/BWq;
Power = Env*1e-15.*Fsamp.*2^ENOB;
Pqubit = Power./nq;
Pqubit_single = Pqubit(57);

Pqubit_bandpass = Power./nq_bandpass;
[x,k] = find(isinf(Pqubit_bandpass));
Pqubit_bandpass(Pqubit_bandpass<0) = 0;
Pqubit_bandpass(x) = 0;
[a,b] = find(Pqubit_bandpass(nq_bandpass<= 1));
Pqubit_bandpass_single = Pqubit_bandpass(a(end)+1);

%Plot of FoM_W
subplot(2,1,1)

loglog(Fsamp, Env, 'b');


fig = gcf;
set(gca, 'LineWidth', 3)
set(gca, 'FontWeight', 'bold')
set(findall(gcf,'Type','Line'),'LineWidth',3)
set(findall(gcf,'Type','text'),'FontSize',30)
set(findall(gcf,'Type','text'),'FontWeight','bold')
set(findall(gcf, 'Type', 'text'),'Fontname','Arial narrow')
set(gca,'Fontname','Arial narrow');
set(findall(gcf,'Type','Line'),'MarkerSize',20)
set(gca, 'FontSize', 30)
set(gca, 'XColor', 'k')
set(gca, 'YColor', 'k')
xlabel('f_s [Hz]')
ylabel('FoM_W [fJ/convStep]')


%Plot Power vs Fsampling
subplot(2,1,2)
loglog(Fsamp, Power/1e-6, 'r');

fig = gcf;
set(gca, 'LineWidth', 3)
set(gca, 'FontWeight', 'bold')
set(findall(gcf,'Type','Line'),'LineWidth',3)
set(findall(gcf,'Type','text'),'FontSize',30)
set(findall(gcf,'Type','text'),'FontWeight','bold')
set(findall(gcf, 'Type', 'text'),'Fontname','Arial narrow')
set(gca,'Fontname','Arial narrow');
set(findall(gcf,'Type','Line'),'MarkerSize',20)
set(gca, 'FontSize', 30)
set(gca, 'XColor', 'k')
set(gca, 'YColor', 'k')
xlabel('f_s [Hz]')
ylabel('Power [\mu W]')

% %Plot P_qubit vs Fsampling
% 
% subplot(3,1,3)
% loglog(Fsamp, Pqubit_single/1e-6, 'r--');
% hold on
% loglog(Fsamp, Pqubit/1e-6, 'b');
% ylabel('Pqubit [\mu W]')
% % p = [2443 -83 918 984];
% % set(0, 'DefaultFigurePosition', p)
% 
% % Plot P_qubit vs number of qubits
% fig = gcf;
% set(gca, 'LineWidth', 3)
% set(gca, 'FontWeight', 'bold')
% set(findall(gcf,'Type','Line'),'LineWidth',3)
% set(findall(gcf,'Type','text'),'FontSize',30)
% set(findall(gcf,'Type','text'),'FontWeight','bold')
% set(findall(gcf, 'Type', 'text'),'Fontname','Arial narrow')
% set(gca,'Fontname','Arial narrow');
% set(findall(gcf,'Type','Line'),'MarkerSize',20)
% set(gca, 'FontSize', 30)
% set(gca, 'XColor', 'k')
% set(gca, 'YColor', 'k')
% xlabel('f_s [Hz]')

% Plot Pqubit vs number of qubits
figure(2)

loglog([nq(1) nq(end)], [Pqubit_single/1e-6 Pqubit_single/1e-6], 'b--');
hold on
loglog(nq, Pqubit/1e-6, 'b');
loglog(nq_bandpass, Pqubit_bandpass/1e-6, 'r');
loglog([nq_bandpass(639) nq_bandpass(end)], [Pqubit_bandpass_single/1e-6 Pqubit_bandpass_single/1e-6], 'r--');
ylabel('P_{qubit} [\mu W]')
xlabel('# qubits')
xlim([1 1e5])

fig = gcf;
set(gca, 'LineWidth', 3)
set(gca, 'FontWeight', 'bold')
set(findall(gcf,'Type','Line'),'LineWidth',3)
set(findall(gcf,'Type','text'),'FontSize',30)
set(findall(gcf,'Type','text'),'FontWeight','bold')
set(findall(gcf, 'Type', 'text'),'Fontname','Arial narrow')
set(gca,'Fontname','Arial narrow');
set(findall(gcf,'Type','Line'),'MarkerSize',20)
set(gca, 'FontSize', 30)
set(gca, 'XColor', 'k')
set(gca, 'YColor', 'k')
set(gca,'xtick',logspace(0,5,6))
set(gca, 'XTickLabel', (get(gca, 'XTick')))
yticks(logspace(0,5,6))
% p = [1442 -83 1000 984];
% set(0, 'DefaultFigurePosition', p)
legend('One ADC per channel', 'One ADC for all channels w/ downconversion', 'One ADC for all channels w/o downconversion', 'One ADC per channel w/o downconversion', 'Location', 'northwest')
grid on;
title('Based on FoM_W')