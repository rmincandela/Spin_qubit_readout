function plot_constellation(I,Q)
figure
l=round(length(I)*0.2);
scatter(10*I(l:end),10*Q(l:end),'r','LineWidth',1);hold on; grid on;
xlabel('I (V)'); ylabel('Q (V)');
axis([-1 1 -1 1]);
set(gca,'FontSize',12,'FontName','Arial','FontWeight','bold','LineWidth',3);
h = findall(gcf,'type','text');
set(h,'FontSize',12,'FontName','Arial','FontWeight','bold');hold on;
end