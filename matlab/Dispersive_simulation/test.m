function test ()

    % Cleanup
    clear all;
    close all;
    clc;

    global q;
    global kB;
    global Te;
    global Ec;
    global alpha;

    % System
    q = 1.602e-19;                 % Elementary charge
    kB = 8.62e-5;                  % Boltzmann constant (eV)
    Te = 0.1;                      % Electron temperature (K)
    Ec = 4e-3;                     % Charging energy (eV)
    alpha = 0.05;                  % Lever arm (eV/V)
    g0 = 2*pi*20e9;                 % Tunnel rate (rad/s)
    w0 = 2*pi*335e6;                 % Excitation frequency (rad/s)
    V0 = -0.0 * Ec / alpha;        % Offset voltage (V)
    Vmax = 0.05 * Ec / alpha;       % Excitation amplitude (V)
    tmax = 16*pi/w0;               % Simulation time (s)

    % Simulate
    f0 = w0/2/pi;
g0 = [f0/2 f0 2*f0 2*pi*f0 22*f0];
for count = 1:length(g0)
    g0temp = g0(count);
    m = 1;
    for V0 =(-0.15:0.001:0.15)*Ec/alpha
        [t, P, V, I, Pdiss] = simulate(V0, Vmax, w0, g0temp, tmax);
        t1 = find(t<= 12*pi/w0);
        t1 = t1(end)+1;
        t2 = find(t<= 14*pi/w0);
        t2 = t2(end)+1;
%         P_t(m,count) = P;
        Pdiss_t(m,count) = mean(Pdiss(t1:t2));
        %Papprox_t(m,count) = Papprox;
        %I_t(m, count) = I;
        %GammaPlus_t(m, count) = GammaPlus;
        %Ctunn_t(m,count) = Ctunn;
        m = m+1;
    end
    figure(1)
    plot(-0.15:0.001:0.15, Pdiss_t(:,count)/1e-15, '-')
    hold on
