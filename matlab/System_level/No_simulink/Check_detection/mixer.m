function [vout, signal_out, noise_out] = mixer(vin, signal, noise,v_LOI,gain)
% Simplified model of a (noiseless) gain stage.
% Parameters explanation:
% gain (dB) : mixer gain
% v_LOI, v_LOQ : LO signals (I/Q)
% vin : RF input
% vout_I, vout_Q : output I/Q signals
%applying down-conversion and the gain
vout = vin .* v_LOI * 10^(gain/20);
signal_out = signal .* v_LOI * 10^(gain/20);
noise_out = noise .* v_LOI * 10^(gain/20);
end