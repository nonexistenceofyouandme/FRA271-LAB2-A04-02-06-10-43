
% =========================================================================
% Lab 2.2: Stepper Motor - Exp 1 (run every drive mode) and Exp 2 (pulse
% frequency vs speed per mode).  JKEDA 28STH32-067A + DRV8825, encoder AMT103-V.
%
% What it does: for each DRV8825 mode (Full, 1/2, 1/4, 1/8, 1/16, 1/32) it
% sets M0/M1/M2, applies a constant STEP frequency for 3 s, reads the shaft
% speed from the encoder (Rx1 port 2), and compares it with the prediction
%       w_pred = 2*pi*f / (N0 * n)          [rad/s]
% N0 = full steps per revolution (200 ASSUMED from the 1.8 deg family datasheet,
% verify it), n = microsteps per full step.
%
% SAFETY: DRV8825 Vref must already be set (about 0.30 V, current limit 0.6 A).
% EN = 1 means driver OFF.  The script sets EN = 0 only while measuring and
% always returns to EN = 1 and STEP = 0 (also on error).
% Each point starts from standstill with NO ramp, so a point can lose steps.
% If the motor stalls (measured/predicted < loss_ratio) the sweep of that mode
% stops, and the point is flagged LOSS.
%
% First run: set smoke_test = true (Full step, 100 Hz, one trial only).
% =========================================================================
clear; clc; close all;

%% 1. Settings
stm32_com_port = 'COM11';          % check Device Manager before running
smoke_test     = false;            % true = one safe point only, then stop
dir_value      = 0;                % DIR level (0 or 1), sign of w depends on wiring
vref_V         = 0.40;             % DRV8825 Vref you measured (limit = 2 x Vref); keep it constant for all runs

N0         = 200;                  % full steps / rev (ASSUMED, verify)
mode_names = {'Full', '1/2', '1/4', '1/8', '1/16', '1/32'};
mode_n     = [1 2 4 8 16 32];      % microsteps per full step
mode_M     = [0 0 0;               % M0 M1 M2 (DRV8825 table, Lecture 12 slide 16)
              1 0 0;
              0 1 0;
              1 1 0;
              0 0 1;
              1 0 1];
f_list     = [100 200 400 800 1600 3200 6400];   % STEP frequency (Hz)
num_trials = 3;
t_stop     = 3;                    % s per point
ss_from    = 0.5;                  % use the last 50 % of the run as steady state
loss_ratio = 0.85;                 % measured/predicted below this = loss of steps

if smoke_test
    mode_idx_run = 1;  f_run = 500;  num_trials = 1;   % 500 Hz seen working in Simulink
else
    mode_idx_run = 1:numel(mode_names);  f_run = f_list;
end

%% 2. Model set-up (same pattern as Lab 2.1 Exp 4)
script_dir = fileparts(mfilename('fullpath'));
repo_root  = fileparts(fileparts(script_dir));
sim_dir    = fullfile(repo_root, 'FRA271_LAB2_ACTUATOR_FRAB12-main', 'DC Motor and Stepper');
if ~exist(sim_dir, 'dir'), error('Folder not found: %s', sim_dir); end
addpath(sim_dir);
model_name = 'MotorXploer';
if ~bdIsLoaded(model_name), open_system(model_name); end

if ~isempty(find_system(model_name, 'SearchDepth', 1, 'Name', 'Slider'))
    delete_block([model_name, '/Slider']);
end
set_param(model_name, 'SolverType', 'Fixed-step', 'Solver', 'FixedStepDiscrete', ...
    'FixedStep', '0.001', 'EnablePacing', 'on', 'PacingRate', '1');
warning('off', 'Simulink:Engine:SourceInheritedSampleTime');

for nm = {'PWM Range', 'Motor Frequency', 'Stepper Frequency', 'M0', 'M1', 'M2', 'DIR', 'EN'}
    try set_param([model_name, '/', nm{1}], 'SampleTime', '0.001'); catch, end
end
% Do NOT set_param the Host Serial blocks: with it, the board never received
% commands (echo = 0). Set the COM port in the model dialog and save instead.
model_port = get_param([model_name, '/Host Serial Setup'], 'port');
if ~strcmp(model_port, stm32_com_port)
    error('Model uses %s, script expects %s. Change it in Host Serial Setup.', model_port, stm32_com_port);
end

% logging blocks: speed (Rx1/2) and STEP-frequency echo (Rx1/6)
if isempty(find_system(model_name, 'SearchDepth', 1, 'Name', 'ToWorkspace_Speed'))
    add_block('simulink/Sinks/To Workspace', [model_name, '/ToWorkspace_Speed'], ...
        'VariableName', 'speed_data', 'SaveFormat', 'Timeseries', 'Position', [730, 280, 810, 310]);
    add_line(model_name, 'Host Serial Rx1/2', 'ToWorkspace_Speed/1', 'autorouting', 'on');
