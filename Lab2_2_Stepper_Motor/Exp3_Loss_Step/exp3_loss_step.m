% =========================================================================
% Lab 2.2 Exp 3: loss of steps when starting from standstill (no ramp).
% For each mode, the start speed is raised in full steps/s (STEP f = rate*n).
% Each point: 3 s run, compare commanded angle (from the STEP echo) with the
% encoder angle:  lost = (theta_cmd - theta_enc) / (2*pi/N0)   [full steps]
% A mode stops after 2 consecutive speeds where all trials fail.
% EN = 1 (driver off) after every point. Do not set_param the Host Serial blocks.
% =========================================================================
clear; clc; close all;
vref_V     = 0.40;                 % measured DRV8825 Vref (record only)
N0         = 200;
mode_names = {'Full', '1/2', '1/4', '1/8', '1/16', '1/32'};
mode_n     = [1 2 4 8 16 32];
mode_M     = [0 0 0; 1 0 0; 0 1 0; 1 1 0; 0 0 1; 1 0 1];
rate_list  = 800:100:1600;         % start speed, full steps/s
num_trials = 3;
t_stop     = 3;
dir_sign   = -1;                   % encoder sign for DIR = 0 (measured in run1)
loss_ratio = 0.85;

script_dir = fileparts(mfilename('fullpath'));
addpath(fullfile(fileparts(fileparts(script_dir)), 'FRA271_LAB2_ACTUATOR_FRAB12-main', 'DC Motor and Stepper'));
mdl = 'MotorXploer';  load_system(mdl);
set_param(mdl, 'EnablePacing', 'on', 'PacingRate', '1');
set_param([mdl '/PWM Range'], 'Value', '0');
set_param([mdl '/DIR'], 'Value', '0');
safe_stop(mdl);
cleanupObj = onCleanup(@() safe_stop(mdl));

prefix = 'run'; k = 1;
while isfolder(fullfile(script_dir, sprintf('%s%d', prefix, k))), k = k + 1; end
out_dir = fullfile(script_dir, sprintf('%s%d', prefix, k));  mkdir(out_dir);

nm = numel(mode_n); nr = numel(rate_list);
ratio = nan(nm, nr, num_trials); lost = ratio; ts_w = cell(nm, nr, num_trials); ts_f = ts_w;
for m = 1:nm
    for j = 1:3, set_param(sprintf('%s/M%d', mdl, j-1), 'Value', num2str(mode_M(m, j))); end
    n_fail = 0;
    for r = 1:nr
        f_hz = rate_list(r) * mode_n(m);
        for t = 1:num_trials
            set_param([mdl '/Stepper Frequency'], 'Value', num2str(f_hz));
            set_param([mdl '/EN'], 'Value', '0');
            out = sim(mdl, 'StopTime', num2str(t_stop));
            safe_stop(mdl);
            w  = squeeze(double(out.get('speed_data').Data)) * dir_sign;
            fe = squeeze(double(out.get('stepf_data').Data));
            if max(fe) < 0.99 * f_hz
                error('Echo %.0f Hz, commanded %.0f Hz: board did not take the command.', max(fe), f_hz);
            end
            th_cmd = sum(2*pi*fe / (N0 * mode_n(m))) * 1e-3;
            th_enc = sum(w) * 1e-3;
            i2 = round(numel(w)/2):numel(w);
            ratio(m, r, t) = mean(w(i2)) / (2*pi*rate_list(r)/N0);
            lost(m, r, t)  = (th_cmd - th_enc) / (2*pi/N0);
            ts_w{m, r, t} = w;  ts_f{m, r, t} = fe;
            fprintf('%-5s rate %4d (f = %5d Hz) t%d: ratio %5.2f | lost %8.1f full steps\n', ...
                mode_names{m}, rate_list(r), f_hz, t, ratio(m, r, t), lost(m, r, t));
            pause(1);
        end
        n_fail = (n_fail + 1) * all(ratio(m, r, :) < loss_ratio);
        save(fullfile(out_dir, 'exp3_data.mat'), 'ratio', 'lost', 'ts_w', 'ts_f', ...
            'mode_names', 'mode_n', 'rate_list', 'num_trials', 'vref_V', 'N0');
        if n_fail >= 2, break; end
    end
end

rows = {};
for m = 1:nm
    for r = 1:nr
        v = squeeze(ratio(m, r, :)); if all(isnan(v)), continue; end
        l = squeeze(lost(m, r, :));
        rows(end+1, :) = {mode_names{m}, rate_list(r), rate_list(r)*60/N0, rate_list(r)*mode_n(m), ...
            sum(v >= loss_ratio), num_trials, mean(v), mean(l), std(l)}; %#ok<SAGROW>
    end
end
T = cell2table(rows, 'VariableNames', {'Mode', 'fullstep_per_s', 'rpm', 'STEP_Hz', ...
    'n_ok', 'n_trials', 'ratio_mean', 'lost_mean_fullsteps', 'lost_sd'});
disp(T);
writetable(T, fullfile(out_dir, 'Exp3_summary.xlsx'));

figure('Color', 'w'); hold on; grid on;
for m = 1:nm
    s = T(strcmp(T.Mode, mode_names{m}), :);
    plot(s.rpm, 100 * s.n_ok / num_trials, 'o-', 'LineWidth', 1.5, 'DisplayName', mode_names{m});
end
xlabel('Start speed from standstill (rpm)'); ylabel('Successful starts (%)');
ylim([-5 105]); legend('Location', 'southwest');
title(sprintf('Exp 3: start without ramp, no load, Vref = %.2f V', vref_V));
exportgraphics(gcf, fullfile(out_dir, 'Exp3_start_success.png'), 'Resolution', 200);
fprintf('>> Saved in %s\n', out_dir);

function safe_stop(mdl)
    set_param([mdl '/EN'], 'Value', '1');
    set_param([mdl '/Stepper Frequency'], 'Value', '0');
    sim(mdl, 'StopTime', '0.5');
end
