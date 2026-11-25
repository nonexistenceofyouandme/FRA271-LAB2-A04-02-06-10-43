% =========================================================================
% Lab 2.1: Brushed DC Motor - Exp 4 (PWM Frequency & Duty Cycle Sweep)
% กวาดความถี่ PWM (200 Hz, 2 kHz, 10 kHz) และ Duty Cycle (0-100%)
% ทำซ้ำ 3 รอบ -> วิเคราะห์ Speed, Current, Efficiency -> ส่งออกลง Excel
% =========================================================================
clear; clc; close all;

%% 1. ตั้งค่าพารามิเตอร์ (ตรวจสอบ COM Port ก่อนรัน)
stm32_com_port = 'COM11';
V_supply       = 12.0;
dir_sign       = -1;

pwm_freqs  = [200, 2000, 10000];       % ความถี่ PWM (Hz) ที่ต้องการเทียบ
duty_steps = 0:10:100;                 % Duty Cycle 0% - 100%
num_trials = 3;                        % จำนวนรอบทำซ้ำ

% ค่า Calibration ของ Current Sensor (จาก Hall_Current_Calibration_Eq.txt)
m_I = 0.01500407;
c_I = -31.51092681;

%% 2. ดึงค่า Ke (Back-EMF Constant) จากผล Exp 2 (ถ้ามี) เพื่อคำนวณ Efficiency
script_dir = fileparts(mfilename('fullpath'));
repo_root  = fileparts(fileparts(script_dir));
exp2_xlsx  = fullfile(repo_root, 'Lab2_1_DC_Motor', 'Exp2_3_Torque_Characteristics', 'Lab2_1_DCMotor_Torque_Data.xlsx');

Ke_val = NaN;
if exist(exp2_xlsx, 'file')
    try
        t_exp2 = readtable(exp2_xlsx, 'Sheet', 'Exp2_Summary_Constants');
        Ke_val = mean(t_exp2.Ke_Vs_rad, 'omitnan');
        fprintf('>> โหลดค่า Ke จาก Exp 2 สำเร็จ: Ke = %.4f V.s/rad\n', Ke_val);
    catch
        fprintf('>> [Warning] อ่าน Ke จาก Exp 2 ไม่ได้ กรุณากรอกค่า Ke เอง\n');
    end
end
if isnan(Ke_val)
    Ke_val = input('กรอกค่า Ke เฉลี่ยจาก Exp 2 (V.s/rad, เช่น 1.4): ');
end

%% 3. เตรียมโมเดล Simulink (MotorXploer.slx)
sim_dir = fullfile(repo_root, 'FRA271_LAB2_ACTUATOR_FRAB12-main', 'DC Motor and Stepper');
if exist(sim_dir, 'dir')
    addpath(sim_dir);
else
    error('ไม่พบโฟลเดอร์ %s', sim_dir);
end
model_name = 'MotorXploer';

if ~bdIsLoaded(model_name)
    fprintf('>> กำลังเปิด %s.slx...\n', model_name);
    open_system(model_name);
end

if ~isempty(find_system(model_name, 'SearchDepth', 1, 'Name', 'Slider'))
    delete_block([model_name, '/Slider']);
end

set_param(model_name, 'SolverType', 'Fixed-step', ...
    'Solver', 'FixedStepDiscrete', 'FixedStep', '0.001', ...
    'EnablePacing', 'on', 'PacingRate', '1');
warning('off', 'Simulink:Engine:SourceInheritedSampleTime');

const_blocks = {'PWM Range', 'Motor Frequency', 'Stepper Frequency', 'M0', 'M1', 'M2', 'DIR', 'EN'};
for k = 1:length(const_blocks)
    blk = [model_name, '/', const_blocks{k}];
    if ~isempty(find_system(model_name, 'SearchDepth', 1, 'Name', const_blocks{k}))
        try set_param(blk, 'SampleTime', '0.001'); catch, end
    end
end

