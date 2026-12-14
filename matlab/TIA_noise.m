close all; 
clear all; clc;


BW = 10e6;                   %BW of integration of the noise
AdB = 100;                  %Openloop gain of the TIA
A = 10^(AdB/20);
k = physconst('Boltzmann');
T = 4;                      %Temperature of thermal noise
gm = 100e-3;            %gm of input diff pair of TIA
Rh0 = 100e3;                %DC resistance of the SET
Rf = 10e6;                  %Input impedance of TIA: Rf/A
% Rh = Rh0/sqrt(1+w^2*Rh0*C);
SinH =16e-15^2;             %1.7 pA/rtHz with gm HEMT = 10 mS or 16 fA/rtHz with no HEMT
m = 1;
n = 1;


signal0 = 106e-12;          %signal out from SET. Multiply by 3e3*10e-3 to see signal at output of HEMT
C0 = logspace(-12,-12,1);   %values of wire capacitance
w = logspace(1,10,1000);    %Omega (rad/s) to look at the noise vs frequency
for j = 1:length(C0)
    m = 1;
    for z = 1:length(w)
        w0 = w(z);
        C = C0(j);
        Rh = Rh0./(1+1i*w0*Rh0*C);
%         Rh = Rh0;
        Zin = Rf/A;
        VnRf = 4*k*T*Rf;
%VnRf = 0;
        Vpn = 4*k*T./gm;
        Vnn = 4*k*T./gm;
        Vout(m,n) = VnRf + (Vpn+Vnn)*((Rf+Rh)./Rh)^2 + (Rf*Rh./(Zin+Rh))^2*SinH;
        Iintot(m,n) = Vout(m,n).*((Zin+Rh)./Rh/Rf)^2;
        IinRf(m,n) = VnRf.*((Zin+Rh)./Rh/Rf)^2;
        IinSET(m,n) = (Rf*Rh./(Zin+Rh))^2.*SinH.*((Zin+Rh)./Rh/Rf)^2;
        IinTIA(m,n) = (Vpn+Vnn)*((Rf+Rh)./Rh)^2.*((Zin+Rh)./Rh/Rf)^2;
        
        m = m+1;
    end
    n = n+1;
end
% gm = 100e-6:100e-6:1e-2;
% Zin = 1:1:500;
% C = 1e-12:1e-12:100e-12;
% % w = 0:10e3:100e6;
% figure(1)
% loglog(w/2/pi, 20*log10(abs(signal0./sqrt(Iintot(:,1:1:end)*(BW)))), 'LineWidth', 2)
% % colorbar('southoutside')
% xlabel('Frequency [Hz]');
% ylabel('SNR TIA [dB]');
% array = C0;
% legendcontent = cellstr(num2str(array', 'C=%-d'));
% legend((legendcontent))
% 
% figure(2)
% subplot(2,1,1)
% loglog(w/2/pi, 20*log10(abs(Vout(:,1))),'--', 'LineWidth', 2)
% subplot(2,1,2)
% loglog(w/2/pi, 20*log10(abs(VnRf +(Vpn+Vnn).*(1+1i*w.*1e-12.*Rf).^2)),'-', 'LineWidth', 2)

% figure(3)
loglog(w/2/pi, (abs(IinRf(:,1:1:end))),'ro', 'LineWidth', 2)
hold on
loglog(w/2/pi, (abs((IinSET(:,1:1:end)))),'b', 'LineWidth', 2)
loglog(w/2/pi, (abs((IinTIA(:,1:1:end)))),'m', 'LineWidth', 2)
loglog(w/2/pi, abs(IinTIA(:,1:1:end)+IinSET(:,1:1:end)+IinRf(:,1:1:end)),'gd', 'LineWidth', 2)
loglog([w(1)/2/pi w(end)/2/pi], [signal0^2/BW signal0^2/BW],'k-', 'LineWidth', 2)
ylim([0 50e-15^2])
xlabel('Frequency [Hz]');
ylabel('Input-referred noise [A^2/Hz]');
legend('Rf', 'SET', 'TIA', 'All together', 'Signal')
grid on
% xt = [1e2];
% yt = [-80];
% str = sprintf('Zin = %d \n Rf = %d \n Noise BW = %d \n Input gm = %d \n Open loop gain = %d \n Input Signal = %d \n Rh0 = %d \n',Rh0);
% text(xt,yt,str)