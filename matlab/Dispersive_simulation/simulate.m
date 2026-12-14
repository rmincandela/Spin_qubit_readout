function [t, P, ng, I, Pdiss, GammaPlus, Ctunn, Papprox] = simulate(ng0, ngrf, w0, g0, tmax)

global q;
global kB;
global Te;
global alpha;
global Ec;

% Solve the system
Vmax = -q*ngrf/(10e-18);
%     ng0 = 0;
Delta_ng = @(t)(ng0 + ngrf * sin(w0 * t));
DeltaE = @(t) (Ec - 2*Ec*Delta_ng(t));
options = odeset('RelTol', 1e-9, 'AbsTol', 1e-9, 'MaxStep', tmax / 2000);
[t, P] = ode45(@(t, P) master_equation(t, P, g0, DeltaE(t), kB, Te), [0 tmax], 0, options);

% Determine the quantities of interest
t1 = find(t<= 6*pi/w0);
t1 = t1(end)+1;
t2 = find(t<= 8*pi/w0);
t2 = t2(end)+1;

Papprox = integral(DeltaE,t(t1), t(t2))/abs(t(t2) - t(t1));
I = -q * diff(P) ./ diff(t);  % Ampere
Ctunn = (alpha*I)';
P = P(2:end);
t = t(2:end);
ng = Delta_ng(t);
DeltaE = DeltaE(t);
GammaPlus = (g0 / (1 + exp(+1 * DeltaE / kB / Te)))';
Pdiss = DeltaE.*(g0*P + GammaPlus)*q;       % [W]
%Papprox = (q*Vmax*alpha)^2/(2*kB*Te)*1./((cosh(DeltaE(1)/(2*kB*Te))).^2).*g0/(1+g0^2/w0^2);

end