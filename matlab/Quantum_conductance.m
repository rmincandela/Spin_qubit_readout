clear all;  clc;

k = physconst('Boltzmann');
T = 250e-3; %250 mK
e = 1.60217662e-19;
hwy = 2e-3*e; %2 meV
hwx = 1e-3*e; %1 meV
h = 6.62607004e-34;
x = 5;
G(1,1) = 0;
step = 0.001e-3;
b=1;
for x = 10:10
    clear G;
    G(1,1) = 0;
    b=1;
for E = 0:step:6e-3
    m = 1;
    for n = 0:x
        Gtemp = 2*e*e/h*1/(1 + exp(-2*pi*(E*e - hwy*(n+0.5))/(hwx + k*T)));
        if m == 1
            G(m,b) = Gtemp;
        else
            G(m,b) = G(m-1,b)+Gtemp;
          
        end
        m = m+1;
    end
    b = b+1;
end


derivG = diff(G(end,:)/(2*e*e/h))/step;
plot((0:step:6e-3) , G(end, :)/(2*e*e/h))
ylim([0 , 3.5])
hold on
figure(2)
plot((0:step:6e-3-step) , derivG(end, :))
end



