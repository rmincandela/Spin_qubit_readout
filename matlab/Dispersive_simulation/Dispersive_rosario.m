clear all; close all; clc;
% P1 is the probability of the electron being in the dot


global q;
global kB;
global Te;
global Ec;
global alpha;
global Cg;

% System
q = 1.602e-19;                 % Elementary charge
kB = 8.62e-5;                  % Boltzmann constant (eV)
Te = 0.1;                      % Electron temperature (K)
Ec = 15e-3;                     % Charging energy (eV)
alpha = 0.9;                   % Lever arm (V/V)
Cg = 10e-18;                    % Gate capacitance [F]

GammaZero = 2*pi*335e6;                 % Tunnel rate (rad/s)
w0 = 2*pi*335e6;                 % Excitation frequency (rad/s)
ng0 = 0.5;
V0 = -q*ng0/Cg;                % Offset voltage (V)
ngrf = 0.03;
Vmax = -q*ngrf/Cg;
tmax = 16*pi/w0;               % Simulation time (s)
Cp = 580e-15;
Q = 40;
% fs = 100*w0;
% dt = 1/fs;
% t = 0:dt:tmax;
% ng = ng0 + ngrf*sin(w0*t);
% deltaE = Ec*(1 - 2*ng);
% GammaPlus = GammaZero./(1+exp(deltaE/(kB*Te)));


% Differential equation
% syms t
count = 1;
step = 0.01;
for ng0 = 0.45:step:0.55
    
    ng = @(t)(ng0 + ngrf*sin(w0*t));
    
    deltaE =@(t)(-Ec*(1 - 2*ng(t)));
    
    GammaPlus = @(t)(GammaZero./(1+exp(deltaE(t)/(kB*Te))));
    %ode = diff(P(t),t) == GammaPlus(t) - GammaZero * P(t);
    options = odeset('RelTol', 1e-10, 'AbsTol', 1e-10, 'MaxStep', tmax / 2000);
    [t,P1] = ode45(@(t, P1) master_equation(t, P1, GammaZero, deltaE(t), kB, Te), [0 tmax], 0, options);
    phaseshift = (diff(P1)./diff(t));
    t = t(2:end);
    constfact = (pi*alpha^2*q^2*Q)./(Ec*Cp*w0*ngrf*cos(w0*t));
    phaseshift = -constfact.*phaseshift;
    GammaPlus = GammaPlus(t);
    ng = ng(t);
    Pdiss = q*deltaE(t).*(GammaZero.*P1(2:end) + GammaPlus);
    
    %Average over one cycle
    t1 = find(t<= 6*pi/w0);
    t1 = t1(end)+1;
    t2 = find(t<= 8*pi/w0);
    t2 = t2(end)+1;
    
    deltaE2 = -Ec*(1 - 2*ng0);
    gammaplus2(count) = GammaZero./(1+exp(deltaE2/(kB*Te)));
    avg_phase(count) = mean(phaseshift(t1:t2));
    avg_pdiss(count) = mean(Pdiss(t1:t2));
    count = count+1;
    
    subplot(5,1,1)
    plot(t/1e-9, ng)
    ylabel('Input signal')
    hold on
    subplot(5,1,2)
    plot(t/1e-9,P1(2:end))
    hold on
    ylabel('Probability elec in dot')
    subplot(5,1,3)
    plot(t/1e-9, GammaPlus/GammaZero)
    hold on
    ylabel('G+ / G0')
    subplot(5,1,4)
    plot(t/1e-9, Pdiss)
    hold on
    plot(t(t1:t2)/1e-9, Pdiss(t1:t2), 'LineWidth', 2)
    ylabel('Dissipated Power [W]')
    subplot(5,1,5)
    plot(t/1e-9, phaseshift)
    hold on
    plot(t(t1:t2)/1e-9, phaseshift(t1:t2), 'LineWidth', 2)
    ylabel('Phase Shift')
    xlabel('Time [ns]')
end

figure(2)
subplot(3,1,1)
plot(0.45:step:0.55, gammaplus2/GammaZero);
subplot(3,1,2)
plot(0.45:step:0.55, avg_pdiss);
subplot(3,1,3)
plot(0.45:step:0.55, avg_phase);





