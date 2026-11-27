% =========================================================================
% Lab 2.2 Exp 4: linear acceleration vs the speed where steps are lost.
% STEP frequency ramps linearly from rate0 to rate_max (full steps/s * n) with
% acceleration a. Loss point = first time the 50 ms mean encoder speed stays
% below 85 % of the commanded speed for 0.1 s.
% The ramp needs a time signal, so a COPY of MotorXploer is used, with the
% 'Stepper Frequency' constant replaced by From Workspace. The original model
% is not changed. quick_check = true runs one short, slow ramp only.
% =========================================================================
clearvars -except quick_check; clc; close all;
if ~exist('quick_check', 'var'), quick_check = false; end
vref_V     = 0.40;
N0         = 200;
mode_names = {'Full', '1/2', '1/4', '1/8'};
mode_n     = [1 2 4 8];
mode_M     = [0 0 0; 1 0 0; 0 1 0; 1 1 0];
acc_list   = [500 1000 2000 4000 8000];   % full steps/s^2
rate0      = 200;                          % full steps/s at ramp start
rate_max   = 6000;                         % full steps/s (1800 rpm)
t0         = 0.3;  t_hold = 0.5;           % s before the ramp / after it
num_trials = 3;
dir_sign   = -1;
if quick_check
    mode_names = mode_names(1); mode_n = 1; mode_M = mode_M(1, :);
    acc_list = 500; rate_max = 700; num_trials = 1;
end

script_dir = fileparts(mfilename('fullpath'));
src_dir = fullfile(fileparts(fileparts(script_dir)), 'FRA271_LAB2_ACTUATOR_FRAB12-main', 'DC Motor and Stepper');
mdl = 'MotorXploer_ramp';
work = tempname; mkdir(work);
copyfile(fullfile(src_dir, 'MotorXploer.slx'), fullfile(work, [mdl '.slx']));
addpath(src_dir, work);  load_system(mdl);
set_param(mdl, 'EnablePacing', 'on', 'PacingRate', '1');
blk = [mdl '/Stepper Frequency'];  pos = get_param(blk, 'Position');
ph = get_param(blk, 'PortHandles');
delete_line(get_param(ph.Outport(1), 'Line'));   % else the old line keeps the destination port busy
delete_block(blk);
add_block('simulink/Sources/From Workspace', blk, 'Position', pos, ...
    'VariableName', 'step_cmd', 'SampleTime', '0.001', 'OutputAfterFinalValue', 'Holding final value');
add_line(mdl, 'Stepper Frequency/1', 'Data Type Conversion8/1', 'autorouting', 'on');
set_param([mdl '/PWM Range'], 'Value', '0');
set_param([mdl '/DIR'], 'Value', '0');
safe_stop(mdl);
cleanupObj = onCleanup(@() safe_stop(mdl));

prefix = 'run'; if quick_check, prefix = 'check'; end
k = 1;
while isfolder(fullfile(script_dir, sprintf('%s%d', prefix, k))), k = k + 1; end
out_dir = fullfile(script_dir, sprintf('%s%d', prefix, k));  mkdir(out_dir);

nm = numel(mode_n); na = numel(acc_list);
loss_rate = nan(nm, na, num_trials); lost_flag = false(nm, na, num_trials);
ts_w = cell(nm, na, num_trials); ts_f = ts_w;
for m = 1:nm
    for j = 1:3, set_param(sprintf('%s/M%d', mdl, j-1), 'Value', num2str(mode_M(m, j))); end
    for a = 1:na
        t_end = t0 + (rate_max - rate0)/acc_list(a) + t_hold;
        tt = (0:0.001:t_end)';
        rate = min(rate0 + acc_list(a) * max(tt - t0, 0), rate_max);
        for t = 1:num_trials
            assignin('base', 'step_cmd', timeseries(rate * mode_n(m), tt));   % safe_stop overwrites it
            set_param([mdl '/EN'], 'Value', '0');
            out = sim(mdl, 'StopTime', num2str(t_end));
            safe_stop(mdl);
            w  = squeeze(double(out.get('speed_data').Data)) * dir_sign;
            fe = squeeze(double(out.get('stepf_data').Data));
            if max(fe) < 0.95 * rate_max * mode_n(m)
                error('Echo max %.0f Hz, commanded %.0f Hz: ramp not taken.', max(fe), rate_max*mode_n(m));
            end
            w_cmd = 2*pi*fe / (N0 * mode_n(m));
            bad = movmean(w, 50) < 0.85 * movmean(w_cmd, 50);
            bad(1:round((t0 + 0.1)*1000)) = false;
            i = find(movsum(double(bad), [0 99], 'Endpoints', 'discard') == 100, 1);
            if isempty(i)
                loss_rate(m, a, t) = rate_max;
            else
                loss_rate(m, a, t) = fe(i) / mode_n(m);  lost_flag(m, a, t) = true;
            end
            ts_w{m, a, t} = w;  ts_f{m, a, t} = fe;
            fprintf('%-4s a = %5d full steps/s^2 t%d: %s %6.0f full steps/s (%.0f rpm)\n', mode_names{m}, ...
                acc_list(a), t, ternary(lost_flag(m, a, t), 'LOSS at', 'no loss up to'), ...
                loss_rate(m, a, t), loss_rate(m, a, t)*60/N0);
            save(fullfile(out_dir, 'exp4_data.mat'), 'loss_rate', 'lost_flag', 'ts_w', 'ts_f', ...
                'mode_names', 'mode_n', 'acc_list', 'rate0', 'rate_max', 't0', 'num_trials', 'vref_V', 'N0');
            pause(1);
        end
    end
end

rows = {};
for m = 1:nm
    for a = 1:na
        v = squeeze(loss_rate(m, a, :));
        rows(end+1, :) = {mode_names{m}, acc_list(a), mean(v), std(v), mean(v)*60/N0, ...
            sum(lost_flag(m, a, :)), num_trials}; %#ok<SAGROW>
    end
end
T = cell2table(rows, 'VariableNames', {'Mode', 'acc_fullstep_s2', 'loss_rate_mean', ...
    'loss_rate_sd', 'loss_rpm_mean', 'n_lost', 'n_trials'});
disp(T);
writetable(T, fullfile(out_dir, 'Exp4_summary.xlsx'));

figure('Color', 'w'); hold on; grid on;
for m = 1:nm
    s = T(strcmp(T.Mode, mode_names{m}), :);
    errorbar(s.acc_fullstep_s2, s.loss_rpm_mean, s.loss_rate_sd*60/N0, 'o-', ...
        'LineWidth', 1.5, 'DisplayName', mode_names{m});
end
set(gca, 'XScale', 'log');
xlabel('Acceleration (full steps/s^2)'); ylabel('Speed at loss of steps (rpm)');
legend('Location', 'best'); title(sprintf('Exp 4: ramp, no load, Vref = %.2f V', vref_V));
exportgraphics(gcf, fullfile(out_dir, 'Exp4_acc_vs_loss.png'), 'Resolution', 200);
fprintf('>> Saved in %s\n', out_dir);

function s = ternary(c, a, b)
    if c, s = a; else, s = b; end
end

function safe_stop(mdl)
    % driver off, zero STEP, short run so the board applies it
    set_param([mdl '/EN'], 'Value', '1');
    assignin('base', 'step_cmd', timeseries([0; 0], [0; 0.5]));
    sim(mdl, 'StopTime', '0.5');
end
