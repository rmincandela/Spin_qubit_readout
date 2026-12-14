function [fbin, W, W_av_dBm, faxis] = plot_PSD(vin,t,f1,f2)
% input parameter
% t: time vector
% f1,f2 (Hz): the low and high range to plot the PSD

Navg=1; %number of averaging for the PSD
% Npts = length(vin);
% vin_trunc = vin(round(0.1 * Npts):round(0.9 * Npts));
% vin_trunc(end-mod(length(vin_trunc),Navg)+1:end)=[];
vin_trunc = vin;
Npts=length(vin_trunc);
vin_trunc=reshape(vin_trunc,[round(Npts/Navg) Navg])';
Npts=length(vin_trunc);
% create the window Hann window for fft
winfft = sqrt(2/3)*(1 - cos(2*pi*(0:Npts-1)/Npts));
%winfft = ones(1,Npts);
% frequency bin and axis
fsim=1/(t(2)-t(1)); Tsim=1/fsim;
fbin = 1/(Npts*Tsim); faxis = (0:Npts-1)*fbin - fsim/2;
% calculate the spectrum
W_av=0;
for count=1:Navg
W = fft(vin_trunc(count,:).*winfft)/Npts;
W = abs(W).^2;
W = fftshift(W);
W_av = W_av * (count-1)/count + W/count;
end
W_av_dBm=10*log10(W_av/50*1000); % [dBm]
% plotting the PSD
if f1 < faxis(1) || f2 > faxis(end)
    I1 = 1;
    I2 = length(faxis);
else
I1 = find(faxis > f1,1);
I2 = find(faxis > f2,1);
end
% figure()
plot(faxis(I1:I2)/1e9,W_av_dBm(I1:I2),'-b','LineWidth',2); hold on; grid on;

W = W_av(I1:I2);
W_av_dBm = W_av_dBm(I1:I2);
faxis = faxis(I1:I2);
% xlabel('freq [GHz]'); ylabel('Doube-Sided PSD [dBm]');
% axis([f1/1e9 f2/1e9 -140 0]);
% xticks([f1/1e9:(f2-f1)/10e9:f2/1e9]);
% set(gca,'FontSize',15,'FontName','Arial','FontWeight','bold','LineWidth',3);
% h = findall(gcf,'type','text');
% set(h,'FontSize',15,'FontName','Arial','FontWeight','bold');hold on;
end
