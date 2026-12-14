function [vout, signal_out, noise_out] = gain_stage( vin , signal, noise,gain,g2,g3)
% Simplified model of a (noiseless) gain stage.
% Parameters explanation:
% gain (dB) : amplifier gain
%applying the gain
max(vin);
HD2 = 20*log10(g2/(2*gain)*max(vin));
HD3 = 20*log10(g3/(4*gain)*max(vin)^2);
IM3 = 20*log10(3*10^(HD3/20));
vout = 10^(gain/20)*vin+(vin.^2)*g2+(vin.^3)*g3;
% vout(vout>0.5) = 0.5;
% vout(vout<-0.5) = -0.5;
signal_out = 10^(gain/20)*signal;
noise_out = 10^(gain/20) * noise;
