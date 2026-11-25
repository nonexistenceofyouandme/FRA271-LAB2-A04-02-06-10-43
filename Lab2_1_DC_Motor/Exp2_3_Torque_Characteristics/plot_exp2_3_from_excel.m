% =========================================================================
% plot_exp2_3_from_excel.m
% วาดกราฟจาก Lab2_1_DCMotor_Torque_Data.xlsx โดยไม่ต้องรัน exp2_3_motor_torque
% (ใช้ได้กับไฟล์ที่ได้จากการรันครั้งล่าสุด)
% บันทึกรูป PNG 2 ไฟล์ในโฟลเดอร์เดียวกับสคริปต์นี้
% =========================================================================
clear; close all; clc;

script_dir = fileparts(mfilename('fullpath'));
excel_file = fullfile(script_dir, 'Lab2_1_DCMotor_Torque_Data.xlsx');
if ~isfile(excel_file)
    error('ไม่พบไฟล์ %s', excel_file);
end

% ---- อ่านข้อมูล --------------------------------------------------------
char_tbl = readtable(excel_file, 'Sheet', 'Exp3_Characteristics_12V');
raw_tbl  = readtable(excel_file, 'Sheet', 'Exp2_Raw_Trials');

tau   = char_tbl.Torque_Nm;
w     = char_tbl.Speed_rad_s;
i_a   = char_tbl.Current_A;
pout  = char_tbl.P_out_W;
eff   = char_tbl.Efficiency_pct;

% ---- Figure 1: Characteristic curves 12 V ------------------------------
[pmax, idx_pmax] = max(pout);
[emax, idx_emax] = max(eff);

f1 = figure('Name', 'Exp 3: DC Motor Characteristics at 12V', 'Color', 'w');
subplot(2,2,1);
plot(tau, w, 'b-', 'LineWidth', 2); grid on;
xlabel('Torque \tau_L (N\cdotm)'); ylabel('Speed \omega (rad/s)');
title('Speed vs Torque (12V)');

subplot(2,2,2);
plot(tau, i_a, 'r-', 'LineWidth', 2); grid on;
xlabel('Torque \tau_L (N\cdotm)'); ylabel('Current i (A)');
title('Current vs Torque (12V)');

subplot(2,2,3);
plot(tau, pout, 'm-', 'LineWidth', 2); hold on;
plot(tau(idx_pmax), pmax, 'ko', 'MarkerFaceColor', 'y'); grid on;
xlabel('Torque \tau_L (N\cdotm)'); ylabel('Power Out (W)');
title(sprintf('Power vs Torque (P_{max} = %.2f W)', pmax));

subplot(2,2,4);
plot(tau, eff, 'g-', 'LineWidth', 2); hold on;
plot(tau(idx_emax), emax, 'ko', 'MarkerFaceColor', 'y'); grid on;
xlabel('Torque \tau_L (N\cdotm)'); ylabel('Efficiency \eta (%)');
title(sprintf('Efficiency vs Torque (\\eta_{max} = %.1f%%)', emax));

% ---- Figure 2: Speed-Torque ที่แรงดันต่างๆ (ค่าเฉลี่ยจาก raw trials) --
duties = unique(raw_tbl.Duty_Pct);
f2 = figure('Name', 'Exp 3: Speed-Torque at Different Voltages', 'Color', 'w');
hold on; grid on;
colors = lines(numel(duties));
for k = 1:numel(duties)
    rows = raw_tbl.Duty_Pct == duties(k);
    w_nl = mean(raw_tbl.w_NL_rad_s(rows), 'omitnan');
    t_st = mean(raw_tbl.Tau_ST_Nm(rows), 'omitnan');
    vin  = mean(raw_tbl.Vin_V(rows), 'omitnan');
    t_i = linspace(0, t_st, 50);
    w_i = w_nl * (1 - t_i / t_st);   % เส้นตรงจาก (0, w_NL) ถึง (tau_ST, 0)
    plot(t_i, w_i, 'LineWidth', 2, 'Color', colors(k,:), ...
        'DisplayName', sprintf('%d%% (%.1fV)', duties(k), vin));
end
xlabel('Torque \tau_L (N\cdotm)'); ylabel('Speed \omega (rad/s)');
title('Speed vs Torque at Different PWM Voltages');
legend('Location', 'best');

% ---- บันทึกรูป ---------------------------------------------------------
exportgraphics(f1, fullfile(script_dir, 'Exp3_Characteristics_12V.png'), 'Resolution', 300);
exportgraphics(f2, fullfile(script_dir, 'Exp3_Speed_Torque_Voltages.png'), 'Resolution', 300);
fprintf('>> บันทึกรูป 2 ไฟล์ในโฟลเดอร์ %s\n', script_dir);
