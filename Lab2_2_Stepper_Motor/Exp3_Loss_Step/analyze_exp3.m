% Offline analysis of Exp 3 (no motor). Classifies each start by lost full steps:
%   clean   : |lost| < 10     (runs that visibly kept up scatter within a few steps)
%   partial : lost >= 10 but the motor still reached the commanded speed
%   stall   : never reached the commanded speed (ratio < 0.85)
clear; clc; close all;
run_dir = fullfile(fileparts(mfilename('fullpath')), 'run1');
S = load(fullfile(run_dir, 'exp3_data.mat'));
thr = 10;
done = ~isnan(S.ratio);
stall   = done & S.ratio < 0.85;
clean   = done & ~stall & abs(S.lost) < thr;
partial = done & ~stall & ~clean;
rows = {};
for m = 1:numel(S.mode_n)
    for r = 1:numel(S.rate_list)
        if ~any(done(m, r, :)), continue; end
        l = squeeze(S.lost(m, r, :));
        rows(end+1, :) = {S.mode_names{m}, S.rate_list(r), S.rate_list(r)*60/S.N0, ...
            sum(clean(m, r, :)), sum(partial(m, r, :)), sum(stall(m, r, :)), l(1), l(2), l(3)}; %#ok<SAGROW>
    end
end
T = cell2table(rows, 'VariableNames', {'Mode', 'fullstep_per_s', 'rpm', 'n_clean', 'n_partial', ...
    'n_stall', 'lost_t1', 'lost_t2', 'lost_t3'});
writetable(T, fullfile(run_dir, 'Exp3_classified.xlsx'));
M = numel(S.mode_n);
all_clean = zeros(M, 1); first_stall = zeros(M, 1); first_bad = zeros(M, 1);
for m = 1:M
    s = T(strcmp(T.Mode, S.mode_names{m}), :);
    i = find(s.n_clean < 3, 1);
    first_bad(m) = s.rpm(i); all_clean(m) = s.rpm(i-1);
    first_stall(m) = s.rpm(find(s.n_stall == 3, 1));
end
disp(table(S.mode_names(:), all_clean, first_bad, first_stall, 'VariableNames', ...
    {'Mode', 'highest_rpm_all_clean', 'first_rpm_with_loss', 'first_rpm_all_stall'}));
fprintf('trials: %d clean, %d partial, %d stall\n', nnz(clean), nnz(partial), nnz(stall));

% figure 1: share of clean / partial / stall per mode and speed
figure('Color', 'w', 'Position', [50 50 1100 750]);
for m = 1:M
    s = T(strcmp(T.Mode, S.mode_names{m}), :);
    subplot(3, 2, m);
    h = bar(s.rpm, [s.n_clean s.n_partial s.n_stall], 'stacked');
    h(1).FaceColor = [0.3 0.65 0.3]; h(2).FaceColor = [0.95 0.7 0.2]; h(3).FaceColor = [0.8 0.25 0.2];
    xlim([225 435]); ylim([0 3]); yticks(0:3); title([S.mode_names{m} ' step']);
    xlabel('start speed (rpm)'); ylabel('trials');
end
legend({'clean', 'partial loss', 'stall'}, 'Location', 'eastoutside');
sgtitle(sprintf('Exp 3: start from standstill, no ramp, no load, Vref %.2f V', S.vref_V));
exportgraphics(gcf, fullfile(run_dir, 'Exp3_classified.png'), 'Resolution', 200);

% figure 2: one example of each class (commanded vs encoder angle)
kinds = {clean, partial, stall}; names = {'clean', 'partial loss', 'stall'};
figure('Color', 'w', 'Position', [50 50 1100 700]);
for c = 1:3
    L = S.lost; L(~kinds{c}) = NaN;
    if c == 2, [~, i] = max(L(:)); else, i = find(kinds{c}, 1); end
    [m, r, t] = ind2sub(size(L), i);
    w = S.ts_w{m, r, t}; fe = S.ts_f{m, r, t}; tt = (0:numel(w)-1)*1e-3;
    subplot(2, 3, c); plot(tt, cumsum(2*pi*fe/(S.N0*S.mode_n(m)))*1e-3, 'r--', tt, cumsum(w)*1e-3, 'b'); grid on;
    title(sprintf('%s: %s, %d rpm, lost %.0f', names{c}, S.mode_names{m}, S.rate_list(r)*60/S.N0, S.lost(m, r, t)));
    xlabel('t (s)'); ylabel('angle (rad)'); if c == 1, legend('commanded', 'encoder', 'Location', 'northwest'); end
    subplot(2, 3, 3 + c); plot(tt, movmean(w, 50), 'b'); grid on;
    yline(2*pi*S.rate_list(r)/S.N0, 'r--'); xlabel('t (s)'); ylabel('\omega, 50 ms mean (rad/s)');
end
exportgraphics(gcf, fullfile(run_dir, 'Exp3_examples.png'), 'Resolution', 200);
