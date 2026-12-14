function [vout, signal_out, noise_out] = gain_stage( vin , signal, noise,gain)
% Simplified model of a (noiseless) gain stage.
% Parameters explanation:
% gain (dB) : amplifier gain
%applying the gain
vout = 10^(gain/20) * vin;
signal_out = 10^(gain/20) * signal;
noise_out = 10^(gain/20) * noise;
end