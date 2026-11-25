1% =========================================================================
% Lab 2.1: Brushed DC Motor - Exp 2 & Exp 3 (Digital Scale Edition)
% เก็บข้อมูล No-Load และ Stall Torque ด้วยตาชั่งดิจิทัล -> คำนวณ Kt, Ke, R
% สร้างกราฟ Motor Characteristic Curves 4 เส้น + ส่งออกลง Excel
% =========================================================================
clear; clc; close all;

%% 1. ตั้งค่าพารามิเตอร์เบื้องต้น (กรุณาตรวจสอบก่อนรันทุกครั้ง)
stm32_com_port = 'COM11';     % เปลี่ยนให้ตรงกับ Device Manager
pwm_freq_hz    = 2000;        % ความถี่ PWM คงที่ (Hz) ตามค่ามาตรฐาน MotorXploer.slx
% ตัวคูณความเร็ว: 1 = ใช้ค่าตรงจาก Waijung input (Host Serial Rx1/2) ไม่ปรับ
speed_scale    = 1;
V_supply       = 12.0;        % แรงดันไฟเลี้ยงจาก Step Down (V)

% *** สำคัญ: วัดระยะแขนก้านกดตาชั่งจริง (จากกึ่งกลางเพลาถึงจุดแตะตาชั่ง) ***
L_arm_cm = input('กรอกความยาวก้านวัดแรงบิด L_arm (หน่วย cm, เช่น 10): ');
L_arm_m  = L_arm_cm / 100;
g        = 9.81;

% ทิศทางการหมุน: ใส่ -1 หรือ +1 เพื่อให้ก้าน "กดลง" บนตาชั่งดิจิทัล
dir_sign = -1;

% ระดับ Duty Cycle ที่ต้องการทดสอบ (%) และจำนวนรอบทำซ้ำ
duty_steps = [25, 50, 75, 100];
num_trials = 3;

% ค่า Calibration ของ Current Sensor (จาก Hall_Current_Calibration_Eq.txt)
m_I = 0.01500407;
c_I = -31.51092681;

%% 2. เตรียมโมเดล Simulink (MotorXploer.slx)
script_dir = fileparts(mfilename('fullpath'));
repo_root  = fileparts(fileparts(script_dir));
sim_dir    = fullfile(repo_root, 'FRA271_LAB2_ACTUATOR_FRAB12-main', 'DC Motor and Stepper');
if exist(sim_dir, 'dir')
    addpath(sim_dir);
else
    error('ไม่พบโฟลเดอร์ %s กรุณาตรวจสอบตำแหน่งไฟล์ MotorXploer.slx', sim_dir);
end
model_name = 'MotorXploer';

if ~bdIsLoaded(model_name)
    fprintf('>> กำลังเปิด %s.slx...\n', model_name);
    open_system(model_name);
end

% ลบบล็อก Slider ถ้ามี (ป้องกันการรีเซ็ต PWM เป็น 0)
if ~isempty(find_system(model_name, 'SearchDepth', 1, 'Name', 'Slider'))
    delete_block([model_name, '/Slider']);
end

% ตั้งค่า Solver เป็น Fixed-step discrete (0.001s)
set_param(model_name, 'SolverType', 'Fixed-step', ...
    'Solver', 'FixedStepDiscrete', 'FixedStep', '0.001', ...
    'EnablePacing', 'on', 'PacingRate', '1');
warning('off', 'Simulink:Engine:SourceInheritedSampleTime');

% บังคับ SampleTime = 0.001 ให้ Constant และ Serial Blocks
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

% ตั้งค่า Motor Frequency คงที่
set_param([model_name, '/Motor Frequency'], 'Value', num2str(pwm_freq_hz));

% สร้างหรืออัปเดต To Workspace สำหรับ Speed (Rx1/2) และ Current (Rx1/4)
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

%% 3. Part A: เก็บข้อมูล No-Load (ถอดก้านออก / ยกพ้นตาชั่ง)
fprintf('\n=================================================================\n');
fprintf('  PART A: การทดลองสภาวะ No-Load (ปล่อยมอเตอร์หมุนอิสระ)\n');
fprintf('=================================================================\n');
input('ถอดก้านวัดแรงบิดออก หรือจัดไม่ให้แตะตาชั่ง แล้วกด Enter เพื่อเริ่ม...', 's');

n_duty = length(duty_steps);
nl_speed = zeros(n_duty, num_trials);
nl_curr  = zeros(n_duty, num_trials);

