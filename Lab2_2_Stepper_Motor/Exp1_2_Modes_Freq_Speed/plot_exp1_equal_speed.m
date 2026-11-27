% Exp 1 analysis (offline, no motor): compare drive modes at the SAME speed.
% STEP f = 200*n Hz gives 2*pi rad/s (60 rpm) in every mode.
clear; clc; close all;
run_dir = fullfile(fileparts(mfilename('fullpath')), 'run1');
S = load(fullfile(run_dir, 'exp1_2_timeseries.mat'));
Ts = 1e-3;  w_target = 2*pi;
rows = {};
figure('Color', 'w', 'Position', [50 50 1100 800]);
for a = 1:numel(S.mode_idx_run)
    m = S.mode_idx_run(a);  n = S.mode_n(m);
    b = find(S.f_run == S.N0 * n);
    assert(~isempty(b), 'no data at %d Hz', S.N0 * n);
    sd = nan(1, S.num_trials);  mu = sd;
    for t = 1:S.num_trials
        w  = S.ts_w{a, b, t};                                             % raw signed speed
        w  = w * sign(mean(w(1500:end)));                                 % make direction positive
        ss = w(1500:end);
        mu(t) = mean(ss);  sd(t) = std(ss);
    end
    assert(abs(mean(mu) - w_target) / w_target < 0.05, 'mode %s did not reach target', S.mode_names{m});
    rows(end+1, :) = {S.mode_names{m}, S.f_run(b), mean(mu), mean(sd)}; %#ok<SAGROW>
    w = S.ts_w{a, b, 1};  w = w * sign(mean(w(1500:end)));
    tt = (0:numel(w)-1) * Ts;
    subplot(3, 2, a); hold on; grid on;
    plot(tt, w, 'b');
    yline(w_target, 'r--');
    xlim([1.5 1.7]); ylim([-40 50]);
    title(sprintf('%s step, STEP = %d Hz, SD = %.2f rad/s', S.mode_names{m}, S.f_run(b), mean(sd)));
    xlabel('t (s)'); ylabel('\omega (rad/s)');
end
sgtitle('Same speed (2\pi rad/s): blue = raw 1 ms speed, red = target');
exportgraphics(gcf, fullfile(run_dir, 'Exp1_equal_speed.png'), 'Resolution', 200);
T = cell2table(rows, 'VariableNames', {'Mode', 'STEP_Hz', 'w_mean', 'w_sd_raw'});
disp(T);
writetable(T, fullfile(run_dir, 'Exp1_ripple_equal_speed.xlsx'));
