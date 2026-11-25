% =========================================================================
% exp6_fft_lpf_bode.m
% Exp 6: FFT ของสัญญาณความเร็ว ω, ออกแบบ Low-Pass Filter, Bode plot
% อ่านข้อมูลจาก Exp4_PWM_Control\exp4_timeseries.mat (ไม่ต้องรันมอเตอร์)
% Ts = 0.001 s (fs = 1000 Hz) ตามการตั้งค่า Simulink -> Nyquist = 500 Hz
% =========================================================================
clear; close all; clc;

repo_dir = fullfile(fileparts(mfilename('fullpath')), '..');
mat_file = fullfile(repo_dir, 'Exp4_PWM_Control', 'exp4_timeseries.mat');
if ~isfile(mat_file)
    error('ไม่พบไฟล์ %s (รัน exp4_pwm_sweep ก่อน)', mat_file);
end
load(mat_file, 'w_ts_all', 'pwm_freqs', 'duty_steps', 'num_trials');

out_dir = fullfile(fileparts(mfilename('fullpath')), 'run2');   % run1 ไม่ถูกเขียนทับ
if ~isfolder(out_dir), mkdir(out_dir); end
Ts = 0.001;                   % คาบสุ่มตัวอย่าง (s)
fs = 1 / Ts;
duty_fft = 50;                % duty ที่ใช้วิเคราะห์ FFT (%)
fc = 10;                      % cut-off ของ LPF (Hz) — ปรับได้
d_idx = find(duty_steps == duty_fft, 1);

% ---- 1) FFT ของสัญญาณ ω ที่แต่ละความถี่ PWM -------------------------------
figure('Name', 'Exp 6: FFT of speed', 'Color', 'w', 'Position', [100 100 1000 700]);
for f_idx = 1:numel(pwm_freqs)
    x = w_ts_all{f_idx, d_idx, 1};
    x = x(:) - mean(x(:));                  % ตัด DC ออก
    N = numel(x);
    X = fft(x);
    P1 = abs(X / N);
    P1 = P1(1:floor(N/2)+1);
    P1(2:end-1) = 2 * P1(2:end-1);
    f_axis = fs * (0:floor(N/2)) / N;

    subplot(numel(pwm_freqs), 1, f_idx);
    plot(f_axis, P1, 'LineWidth', 1.5); grid on;
    xlabel('Frequency (Hz)'); ylabel('|\Omega(f)|');
    title(sprintf('FFT of \\omega at PWM %d Hz, duty %d %%', pwm_freqs(f_idx), duty_fft));
    xlim([0, fs/2]);
    [~, im] = max(P1(2:end)); im = im + 1;
    text(f_axis(im), P1(im), sprintf('  peak %.1f Hz', f_axis(im)), 'FontSize', 9);
end
exportgraphics(gcf, fullfile(out_dir, 'Exp6_FFT_speed.png'), 'Resolution', 300);

% ---- 2) LPF ลำดับ 1 และ Bode plot ----------------------------------------
wc = 2*pi*fc;
Hs = tf(wc, [1 wc]);                          % H(s) = wc / (s + wc)
f_bode = logspace(-1, 4.3, 600);                % Hz
Hf     = squeeze(freqresp(Hs, 2*pi*f_bode));
f_mark = [pwm_freqs(:)'];                        % 200, 2000, 10000 Hz
Hm     = squeeze(freqresp(Hs, 2*pi*f_mark));
figure('Name', 'Exp 6: Bode plot', 'Color', 'w', 'Position', [100 100 900 650]);
subplot(2,1,1);
semilogx(f_bode, 20*log10(abs(Hf)), 'b', 'LineWidth', 1.5); hold on; grid on;
semilogx(f_mark, 20*log10(abs(Hm)), 'ro', 'MarkerFaceColor', 'r');
for k = 1:numel(f_mark)
    text(f_mark(k), 20*log10(abs(Hm(k))), sprintf('  %g Hz: %.1f dB', f_mark(k), 20*log10(abs(Hm(k)))), 'FontSize', 9);
end
xline(fc, '--k', sprintf('f_c = %g Hz', fc)); ylabel('Magnitude (dB)');
title(sprintf('Bode plot of first-order LPF, f_c = %.1f Hz', fc));
subplot(2,1,2);
semilogx(f_bode, angle(Hf)*180/pi, 'b', 'LineWidth', 1.5); grid on;
xline(fc, '--k'); xlabel('Frequency (Hz)'); ylabel('Phase (deg)');
exportgraphics(gcf, fullfile(out_dir, 'Exp6_Bode_LPF.png'), 'Resolution', 300);

% ---- 3) ผลการกรองก่อน-หลังที่แต่ละความถี่ PWM -----------------------------
a = 1 - exp(-wc * Ts);                        % discrete first-order filter
figure('Name', 'Exp 6: Filter effect', 'Color', 'w', 'Position', [100 100 1000 700]);
for f_idx = 1:numel(pwm_freqs)
    x = w_ts_all{f_idx, d_idx, 1};
    x = x(:);
    y = filter(a, [1 -(1-a)], x);            % y[n] = a x[n] + (1-a) y[n-1]
    t = (0:numel(x)-1)' * Ts;
    subplot(numel(pwm_freqs), 1, f_idx);
    plot(t, x, 'Color', [0.6 0.6 0.6], 'LineWidth', 1); hold on;
    plot(t, y, 'b-', 'LineWidth', 1.8); grid on;
    xlabel('Time (s)'); ylabel('\omega (rad/s)');
    legend('raw', sprintf('LPF f_c = %.1f Hz', fc), 'Location', 'best');
    title(sprintf('Filter effect, PWM %d Hz, duty %d %%', pwm_freqs(f_idx), duty_fft));
end
exportgraphics(gcf, fullfile(out_dir, 'Exp6_filter_effect.png'), 'Resolution', 300);

% ---- 4) เทียบ fc หลายค่า: ripple ที่เหลือ vs lag (steady state t > 0.5 s) -----
fc_list = [2 5 10 20];
x0 = w_ts_all{1, d_idx, 1}(:);                    % PWM 200 Hz (เห็น ripple จริง)
ss = (0:numel(x0)-1)' * Ts > 0.5;
rows = zeros(numel(fc_list), 4);
for k = 1:numel(fc_list)
    wck = 2*pi*fc_list(k);
    ak  = 1 - exp(-wck * Ts);
    yk  = filter(ak, [1 -(1-ak)], x0);
    rows(k,:) = [fc_list(k), std(x0(ss)), std(yk(ss)), 1000/wck];   % tau in ms
end
T = array2table(rows, 'VariableNames', {'fc_Hz', 'std_raw', 'std_filtered', 'tau_ms'});
disp('--- PWM 200 Hz, duty 50 %: residual ripple vs lag ---'); disp(T);
writetable(T, fullfile(out_dir, 'Exp6_fc_sweep.csv'));
fprintf('>> |H| at PWM freqs (fc=%g Hz): %s dB\n', fc, mat2str(20*log10(abs(Hm(:)')), 3));

fprintf('>> บันทึก Exp6_FFT_speed.png, Exp6_Bode_LPF.png, Exp6_filter_effect.png แล้ว\n');
fprintf('>> LPF: f_c = %.1f Hz, Ts = %.4f s, Nyquist = %.0f Hz\n', fc, Ts, fs/2);
