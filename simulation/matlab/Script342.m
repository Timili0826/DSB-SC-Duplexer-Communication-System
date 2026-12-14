%% ESE 342 Design Project 1 - Section 5c Complete Verification Script
clear; clc; close all;

fs = 250e3;
start_idx = 2500; % Skip first 10 ms filter transient

% Load 4th-order Butterworth 3.4 kHz LPF (digital inside Zynq-7010 DSP)
[b, a] = butter(4, 3400 / (fs/2));

% -------------------------------------------------------------------------
% CASE 1: Nominal Real-Component Locked Link (AD9363 + BOM Front-End)
% -------------------------------------------------------------------------
df = 0; dphi = 0; phi_rms = 0.3;
out1 = sim('FinalPrj');

x1 = out1.m_in(start_idx:end);
y1 = out1.m_hat(start_idx:end);
tx1 = out1.dsb_tx(start_idx:end);

[c1, lags1] = xcorr(y1, x1, 400);
[~, idx1] = max(c1);
d1 = lags1(idx1);
if d1 >= 0, x1_al = x1(1:end-d1); y1_al = y1(1+d1:end);
else,       x1_al = x1(1-d1:end); y1_al = y1(1:end+d1); end

dc_offset_mV = mean(y1_al) * 1e3; % Residual DC from -50 dBc TX carrier leakage
nmse1 = sum((y1_al - x1_al).^2) / sum(x1_al.^2);
snr1  = 10 * log10(sum(x1_al.^2) / sum((y1_al - x1_al).^2));

% -------------------------------------------------------------------------
% CASE 2: Squaring-Loop Imperfection (15 deg BPF Detuning + 1.5 deg Jitter)
% -------------------------------------------------------------------------
df = 0; dphi = pi/12; phi_rms = 1.5;
out2 = sim('FinalPrj');
x2 = out2.m_in(start_idx:end); y2 = out2.m_hat(start_idx:end);
if d1 >= 0, x2_al = x2(1:end-d1); y2_al = y2(1+d1:end);
else,       x2_al = x2(1-d1:end); y2_al = y2(1:end+d1); end
nmse2 = sum((y2_al - x2_al).^2) / sum(x2_al.^2);
snr2  = 10 * log10(sum(x2_al.^2) / sum((y2_al - x2_al).^2));

% -------------------------------------------------------------------------
% CASE 3: Controlled Static Phase Error (60 deg -> cos(60) = 0.5, -6 dB)
% -------------------------------------------------------------------------
df = 0; dphi = pi/3; phi_rms = 0.3;
out3 = sim('FinalPrj');
x3 = out3.m_in(start_idx:end); y3 = out3.m_hat(start_idx:end);
if d1 >= 0, x3_al = x3(1:end-d1); y3_al = y3(1+d1:end);
else,       x3_al = x3(1-d1:end); y3_al = y3(1:end+d1); end
nmse3 = sum((y3_al - x3_al).^2) / sum(x3_al.^2);
snr3  = 10 * log10(sum(x3_al.^2) / sum((y3_al - x3_al).^2));

% -------------------------------------------------------------------------
% CASE 4: Controlled Frequency Offset (AD9363 Min LO Step: df = 2.4 Hz)
% -------------------------------------------------------------------------
df = 2.4; dphi = 0; phi_rms = 0.3;
out4 = sim('FinalPrj');
t_full = (0:length(out4.m_hat)-1) / fs;

% Reset workspace variables back to nominal locked state
df = 0; dphi = 0; phi_rms = 0.3;

% Print Summary Metrics for Section 5c Table
fprintf('=== SECTION 5c SIMULATION SUMMARY (Real BOM Impairments) ===\n');
fprintf('Case 1 (Locked Baseline, 0.3 deg rms) : Delay = %d samp (%.3f ms) | SNR = %.2f dB | NMSE = %.3f%% | DC Offset = %.2f mV\n', ...
    d1, d1/fs*1e3, snr1, nmse1*100, dc_offset_mV);
fprintf('Case 2 (Squaring Loop: 15 deg, 1.5 rms): SNR = %.2f dB | NMSE = %.3f%%\n', snr2, nmse2*100);
fprintf('Case 3 (Static Phase Error: 60 deg)    : SNR = %.2f dB | NMSE = %.3f%% (Amplitude scaled by cos(60)=0.5)\n', snr3, nmse3*100);