serial_blocks = {'Host Serial Setup', 'Host Serial Rx1', 'Host Serial Tx'};
for k = 1:length(serial_blocks)
    blk = [model_name, '/', serial_blocks{k}];
    if ~isempty(find_system(model_name, 'SearchDepth', 1, 'Name', serial_blocks{k}))
        try
            set_param(blk, 'port', stm32_com_port);
            set_param(blk, 'autoport', ['''', stm32_com_port, '''']);
            set_param(blk, 'sampletime', '0.001');
        catch, end
    end
end

if isempty(find_system(model_name, 'SearchDepth', 1, 'Name', 'ToWorkspace_Speed'))
    add_block('simulink/Sinks/To Workspace', [model_name, '/ToWorkspace_Speed'], ...
        'VariableName', 'speed_data', 'SaveFormat', 'Timeseries', 'Position', [730, 280, 810, 310]);
    add_line(model_name, 'Host Serial Rx1/2', 'ToWorkspace_Speed/1', 'autorouting', 'on');
else
    set_param([model_name, '/ToWorkspace_Speed'], 'VariableName', 'speed_data', 'SaveFormat', 'Timeseries');
end

if isempty(find_system(model_name, 'SearchDepth', 1, 'Name', 'ToWorkspace_Current'))
    add_block('simulink/Sinks/To Workspace', [model_name, '/ToWorkspace_Current'], ...
        'VariableName', 'current_data', 'SaveFormat', 'Timeseries', 'Position', [730, 425, 810, 455]);
    add_line(model_name, 'Host Serial Rx1/4', 'ToWorkspace_Current/1', 'autorouting', 'on');
else
    set_param([model_name, '/ToWorkspace_Current'], 'VariableName', 'current_data', 'SaveFormat', 'Timeseries');
end

%% 4. เริ่มกวาดค่า PWM Frequency & Duty Cycle (No-Load)
fprintf('\n=================================================================\n');
fprintf('  EXP 4: PWM Frequency & Duty Cycle Sweep (3 Trials)\n');
fprintf('  ถอดก้านวัดแรงบิดออกให้มอเตอร์หมุนอิสระ\n');
fprintf('=================================================================\n');
input('พร้อมแล้วกด Enter เพื่อเริ่มรันอัตโนมัติ...', 's');

n_freq = length(pwm_freqs);
n_duty = length(duty_steps);

speed_mat = zeros(n_freq, n_duty, num_trials);
curr_mat  = zeros(n_freq, n_duty, num_trials);
eff_mat   = zeros(n_freq, n_duty, num_trials);
% เก็บ time series ดิบของ ω และ i ทุกจุด (ใช้ทำ FFT/Bode ใน Exp 6)
w_ts_all  = cell(n_freq, n_duty, num_trials);
i_ts_all  = cell(n_freq, n_duty, num_trials);

for f_idx = 1:n_freq
    f_hz = pwm_freqs(f_idx);
    set_param([model_name, '/Motor Frequency'], 'Value', num2str(f_hz));
    fprintf('\n--- เริ่มทดสอบความถี่ PWM = %d Hz ---\n', f_hz);

    for t = 1:num_trials
        fprintf('  >> Trial %d/%d:\n', t, num_trials);
        for d_idx = 1:n_duty
            duty = duty_steps(d_idx);
            pwm_val = dir_sign * round((duty / 100) * 65535);
            set_param([model_name, '/PWM Range'], 'Value', num2str(pwm_val));

            simOut = sim(model_name, 'StopTime', '3');
            [w_arr, i_arr] = extract_signals(simOut, m_I, c_I);

            idx_ss = round(length(w_arr) * 0.45):length(w_arr);
            w_ss = abs(mean(w_arr(idx_ss)));
            i_ss = abs(mean(i_arr(idx_ss)));

            Vin_eff = (duty / 100) * V_supply;
            if duty > 0 && Vin_eff > 0 && i_ss > 0
                % Electromechanical Efficiency: P_em / P_in = (Ke * w * i) / (Vin * i)
                eff_ss = min(100, (Ke_val * w_ss / Vin_eff) * 100);
            else
                eff_ss = 0;
            end

            w_ts_all{f_idx, d_idx, t} = w_arr;
            i_ts_all{f_idx, d_idx, t} = i_arr;
            speed_mat(f_idx, d_idx, t) = w_ss;
            curr_mat(f_idx, d_idx, t)  = i_ss;
            eff_mat(f_idx, d_idx, t)   = eff_ss;

            fprintf('     Duty %3d%% | w = %6.2f rad/s | i = %5.3f A | Eff = %5.1f%%\n', ...
                duty, w_ss, i_ss, eff_ss);
        end
        stop_motor(model_name);
    end
end

%% 5. สรุปค่าเฉลี่ย & SD และสร้างกราฟเปรียบเทียบ
raw_rows = {};
sum_rows = {};
r_i = 1;
s_i = 1;

for f_idx = 1:n_freq
    f_hz = pwm_freqs(f_idx);
    for d_idx = 1:n_duty
        duty = duty_steps(d_idx);
        Vin_eff = (duty / 100) * V_supply;

        w_t = squeeze(speed_mat(f_idx, d_idx, :));
        i_t = squeeze(curr_mat(f_idx, d_idx, :));
        e_t = squeeze(eff_mat(f_idx, d_idx, :));

        for t = 1:num_trials
            raw_rows(r_i, :) = {f_hz, duty, Vin_eff, t, w_t(t), i_t(t), e_t(t)}; %#ok<SAGROW>
            r_i = r_i + 1;
        end

        sum_rows(s_i, :) = {f_hz, duty, Vin_eff, ...
            mean(w_t), std(w_t), mean(i_t), std(i_t), mean(e_t), std(e_t)}; %#ok<SAGROW>
        s_i = s_i + 1;
    end
end

raw_tbl = cell2table(raw_rows, 'VariableNames', ...
    {'PWM_Freq_Hz', 'Duty_Pct', 'Vin_Avg_V', 'Trial', 'Speed_rad_s', 'Current_A', 'Eff_pct'});
sum_tbl = cell2table(sum_rows, 'VariableNames', ...
    {'PWM_Freq_Hz', 'Duty_Pct', 'Vin_Avg_V', 'Speed_Mean', 'Speed_SD', ...
     'Current_Mean', 'Current_SD', 'Eff_Mean', 'Eff_SD'});

% พล็อตกราฟเปรียบเทียบ 3 รูป
colors = lines(n_freq);

figure('Name', 'Exp 4: Speed vs Duty Cycle', 'Color', 'w');
hold on; grid on;
for f_idx = 1:n_freq
    m_sub = sum_tbl(sum_tbl.PWM_Freq_Hz == pwm_freqs(f_idx), :);
    errorbar(m_sub.Duty_Pct, m_sub.Speed_Mean, m_sub.Speed_SD, '-o', ...
        'LineWidth', 1.8, 'Color', colors(f_idx,:), ...
        'DisplayName', sprintf('%d Hz', pwm_freqs(f_idx)));
end
xlabel('Duty Cycle (%)'); ylabel('Angular Velocity \omega (rad/s)');
title('Speed vs Duty Cycle at Different PWM Frequencies');
legend('Location', 'northwest');

figure('Name', 'Exp 4: Current vs Duty Cycle', 'Color', 'w');
hold on; grid on;
for f_idx = 1:n_freq
    m_sub = sum_tbl(sum_tbl.PWM_Freq_Hz == pwm_freqs(f_idx), :);
    errorbar(m_sub.Duty_Pct, m_sub.Current_Mean, m_sub.Current_SD, '-s', ...
        'LineWidth', 1.8, 'Color', colors(f_idx,:), ...
        'DisplayName', sprintf('%d Hz', pwm_freqs(f_idx)));
end
xlabel('Duty Cycle (%)'); ylabel('Current (A)');
title('Current vs Duty Cycle at Different PWM Frequencies');
legend('Location', 'northwest');

figure('Name', 'Exp 4: Efficiency vs Duty Cycle', 'Color', 'w');
hold on; grid on;
for f_idx = 1:n_freq
    m_sub = sum_tbl(sum_tbl.PWM_Freq_Hz == pwm_freqs(f_idx), :);
    errorbar(m_sub.Duty_Pct, m_sub.Eff_Mean, m_sub.Eff_SD, '-^', ...
        'LineWidth', 1.8, 'Color', colors(f_idx,:), ...
        'DisplayName', sprintf('%d Hz', pwm_freqs(f_idx)));
end
xlabel('Duty Cycle (%)'); ylabel('Electromechanical Efficiency (%)');
title('Efficiency vs Duty Cycle at Different PWM Frequencies');
legend('Location', 'southeast');

%% 6. บันทึกลง Excel
excel_file = fullfile(script_dir, 'Lab2_1_Exp4_PWM_Data.xlsx');
writetable(raw_tbl, excel_file, 'Sheet', 'Exp4_Raw_Trials');

% บันทึก time series สำหรับ Exp 6 (FFT/Bode) — ไฟล์ .mat ขนาดเล็ก
save(fullfile(script_dir, 'exp4_timeseries.mat'), 'w_ts_all', 'i_ts_all', 'pwm_freqs', 'duty_steps', 'num_trials', 'Ke_val');
fprintf('>> บันทึก exp4_timeseries.mat แล้ว\n');
writetable(sum_tbl, excel_file, 'Sheet', 'Exp4_Summary');
fprintf('\n>> บันทึกผล Exp 4 ลงไฟล์ "%s" เรียบร้อยแล้ว!\n', excel_file);

%% Local Helper Functions
function [w_arr, i_arr] = extract_signals(simOut, m_I, c_I)
    if isprop(simOut, 'speed_data'), w_ts = simOut.speed_data;
    else, w_ts = evalin('base', 'speed_data'); end
    if isprop(simOut, 'current_data'), i_ts = simOut.current_data;
    else, i_ts = evalin('base', 'current_data'); end
    w_arr = squeeze(double(w_ts.Data));
    raw_i = squeeze(double(i_ts.Data));
    i_arr = m_I * raw_i + c_I;
end

function stop_motor(model_name)
    set_param([model_name, '/PWM Range'], 'Value', '0');
    sim(model_name, 'StopTime', '0.5');
end
