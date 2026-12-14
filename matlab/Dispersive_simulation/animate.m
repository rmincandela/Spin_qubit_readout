function animate(t, P, ng, I, slowmotion, lim)

global q;
global kB;
global Te;
global Ec;
global alpha;
global Cg;


V = -q*ng/Cg;
h = figure(1);
h.Position = [512 208 903 699];
subplot(2, 2, [1 3]);
E = linspace(-5*lim*Ec, 5*lim*Ec);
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
p2 = plot([1.2 1.8], [DeltaE, DeltaE] - Ec/15, 'k', 'linewidth', 4);
p3 = plot([1.5 1.5], [DeltaE - Ec/15, DeltaE - 2*Ec], 'k', 'linewidth', 4);
p4 = plot([1.2 1.8], [DeltaE, DeltaE] + Ec, 'k', 'linewidth', 2);
p5 = plot(0.5, 0, 'd');
title('Energy diagram');
ylabel('Detuning (eV)');
subplot(4, 2, 2);
p6 = plot(0, 0);
xlim([0 max(t)*1e9]);
ylim([-1 1] * max(abs(V - (-q*0.5/Cg))) * 1e3);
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
    DeltaE = Ec - 2*Ec*ng(i);
    p1.YData = [DeltaE, DeltaE];
    p2.YData = [DeltaE, DeltaE] - Ec/15;
    p3.YData = [DeltaE - Ec/15, DeltaE - 2*Ec];
    p4.YData = [DeltaE, DeltaE] + Ec;
    p5.XData = 0.5 + P(i);
    p5.YData = P(i) * DeltaE;
    p6.XData = [p6.XData, t(i) * 1e9];
    p6.YData = [p6.YData, (V(i) - (-q*0.5/Cg)) * 1e3];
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
