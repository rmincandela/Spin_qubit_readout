% Plot RO errors
clear all; close all; clc;
load Workspace_Tn_500ns.mat
plot(0:0.5:7, 1-BER, 'ro')
hold on
clear all; 
load Workspace_Tn_50ns.mat
plot(0:0.5:7, 1-BER, 'bd')

xlabel('Tn LNA [K]')
ylabel('Readout success')

figure(1)
fig = gcf;
grid on
%fig.PaperUnits = 'centimeters';
%fig.OuterPosition = [0 0 6*4 6*4]; %6-10 or 8-14      width height
set(findall(gca,'Type','Line'), 'LineWidth', 2)
set(findall(gca,'Type','text'), 'FontWeight', 'bold')
% set(gca, 'YMinorGrid', 'off')
set(findall(gcf,'Type','Line'),'LineWidth',2)
set(findall(gcf,'Type','text'),'FontSize',20)
set(findall(gcf,'Type','text'),'FontWeight','bold')
set(findall(gcf, 'Type', 'text'),'Fontname','Arial narrow')
set(findall(gca,'Type', 'text'),'Fontname','Arial narrow');
%set(findall(gcf,'Type','Line'),'MarkerSize',40)
set(findall(gca,'Type', 'text'), 'FontSize', 20)
set(gca, 'XColor', 'k')
set(gca, 'YColor', 'k')