%     figure(2)
%     plot(0.45:0.001:0.55, Papprox_t(:,count)/1e-15,'--')
%     hold on
    legendcontent(count) = cellstr(num2str(g0(count)'/1e9, 'Gamma0 = %-d GHz'));

end
ylim([-100 100])
legend((legendcontent))
%     [t, P, V, I, Pdiss] = simulate(V0, Vmax, w0, g0, tmax);
%     N = length(t);
%     st = round(N/2);
%     fprintf('Voltage (RMS): %f mV\n', rms(V(st:end)) * 1e3);
%     fprintf('Current (RMS): %f pA\n', rms(I(st:end)) * 1e12);
%     fprintf('Impedance    : %f MOhm\n', rms(V(st:end)) / rms(I(st:end)) / 1e6);
%     fprintf('(capacitance): %f aF\n', rms(I(st:end)) / (w0 * rms(V(st:end))) * 1e18);
    %animate(t, P, V, I, 5/tmax, max(abs(V0 + Vmax), abs(-V0 + Vmax)) / Ec * alpha);

end

function [t, P, V, I, Pdiss] = simulate(V0, Vmax, w0, g0, tmax)

    global q;
    global kB;
    global Te;
    global alpha;

    % Solve the system
    DeltaV = @(t)(V0 + Vmax * sin(w0 * t));
    options = odeset('RelTol', 1e-6, 'AbsTol', 1e-9, 'MaxStep', tmax / 100);
    [t, P] = ode23(@(t, P) master_equation(t, P, g0, alpha * DeltaV(t), kB, Te), [0 tmax], 0, options);

    % Determine the quantities of interest
    I = -q * diff(P) ./ diff(t);
    P = P(2:end);
    t = t(2:end);
    V = DeltaV(t);
    GammaPlus = (g0 / (1 + exp(+1 * alpha*V / kB / Te)))';
    Pdiss = alpha*V.*(g0*P + GammaPlus)*q;       % [W]
    %Papprox = (q*Vmax*alpha)^2/(2*kB*Te)*1./((cosh(DeltaE(1)/(2*kB*Te))).^2).*g0/(1+g0^2/w0^2);
    
    
end

function animate(t, P, V, I, slowmotion, lim)

    global kB;
    global Te;
    global Ec;
    global alpha;
    
    h = figure(1);
    h.Position = [512 208 903 699];
    subplot(2, 2, [1 3]);
    E = linspace(-3*lim*Ec, 4*lim*Ec);
    z = 1 ./ (1 + exp(+1 * E / kB / Te));
    z = repmat(z, 2, 1);
    imagesc(1 - z', 'XData', [1/4 3/4], 'YData', [min(E) max(E)]);
    set(gca, 'YDir', 'normal');
    colormap gray;
    hold on;
    plot([1 1], [min(E) max(E)], 'k', 'linewidth', 2);
    plot([2 2], [min(E) max(E)], 'k', 'linewidth', 2);
    xlim([0 2]);
    ylim([min(E) max(E)]);
    DeltaE = 0;
    p1 = plot([1.2 1.8], [DeltaE, DeltaE], 'k', 'linewidth', 2);
    p2 = plot([1.2 1.8], [DeltaE, DeltaE] - Ec/5, 'k', 'linewidth', 4);
    p3 = plot([1.5 1.5], [DeltaE - Ec/5, DeltaE - 2*Ec], 'k', 'linewidth', 4);
    p4 = plot([1.2 1.8], [DeltaE, DeltaE] + Ec, 'k', 'linewidth', 2);
    p5 = plot(0.5, 0, 'o');
    title('Energy diagram');
    ylabel('Detuning (eV)');
    subplot(4, 2, 2);
    p6 = plot(0, 0);
    xlim([0 max(t)*1e9]);
    ylim([-1 1] * max(abs(V)) * 1e3);
    title('Excitation voltage');
    xlabel('Time (ns)');
    ylabel('Voltage (mV)');
    subplot(4, 2, 4);
    p7 = plot(0, 0);
    xlim([0 max(t)*1e9]);
    ylim([-1 1] * max(abs(I)) * 1e12);
    title('Gate current');
    xlabel('Time (ns)');
    ylabel('Current (pA)');
    subplot(2, 2, 4);
    plot(lim*[-Ec, Ec], [0, 1], 'k:'); hold on;
    plot(lim*[Ec, -Ec], [0, 1], 'k:');
    p8 = plot(0, 0.5, '-');
    p9 = plot(0, 0.5, 'o');
    title('Cycle diagram');
    xlabel('Detuning (eV)');
    for i=1:length(t)
        DeltaE = alpha * V(i);
        p1.YData = [DeltaE, DeltaE];
        p2.YData = [DeltaE, DeltaE] - Ec/5;
        p3.YData = [DeltaE - Ec/5, DeltaE - 2*Ec];
        p4.YData = [DeltaE, DeltaE] + Ec;
        p5.XData = 0.5 + P(i);
        p5.YData = P(i) * DeltaE;
        p6.XData = [p6.XData, t(i) * 1e9];
        p6.YData = [p6.YData, V(i) * 1e3];
        p7.XData = [p7.XData, t(i) * 1e9];
        p7.YData = [p7.YData, I(i) * 1e12];
        p8.XData = [p8.XData, DeltaE];
    	eq1 = (DeltaE + lim*Ec) / (2*lim*Ec);
        y = P(i) * eq1 + (1 - P(i)) * (1 - eq1);
        p8.YData = [p8.YData, y];
        p9.XData = DeltaE;
        p9.YData = y;
        if (i ~= length(t))
            pause((t(i+1) - t(i)) * slowmotion);
        end
    end
    
end

function dP = master_equation(~, P, GammaZero, DeltaE, kB, T)

    % Master equation with Fermi's golden rule
    GammaPlus = GammaZero / (1 + exp(+1 * DeltaE / kB / T));
    dP = GammaPlus - GammaZero * P;
    
end

% Calculate
% V = DeltaV(t);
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