for i = 1:n_duty
    duty = duty_steps(i);
    pwm_val = dir_sign * round((duty / 100) * 65535);
    set_param([model_name, '/PWM Range'], 'Value', num2str(pwm_val));

    for t = 1:num_trials
        fprintf('  [No-Load] Duty = %3d%% | Trial %d/%d (กำลังเก็บ 4 วินาที)...\n', duty, t, num_trials);
        simOut = sim(model_name, 'StopTime', '4');

        [w_arr, i_arr] = extract_signals(simOut, m_I, c_I, speed_scale);
        idx_ss = round(length(w_arr) * 0.4):length(w_arr);

        nl_speed(i, t) = abs(mean(w_arr(idx_ss)));
        nl_curr(i, t)  = abs(mean(i_arr(idx_ss)));

        fprintf('    -> w_NL = %.3f rad/s (%.1f rpm) | i_NL = %.3f A\n', ...
            nl_speed(i, t), nl_speed(i, t)*60/(2*pi), nl_curr(i, t));
    end
end
stop_motor(model_name); % ส่งคำสั่ง PWM = 0 ไปหยุดมอเตอร์จริง

%% 4. Part B: เก็บข้อมูล Stall Torque (ก้านกดลงบนตาชั่งดิจิทัล)
fprintf('\n=================================================================\n');
fprintf('  PART B: การทดลองสภาวะ Stall Torque (ก้านกดบนตาชั่งดิจิทัล)\n');
fprintf('  คำเตือน: รันสั้นๆ 2.5 วินาที/ครั้ง แล้วพักมอเตอร์ 10 วินาทีป้องกันความร้อน\n');
fprintf('=================================================================\n');
input('ประกอบก้านให้ปลายกดตั้งฉากกับตาชั่ง กด Tare (0.0 g) แล้วกด Enter...', 's');

st_mass_g = zeros(n_duty, num_trials);
st_torque = zeros(n_duty, num_trials);
st_curr   = zeros(n_duty, num_trials);

for i = 1:n_duty
    duty    = duty_steps(i);                                  % แก้: เดิมไม่ได้อัปเดต duty ใน Part B จึงค้างที่ 100%
    pwm_val = dir_sign * round((duty / 100) * 65535);
    for t = 1:num_trials

        input(sprintf('\n  [Stall] Duty = %3d%% | Trial %d/%d -> กด Tare ที่ตาชั่ง แล้วกด Enter เพื่อจ่ายไฟ 2.5 วิ...', ...
            duty, t, num_trials), 's');

        set_param([model_name, '/PWM Range'], 'Value', num2str(pwm_val));
        simOut = sim(model_name, 'StopTime', '2.5');
        stop_motor(model_name); % ส่งคำสั่ง PWM = 0 ไปหยุดมอเตอร์ทันทีหลังจบ 2.5 วิ

        [~, i_arr] = extract_signals(simOut, m_I, c_I, speed_scale);
        idx_ss = round(length(i_arr) * 0.4):length(i_arr);
        st_curr(i, t) = abs(mean(i_arr(idx_ss)));

        mass_val = input('    -> กรอกน้ำหนักที่อ่านได้จากตาชั่ง (กรัม, g): ');
        st_mass_g(i, t) = mass_val;
        st_torque(i, t) = (mass_val / 1000) * g * L_arm_m;

        fprintf('    -> Tau_ST = %.4f N.m | i_ST = %.3f A\n', st_torque(i, t), st_curr(i, t));
        if duty >= 75 && t < num_trials
            fprintf('    (พักมอเตอร์สักครู่ก่อนรอบถัดไป...)\n');
        end
    end
end

%% 5. คำนวณค่าเฉลี่ย, SD และ Motor Constants (Kt, Ke, R)
Vin_vec = (duty_steps(:) / 100) * V_supply;

w_NL_mean   = mean(nl_speed, 2);   w_NL_sd   = std(nl_speed, 0, 2);
i_NL_mean   = mean(nl_curr, 2);    i_NL_sd   = std(nl_curr, 0, 2);
Tau_ST_mean = mean(st_torque, 2);  Tau_ST_sd = std(st_torque, 0, 2);
i_ST_mean   = mean(st_curr, 2);    i_ST_sd   = std(st_curr, 0, 2);

