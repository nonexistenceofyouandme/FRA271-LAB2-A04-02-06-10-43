% Offline check of Exp 4 (no motor): commanded vs measured speed for every run,
% x axis = commanded speed, so all accelerations can be compared. Circle = detected loss.
clear; clc; close all;
run_dir = fullfile(fileparts(mfilename('fullpath')), 'run1');
S = load(fullfile(run_dir, 'exp4_data.mat'));
cols = lines(3);
figure('Color', 'w', 'Position', [30 30 1500 1000]);
for m = 1:numel(S.mode_n)
    for a = 1:numel(S.acc_list)
        subplot(numel(S.mode_n), numel(S.acc_list), (m-1)*numel(S.acc_list) + a); hold on; grid on;
        for t = 1:S.num_trials
            w = movmean(S.ts_w{m, a, t}, 50);
            r_cmd = S.ts_f{m, a, t} / S.mode_n(m) * 60 / S.N0;     % commanded rpm
            plot(r_cmd, w * 60/(2*pi), 'Color', cols(t, :));
            xline(S.loss_rate(m, a, t) * 60/S.N0, ':', 'Color', cols(t, :), 'LineWidth', 1.5);
        end
        plot([0 1200], [0 1200], 'k--'); xlim([0 1200]); ylim([-50 1200]);
        title(sprintf('%s, a = %d', S.mode_names{m}, S.acc_list(a)));
        if a == 1, ylabel('measured (rpm)'); end
        if m == numel(S.mode_n), xlabel('commanded (rpm)'); end
    end
end
sgtitle('Exp 4: measured vs commanded speed, 3 trials (dotted = detected loss, dashed = ideal)');
exportgraphics(gcf, fullfile(run_dir, 'Exp4_all_runs.png'), 'Resolution', 150);
rpm = S.loss_rate * 60 / S.N0;
fprintf('all %d runs: median %.0f rpm, min %.0f, max %.0f, below 600 rpm: %d\n', ...
    numel(rpm), median(rpm(:)), min(rpm(:)), max(rpm(:)), nnz(rpm < 600));
for a = 1:numel(S.acc_list)
    v = rpm(:, a, :); fprintf('a = %5d: median %.0f rpm\n', S.acc_list(a), median(v(:)));
end

% The detector reports the COMMANDED speed after the rotor has already dropped
% 15 %, which reads high at large a. Peak measured speed avoids that bias.
pk = nan(size(rpm));
for i = 1:numel(rpm), pk(i) = max(movmean(S.ts_w{i}, 50)) * 60/(2*pi); end
rows = {};
for m = 1:numel(S.mode_n)
    for a = 1:numel(S.acc_list)
        p = squeeze(pk(m, a, :));
        rows(end+1, :) = {S.mode_names{m}, S.acc_list(a), p(1), p(2), p(3), median(p)}; %#ok<SAGROW>
    end
end
P = cell2table(rows, 'VariableNames', {'Mode', 'acc_fullstep_s2', 'peak_t1', 'peak_t2', 'peak_t3', 'peak_median'});
writetable(P, fullfile(run_dir, 'Exp4_peak_speed.xlsx'));
for a = 1:numel(S.acc_list)
    v = pk(:, a, :); fprintf('PEAK a = %5d: median %.0f rpm, min %.0f, max %.0f\n', S.acc_list(a), median(v(:)), min(v(:)), max(v(:)));
end
fprintf('PEAK all: median %.0f rpm\n', median(pk(:)));

figure('Color', 'w'); hold on; grid on; mk = 'osd^';
for m = 1:numel(S.mode_n)
    s = P(strcmp(P.Mode, S.mode_names{m}), :);
    plot(s.acc_fullstep_s2 * (1 + 0.05*(m-2.5)), [s.peak_t1 s.peak_t2 s.peak_t3], mk(m), 'Color', 'k', 'HandleVisibility', 'off');
    plot(s.acc_fullstep_s2, s.peak_median, ['-' mk(m)], 'LineWidth', 1.5, 'DisplayName', [S.mode_names{m} ' (median)']);
end
yline(300, 'r--', 'start without ramp, about 240-330 rpm', 'HandleVisibility', 'off');
set(gca, 'XScale', 'log'); ylim([0 1000]); xticks(S.acc_list);
xlabel('Acceleration (full steps/s^2)'); ylabel('Highest speed reached before loss (rpm)');
legend('Location', 'southwest'); title(sprintf('Exp 4: ramp, no load, Vref %.2f V (black = single trials)', S.vref_V));
exportgraphics(gcf, fullfile(run_dir, 'Exp4_peak_speed.png'), 'Resolution', 200);
