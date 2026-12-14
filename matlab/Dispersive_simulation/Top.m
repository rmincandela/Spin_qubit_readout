% Cleanup
clear all;
close all;
clc;

global q;
global kB;
global Te;
global Ec;
global alpha;
global Cg;

% System
q = 1.602e-19;                 % Elementary charge [C]
kB = 8.62e-5;                  % Boltzmann constant (eV/K)
Te = 0.1;                      % Electron temperature (K)
Ec = 15e-3;                     % Charging energy (eV)
alpha = 0.92;                   % Lever arm (eV/V)
Cg = 10e-18;                    % Gate capacitance [F]
g0 = 2*pi*1e9;                 % Tunnel rate (rad/s)
w0 = 2*pi*335e6;                 % Excitation frequency (rad/s)
ng0 = 0.5;
V0 = -q*ng0/Cg;                % Offset voltage (V)
ngrf = 0.03;
Vmax = -q*ngrf/Cg;       % Excitation amplitude (V)
tmax = 10*pi/w0;               % Simulation time (s)

% Simulate
f0 = w0/2/pi;
g0 = [f0/2 f0 2*f0 2*pi*f0 22*f0];
for count = 1:length(g0)
    g0temp = g0(count);
    m = 1;
    for ng0 =0.45:0.001:0.55
        [t, P, ng, I, Pdiss, GammaPlus, Ctunn, Papprox] = simulate(ng0, ngrf, w0, g0temp, tmax);
        t1 = find(t<= 6*pi/w0);
        t1 = t1(end)+1;
        t2 = find(t<= 8*pi/w0);
        t2 = t2(end)+1;
%         P_t(m,count) = P;
        Pdiss_t(m,count) = mean(Pdiss(t1:t2));
        Papprox_t(m,count) = Papprox;
        %I_t(m, count) = I;
        %GammaPlus_t(m, count) = GammaPlus;
        %Ctunn_t(m,count) = Ctunn;
        m = m+1;
    end
    figure(1)
    plot(0.45:0.001:0.55, Pdiss_t(:,count)/1e-15, '-')
    hold on
    figure(2)
    plot(0.45:0.001:0.55, Papprox_t(:,count),'--')
    hold on
    legendcontent(count) = cellstr(num2str(g0(count)'/1e9, 'Gamma0 = %-d GHz'));

end
% ylim([-100 100])
legend((legendcontent))



%% Plots
% N = length(t);
% st = round(N/2);
% V = -q*ng/Cg;
% fprintf('Voltage (RMS): %f mV\n', rms(V(st:end)) * 1e3);
% fprintf('Current (RMS): %f pA\n', rms(I(st:end)) * 1e12);
% fprintf('Impedance    : %f MOhm\n', rms(V(st:end)) / rms(I(st:end)) / 1e6);
% fprintf('(capacitance): %f aF\n', rms(I(st:end)) / (w0 * rms(V(st:end))) * 1e18);
%
% figure(2)
% plot(t, Pdiss, 'b')
% hold on
% plot(t, V.*I, 'r')
%
% figure(3)
% Ctunn = Ctunn'./(Vmax/Ec*alpha*cos(w0*t))/w0;
% plot(t, Ctunn)
% rms(Ctunn(st:end))/1e-18
%
% figure(4)
% plot(t, V/1e-3)
% hold on
% plot(t, Pdiss/1e-15)
%
% animate(t, P, ng, I, 10/tmax, max(abs(ngrf), abs(ngrf)));







% %Calculate
% % V = DeltaV(t);
% dVdt = diff(V) ./ diff(t);
% I = -q * diff(P) ./ diff(t);
% cliplevel = mean(abs(dVdt)) / 10;
% dVdtclipped = min(dVdt, -cliplevel) .* (dVdt < 0) + max(dVdt, cliplevel) .* (dVdt > 0);
% C = I ./ dVdtclipped;
% correlated = dVdt .* I;
% power = (g0 .* P + g0 ./ (1 + exp(+1 * alpha * DeltaV(t) / kB / Te))) .* alpha .* DeltaV(t);
% averagepower = (alpha * Vmax)^2 / 2 / kB / Te / cosh(alpha * Vmax / 2 / kB / Te)^2 * g0 / (1 + g0^2 / w0^2);
% disp(averagepower);
%
% % Plot
% subplot(3, 2, 1);
% plot(t, V);
% subplot(3, 2, 2);
% %plot(t(2:end), dVdt);
% plot(t, power);
% subplot(3, 2, 3);
% plot(t, P);
% subplot(3, 2, 4);
% plot(t(2:end), I);
% subplot(3, 2, 5);
% plot(t(2:end), C); hold on;
% plot([0 tmax], [1 1] * mean(C));
% ylim([-3 5] * mean(C));
% subplot(3, 2, 6);
% plot(t(2:end), correlated); hold on;
% plot([0 tmax], [1 1] * mean(correlated));
% ylim([-1 3] * abs(mean(correlated)));