R_vec  = Vin_vec ./ i_ST_mean;
% ตาม RMX Lecture 11 (สไลด์ 24–26): ที่ ω = 0 จะได้ τ_ST = Km·i_ST
Kt_vec = Tau_ST_mean ./ i_ST_mean;
Ke_vec = (Vin_vec - i_NL_mean .* R_vec) ./ w_NL_mean;

% Least-squares ผ่านจุดกำเนิด: τ_ST = Km·i_ST (ไม่มี intercept)
Kt_slope = (i_ST_mean' * Tau_ST_mean) / (i_ST_mean' * i_ST_mean);

fprintf('\n=================================================================\n');
fprintf('  สรุปค่า Motor Constants (เทียบแต่ละแรงดัน)\n');
fprintf('=================================================================\n');
summary_tbl = table(duty_steps(:), Vin_vec, w_NL_mean, w_NL_sd, i_NL_mean, i_NL_sd, ...
    Tau_ST_mean, Tau_ST_sd, i_ST_mean, i_ST_sd, R_vec, Kt_vec, Ke_vec, ...
    'VariableNames', {'Duty_Pct', 'Vin_V', 'w_NL_rad_s', 'w_NL_SD', 'i_NL_A', 'i_NL_SD', ...
    'Tau_ST_Nm', 'Tau_ST_SD', 'i_ST_A', 'i_ST_SD', 'R_ohm', 'Kt_Nm_A', 'Ke_Vs_rad'});
disp(summary_tbl);
fprintf('>> Kt จากความชันกราฟ (Linear Fit) = %.4f N.m/A\n', Kt_slope);

%% 6. สร้าง Motor Characteristic Curves (Exp 3) ที่ 12V (Duty 100%)
idx12 = find(duty_steps == 100, 1);
if isempty(idx12), idx12 = n_duty; end

tau_grid = linspace(0, Tau_ST_mean(idx12), 100)';
w_curve  = -(w_NL_mean(idx12) / Tau_ST_mean(idx12)) * tau_grid + w_NL_mean(idx12);
i_curve  = ((i_ST_mean(idx12) - i_NL_mean(idx12)) / Tau_ST_mean(idx12)) * tau_grid + i_NL_mean(idx12);
Pout_curve = tau_grid .* w_curve;
Pin_curve  = Vin_vec(idx12) .* i_curve;
Eff_curve  = (Pout_curve ./ Pin_curve) * 100;

[eff_max, idx_eff] = max(Eff_curve);
[p_max, idx_pmax]  = max(Pout_curve);

fprintf('\n>> จุดประสิทธิภาพสูงสุดที่ %.1f V: Eff_max = %.2f%% (ที่ Torque = %.4f N.m, Speed = %.2f rad/s, Current = %.3f A)\n', ...
    Vin_vec(idx12), eff_max, tau_grid(idx_eff), w_curve(idx_eff), i_curve(idx_eff));
fprintf('>> กำลังกลสูงสุด P_max = %.3f W (ที่ Torque = %.4f N.m)\n', p_max, tau_grid(idx_pmax));

%% 7. พล็อตกราฟ Characteristic Curves
h_fig1 = figure('Name', 'Exp 3: DC Motor Characteristics at 12V', 'Color', 'w');
subplot(2,2,1);
plot(tau_grid, w_curve, 'b-', 'LineWidth', 2); grid on;
xlabel('Torque \tau_L (N\cdotm)'); ylabel('Speed \omega (rad/s)');
title('Speed vs Torque (12V)');

subplot(2,2,2);
plot(tau_grid, i_curve, 'r-', 'LineWidth', 2); grid on;
xlabel('Torque \tau_L (N\cdotm)'); ylabel('Current i (A)');
title('Current vs Torque (12V)');

subplot(2,2,3);
plot(tau_grid, Pout_curve, 'm-', 'LineWidth', 2); hold on;
plot(tau_grid(idx_pmax), p_max, 'ko', 'MarkerFaceColor', 'y'); grid on;
xlabel('Torque \tau_L (N\cdotm)'); ylabel('Power Out (W)');
title(sprintf('Power vs Torque (P_{max} = %.2f W)', p_max));

subplot(2,2,4);
plot(tau_grid, Eff_curve, 'g-', 'LineWidth', 2); hold on;
plot(tau_grid(idx_eff), eff_max, 'ko', 'MarkerFaceColor', 'y'); grid on;
xlabel('Torque \tau_L (N\cdotm)'); ylabel('Efficiency \eta (%)');
title(sprintf('Efficiency vs Torque (\\eta_{max} = %.1f%%)', eff_max));