% -------------------------------------------------------------------------
% FIGURE 1: Time-Domain Waveforms (Transmitted DSB-SC & Recovered Baseband)
% -------------------------------------------------------------------------
figure('Name','Fig 5c-1: Time-Domain Waveforms','Color','w');
t_ms = (0:length(x1_al)-1)/fs*1e3;

subplot(2,1,1);
t_tx = (0:length(tx1)-1)/fs*1e3;
plot(t_tx, tx1, 'Color', [0 0.45 0.74]); grid on;
xlim([0 2]); ylim([-1.2 1.2]);
xlabel('Time (ms)'); ylabel('Amplitude (V)');
title('Transmitted 50 kHz Low-IF DSB-SC Signal (Including -50 dBc TX Carrier Leakage)');

subplot(2,1,2);
plot(t_ms, x1_al, 'k', 'LineWidth', 1.6); hold on;
plot(t_ms, y1_al, 'b--', 'LineWidth', 1.2);
xlim([0 5]); ylim([-1.3 1.3]); grid on;
xlabel('Time (ms)'); ylabel('Amplitude (V)');
legend('Original Voice Tone m(t)', sprintf('Recovered m_{hat}(t) (SNR = %.2f dB)', snr1));
title('Recovered Baseband Waveform (Real BOM Losses + 12-Bit ADC + 4th-Order LPF)');

% -------------------------------------------------------------------------
% FIGURE 2: Frequency Spectra (DSB-SC IF Spectrum & Demodulated Baseband)
% -------------------------------------------------------------------------
figure('Name','Fig 5c-2: RF/IF and Baseband Spectra','Color','w');
N = length(tx1);
f_kHz = (0:N-1)*(fs/N)/1e3;
TX_spec = 20*log10(2*abs(fft(tx1))/N + 1e-12);
RX_spec = 20*log10(2*abs(fft(y1))/N + 1e-12);

subplot(2,1,1);
plot(f_kHz(1:floor(N/2)), TX_spec(1:floor(N/2)), 'Color', [0 0.45 0.74]); grid on;
xlim([40 60]); ylim([-80 5]);
xlabel('Frequency (kHz)'); ylabel('Magnitude (dB)');
title('Transmitted DSB-SC Spectrum Around 50 kHz IF (Sidebands at 49 & 51 kHz, Leakage at 50 kHz)');

subplot(2,1,2);
plot(f_kHz(1:floor(N/2)), RX_spec(1:floor(N/2)), 'b'); grid on;
xlim([0 15]); ylim([-95 5]);
xlabel('Frequency (kHz)'); ylabel('Magnitude (dB)');
title('Demodulated Baseband Spectrum After 3.4 kHz 4th-Order Butterworth LPF');

% -------------------------------------------------------------------------
% FIGURE 3: Controlled Phase Error & Frequency Offset Response
% -------------------------------------------------------------------------
figure('Name','Fig 5c-3: Phase Error & Frequency Offset Response','Color','w');

subplot(2,1,1);
plot(t_ms, x1_al, 'k', 'LineWidth', 1.5); hold on;
plot(t_ms, y2_al, 'm--', 'LineWidth', 1.2);
plot(t_ms, y3_al, 'r:', 'LineWidth', 1.4);
xlim([0 5]); ylim([-1.3 1.3]); grid on;
xlabel('Time (ms)'); ylabel('Amplitude (V)');
legend('Original m(t)', sprintf('15^\\circ BPF Detuning (SNR = %.2f dB)', snr2), ...
       sprintf('60^\\circ Static Phase Error (cos 60^\\circ = 0.5)', snr3));
title('Effect of Controlled Carrier Phase Offset on Coherent Demodulation');

subplot(2,1,2);
plot(t_full, out4.m_hat, 'Color', [0.85 0.33 0.10]); grid on;
xlim([0 0.5]); ylim([-1.3 1.3]);
xlabel('Time (s)'); ylabel('Amplitude (V)');
title('Effect of Uncompensated 2.4 Hz Frequency Offset (AD9363 Min LO Step) -> Beat Fading');