clear all; clc; close all;
load SNR_ADC_HEMT_05K
BW_new = 10e3:10e3:10e6;
for m = 1:length(SNR_ADC_dB)
    for i = 1:length(BW_new)
        SNR_new(i,m) = SNR_ADC_dB(m) + 10*log10(10e6./BW_new(i));
    end
    plot(BW_new, SNR_new(:,m))
    hold on
end
plot([10e3 10e6],[12 12], 'r--'); grid on;
xlabel('Qubit BW [Hz]')
ylabel('output SNR [dB]')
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