h_fig2 = figure('Name', 'Exp 3: Speed-Torque at Different Voltages', 'Color', 'w');
hold on; grid on;
colors = lines(n_duty);
for i = 1:n_duty
    t_i = linspace(0, Tau_ST_mean(i), 50);
    w_i = -(w_NL_mean(i) / Tau_ST_mean(i)) * t_i + w_NL_mean(i);
    plot(t_i, w_i, 'LineWidth', 2, 'Color', colors(i,:), ...
        'DisplayName', sprintf('%d%% (%.1fV)', duty_steps(i), Vin_vec(i)));
end
xlabel('Torque \tau_L (N\cdotm)'); ylabel('Speed \omega (rad/s)');
title('Speed vs Torque at Different PWM Voltages');
legend('Location', 'best');

%% 8. บันทึกข้อมูลทั้งหมดลง Excel ในโฟลเดอร์เดียวกับสคริปต์นี้
excel_file = fullfile(script_dir, 'Lab2_1_DCMotor_Torque_Data.xlsx');

raw_rows = {};
row_idx = 1;
for i = 1:n_duty
    Vin_i = Vin_vec(i);
    for t = 1:num_trials
        R_t  = Vin_i / st_curr(i,t);
        Kt_t = st_torque(i,t) / st_curr(i,t);   % RMX Lecture 11: Km = τ_ST / i_ST
        Ke_t = (Vin_i - nl_curr(i,t) * R_t) / nl_speed(i,t);
        raw_rows(row_idx, :) = {duty_steps(i), Vin_i, t, ...
            nl_speed(i,t), nl_curr(i,t), st_mass_g(i,t), st_torque(i,t), st_curr(i,t), ...
            R_t, Kt_t, Ke_t}; %#ok<SAGROW>
        row_idx = row_idx + 1;
    end
end
raw_tbl = cell2table(raw_rows, 'VariableNames', ...
    {'Duty_Pct', 'Vin_V', 'Trial', 'w_NL_rad_s', 'i_NL_A', 'Scale_Mass_g', ...
     'Tau_ST_Nm', 'i_ST_A', 'R_ohm', 'Kt_Nm_A', 'Ke_Vs_rad'});
writetable(raw_tbl, excel_file, 'Sheet', 'Exp2_Raw_Trials');
writetable(summary_tbl, excel_file, 'Sheet', 'Exp2_Summary_Constants');

char_tbl = table(tau_grid, w_curve, i_curve, Pout_curve, Pin_curve, Eff_curve, ...
    'VariableNames', {'Torque_Nm', 'Speed_rad_s', 'Current_A', 'P_out_W', 'P_in_W', 'Efficiency_pct'});
writetable(char_tbl, excel_file, 'Sheet', 'Exp3_Characteristics_12V');

fprintf('\n>> บันทึกไฟล์ "%s" เรียบร้อยแล้ว (3 Sheets)!\n', excel_file);

%% 9. บันทึกรูปกราฟเป็น PNG ในโฟลเดอร์เดียวกับสคริปต์
% shortcut: ชื่อไฟล์คงที่ รันซ้ำจะเขียนทับรูปเดิม, ย้ายรูปเดิมออกก่อนถ้าต้องการเก็บ
exportgraphics(h_fig1, fullfile(script_dir, 'Exp3_Characteristics_12V.png'), 'Resolution', 300);
exportgraphics(h_fig2, fullfile(script_dir, 'Exp3_Speed_Torque_Voltages.png'), 'Resolution', 300);
fprintf('>> บันทึกรูปกราฟ 2 ไฟล์ (PNG) เรียบร้อยแล้ว\n');

%% Local Helper Function
function [w_arr, i_arr] = extract_signals(simOut, m_I, c_I, speed_scale)
    if isprop(simOut, 'speed_data')
        w_ts = simOut.speed_data;
    else
        w_ts = evalin('base', 'speed_data');
    end
    if isprop(simOut, 'current_data')
        i_ts = simOut.current_data;
    else
        i_ts = evalin('base', 'current_data');
    end
    w_arr = speed_scale * squeeze(double(w_ts.Data));
    raw_i = squeeze(double(i_ts.Data));
    i_arr = m_I * raw_i + c_I;
end

function stop_motor(model_name)
    set_param([model_name, '/PWM Range'], 'Value', '0');
    sim(model_name, 'StopTime', '0.5');
end