else
    set_param([model_name, '/ToWorkspace_Speed'], 'VariableName', 'speed_data', 'SaveFormat', 'Timeseries');
end
if isempty(find_system(model_name, 'SearchDepth', 1, 'Name', 'ToWorkspace_StepEcho'))
    add_block('simulink/Sinks/To Workspace', [model_name, '/ToWorkspace_StepEcho'], ...
        'VariableName', 'stepf_data', 'SaveFormat', 'Timeseries', 'Position', [730, 520, 810, 550]);
    add_line(model_name, 'Host Serial Rx1/6', 'ToWorkspace_StepEcho/1', 'autorouting', 'on');
else
    set_param([model_name, '/ToWorkspace_StepEcho'], 'VariableName', 'stepf_data', 'SaveFormat', 'Timeseries');
end

% DC motor outputs must be zero while the stepper is tested
set_param([model_name, '/PWM Range'], 'Value', '0');
set_param([model_name, '/Motor Frequency'], 'Value', '2000');
cleanupObj = onCleanup(@() safe_stop(model_name)); %#ok<NASGU>
safe_stop(model_name);

%% 3. Run
fprintf('\n=================================================================\n');
fprintf('  Lab 2.2 Exp 1-2: drive modes and STEP frequency vs speed\n');
fprintf('  Check: Vref = %.2f V set, motor shaft free, encoder coupled.\n', vref_V);
if smoke_test, fprintf('  SMOKE TEST: Full step, %d Hz, 1 trial\n', f_run); end
fprintf('=================================================================\n');
try input('Press Enter to start...', 's'); catch, fprintf('(no keyboard input available, starting)\n'); end

nm_ = numel(mode_idx_run); nf_ = numel(f_run);
w_mean = nan(nm_, nf_, num_trials);
ts_w   = cell(nm_, nf_, num_trials);
f_echo = nan(nm_, nf_, num_trials);
loss   = false(nm_, nf_);

for a = 1:nm_
    m = mode_idx_run(a);
    set_param([model_name, '/M0'], 'Value', num2str(mode_M(m, 1)));
    set_param([model_name, '/M1'], 'Value', num2str(mode_M(m, 2)));
    set_param([model_name, '/M2'], 'Value', num2str(mode_M(m, 3)));
    set_param([model_name, '/DIR'], 'Value', num2str(dir_value));
    fprintf('\n--- Mode %s (M0M1M2 = %d%d%d) ---\n', mode_names{m}, mode_M(m, :));
    stop_mode = false;
    for b = 1:nf_
        if stop_mode, break; end
        f_hz   = f_run(b);
        w_pred = 2*pi*f_hz / (N0 * mode_n(m));
        for t = 1:num_trials
            set_param([model_name, '/Stepper Frequency'], 'Value', num2str(f_hz));
            set_param([model_name, '/EN'], 'Value', '0');          % driver ON
            simOut = sim(model_name, 'StopTime', num2str(t_stop));
            safe_stop(model_name);                                  % driver OFF
            [w, fe] = get_signals(simOut);
            idx = round(numel(w) * ss_from):numel(w);
            w_mean(a, b, t) = abs(mean(w(idx)));
            f_echo(a, b, t) = mean(fe(idx));
            ts_w{a, b, t}   = w;
            fprintf('  f = %5d Hz | pred = %7.3f | meas = %7.3f rad/s | ratio = %5.2f | echo f = %.0f Hz\n', ...
                f_hz, w_pred, w_mean(a, b, t), w_mean(a, b, t)/w_pred, f_echo(a, b, t));
            pause(1);                                               % let the rotor settle
        end
        if mean(w_mean(a, b, :), 'omitnan') / w_pred < loss_ratio
            loss(a, b) = true;
            % skip higher f only after a lower f worked; a low-f failure is not a speed limit
            stop_mode = any(~loss(a, 1:b-1));
            fprintf('  >> LOSS/no motion at %d Hz in mode %s\n', f_hz, mode_names{m});
        end
    end
end
safe_stop(model_name);

%% 4. Summary table and files
rows = {};
for a = 1:nm_
    m = mode_idx_run(a);
    for b = 1:nf_
        v = squeeze(w_mean(a, b, :));
        if all(isnan(v)), continue; end
        w_pred = 2*pi*f_run(b) / (N0 * mode_n(m));
        rows(end+1, :) = {mode_names{m}, mode_n(m), f_run(b), w_pred, ...
            mean(v, 'omitnan'), std(v, 'omitnan'), mean(v, 'omitnan')/w_pred, loss(a, b)}; %#ok<SAGROW>
    end
