% Report figures for Exp 4 (offline, no motor). Saves *_report.png beside the originals.
clear; clc; close all;
run_dir = fullfile(fileparts(mfilename('fullpath')), 'run1');
S = load(fullfile(run_dir, 'exp4_data.mat'));
to_rpm = 60 / S.N0;                      % full steps/s -> rpm
acc = S.acc_list * to_rpm;               % rpm/s
nm = numel(S.mode_n);  na = numel(acc);

pk = nan(nm, na, S.num_trials);
for i = 1:numel(pk), pk(i) = max(movmean(S.ts_w{i}, 50)) * 60/(2*pi); end

figure('Color', 'w', 'Position', [50 50 800 520]); hold on; grid on; mk = 'osd^';
patch([acc(1)*0.85 acc(end)*1.2 acc(end)*1.2 acc(1)*0.85], [240 240 330 330], [1 0.8 0.8], ...
    'EdgeColor', 'none', 'DisplayName', 'start without ramp (240-330 rpm)');
for m = 1:nm
    plot(acc, median(squeeze(pk(m, :, :)), 2), ['-' mk(m)], 'LineWidth', 2, 'DisplayName', [S.mode_names{m} ' (median)']);
    plot(acc, squeeze(pk(m, :, :)), mk(m), 'Color', 'k', 'HandleVisibility', 'off');
end
set(gca, 'XScale', 'log', 'FontSize', 15); xticks(acc); xlim([acc(1)*0.85 acc(end)*1.2]); ylim([0 1000]);
xlabel('Acceleration (rpm/s)'); ylabel('Highest speed before loss (rpm)');
legend('Location', 'southwest', 'FontSize', 12);
exportgraphics(gcf, fullfile(run_dir, 'Exp4_peak_speed_report.png'), 'Resolution', 200);

% all runs: one panel per mode; colour = acceleration (lowest, middle, highest), 3 runs each
pick = [1 3 5];  cols = [0 0.45 0.74; 0.93 0.55 0; 0.72 0.1 0.3];
figure('Color', 'w', 'Position', [50 50 900 900]);
tl = tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for m = 1:nm
    nexttile; hold on; grid on; box on;
    h = gobjects(1, numel(pick) + 1);
    for k = 1:numel(pick)
        a = pick(k);
        for t = 1:S.num_trials
            r_cmd = S.ts_f{m, a, t} / S.mode_n(m) * to_rpm;
            h(k) = plot(r_cmd, movmean(S.ts_w{m, a, t}, 50) * 60/(2*pi), 'Color', cols(k, :), 'LineWidth', 1.3);
        end
    end
    h(end) = plot([0 1200], [0 1200], 'k--', 'LineWidth', 1.3);
    xlim([0 1200]); ylim([-50 1200]); xticks(0:300:1200); yticks(0:300:1200);
    set(gca, 'FontSize', 14); title(char(S.mode_names{m}), 'FontSize', 16);
end
lg = legend(h, [arrayfun(@(a) sprintf('%g rpm/s', a), acc(pick), 'UniformOutput', false), {'commanded (no step loss)'}], ...
    'FontSize', 14, 'Orientation', 'horizontal', 'NumColumns', 2);
lg.Layout.Tile = 'south';
xlabel(tl, 'Commanded speed (rpm)', 'FontSize', 16);
ylabel(tl, 'Measured speed (rpm)', 'FontSize', 16);
exportgraphics(gcf, fullfile(run_dir, 'Exp4_all_runs_report.png'), 'Resolution', 200);