end
T = cell2table(rows, 'VariableNames', {'Mode', 'n_microstep', 'STEP_Hz', 'w_pred_rad_s', ...
    'w_mean_rad_s', 'w_sd_rad_s', 'ratio', 'LOSS'});
disp(T);

% one folder per run: run1, run2, ... (smoke tests: smoke1, smoke2, ...)
prefix = 'run'; if smoke_test, prefix = 'smoke'; end
k = 1;
while isfolder(fullfile(script_dir, sprintf('%s%d', prefix, k))), k = k + 1; end
out_dir = fullfile(script_dir, sprintf('%s%d', prefix, k));
mkdir(out_dir);
fid = fopen(fullfile(out_dir, 'run_info.txt'), 'w');
fprintf(fid, 'date: %s\nVref_V: %.3f\nCOM: %s\nN0_assumed: %d\nDIR: %d\nt_stop_s: %g\ntrials: %d\nsmoke_test: %d\n', ...
    char(datetime('now')), vref_V, stm32_com_port, N0, dir_value, t_stop, num_trials, smoke_test);
fclose(fid);
writetable(T, fullfile(out_dir, 'Exp2_summary.xlsx'), 'Sheet', 'Summary');
save(fullfile(out_dir, 'exp1_2_timeseries.mat'), 'ts_w', 'f_echo', 'mode_idx_run', ...
    'f_run', 'mode_names', 'mode_n', 'N0', 'num_trials', 't_stop');

if ~smoke_test
    % Exp 2 figure: speed vs STEP frequency, measured points + predicted lines
    figure('Color', 'w', 'Name', 'Exp 2'); hold on; grid on;
    cols = lines(nm_);
    for a = 1:nm_
        m = mode_idx_run(a); s = T(strcmp(T.Mode, mode_names{m}), :);
        plot(s.STEP_Hz, s.w_pred_rad_s * 60/(2*pi), '--', 'Color', cols(a, :), 'HandleVisibility', 'off');
        errorbar(s.STEP_Hz, s.w_mean_rad_s * 60/(2*pi), s.w_sd_rad_s * 60/(2*pi), 'o-', ...
            'Color', cols(a, :), 'LineWidth', 1.5, 'DisplayName', mode_names{m});
    end
    set(gca, 'XScale', 'log', 'YScale', 'log');
    xlabel('STEP frequency (Hz)'); ylabel('Speed (rpm)');
    title('Speed vs STEP frequency per mode (dashed = 2\pi f / (N_0 n))');
    legend('Location', 'northwest');
    exportgraphics(gcf, fullfile(out_dir, 'Exp2_freq_vs_speed.png'), 'Resolution', 200);

    % Exp 1 figure: raw speed vs time at 400 Hz for every mode
    [~, b400] = min(abs(f_run - 400));
    figure('Color', 'w', 'Name', 'Exp 1', 'Position', [50 50 1100 800]);
    for a = 1:nm_
        subplot(3, 2, a); w = ts_w{a, b400, 1};
        if isempty(w), title(sprintf('%s: no data', mode_names{mode_idx_run(a)})); continue; end
        plot((0:numel(w)-1) * 1e-3, w); grid on;
        yline(2*pi*f_run(b400) / (N0 * mode_n(mode_idx_run(a))), 'r--');
        title(sprintf('%s step, STEP = %d Hz', mode_names{mode_idx_run(a)}, f_run(b400)));
        xlabel('t (s)'); ylabel('\omega (rad/s)');
    end
    exportgraphics(gcf, fullfile(out_dir, 'Exp1_modes_time.png'), 'Resolution', 200);
end
fprintf('\n>> Saved in %s\n', out_dir);

%% Local functions
function [w, fe] = get_signals(simOut)
    if isprop(simOut, 'speed_data'), w_ts = simOut.speed_data; else, w_ts = evalin('base', 'speed_data'); end
    if isprop(simOut, 'stepf_data'), f_ts = simOut.stepf_data; else, f_ts = evalin('base', 'stepf_data'); end
    w  = squeeze(double(w_ts.Data));
    fe = squeeze(double(f_ts.Data));
end

function safe_stop(model_name)
    % driver OFF (EN = 1), STEP = 0, then one short run so the board applies it
    try
        set_param([model_name, '/EN'], 'Value', '1');
        set_param([model_name, '/Stepper Frequency'], 'Value', '0');
        sim(model_name, 'StopTime', '0.5');
    catch ME
        warning('safe_stop failed: %s', ME.message);
    end
end
