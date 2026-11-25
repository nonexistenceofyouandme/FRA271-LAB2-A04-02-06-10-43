% =========================================================================
% plot_run4_4panel_12V.m
% กราฟ 4 ช่องที่ 12 V ตามแบบ RMX Lecture 11 สไลด์ 28:
%   ω vs τ, i vs τ, P_out vs τ (พร้อม P_max), η vs τ
% ใช้สมการสไลด์ 25–28 กับค่าที่วัดได้ใน run4 (แถว 100 % ของ Exp2_Summary_Constants)
% =========================================================================
clear; close all; clc;

script_dir = fileparts(mfilename('fullpath'));
excel_file = fullfile(script_dir, 'Lab2_1_DCMotor_Torque_Data.xlsx');
if ~isfile(excel_file)
    error('ไม่พบไฟล์ %s', excel_file);
end

S  = readtable(excel_file, 'Sheet', 'Exp2_Summary_Constants');
k  = find(S.Duty_Pct == 100, 1);
V  = S.Vin_V(k);
wNL = S.w_NL_rad_s(k);
tST = S.Tau_ST_Nm(k);
iNL = S.i_NL_A(k);
iST = S.i_ST_A(k);

% ---- คำนวณตามสไลด์ 25–28 ---------------------------------------------------
tau = linspace(0, tST, 400);
w   = wNL * (1 - tau / tST);             % สไลด์ 25
i   = iNL + (iST - iNL) * tau / tST;     % สไลด์ 26
P   = tau .* w;                           % สไลด์ 27: P_out = τ·ω
Pin = V * i;                              % P_in = V·i
eta = 100 * P ./ Pin;                     % สไลด์ 28

[Pmax, ip] = max(P);
[etamax, ie] = max(eta);

% ---- Figure: 4 ช่อง ---------------------------------------------------------
f = figure('Name', 'DC Motor Characteristics at 12 V', 'Color', 'w', 'Position', [100 100 1000 760]);

subplot(2,2,1); hold on; grid on; box on;
plot(tau, w, 'b-', 'LineWidth', 2);
plot(0, wNL, 'ko', 'MarkerFaceColor', 'c');
plot(tST, 0, 'ks', 'MarkerFaceColor', 'c');
xlabel('Torque \tau_L (N\cdotm)'); ylabel('Speed \omega (rad/s)');
title(sprintf('\\omega_{NL} = %.1f rad/s, \\tau_{ST} = %.3f N\\cdotm', wNL, tST));

subplot(2,2,2); hold on; grid on; box on;
plot(tau, i, 'r-', 'LineWidth', 2);
plot(0, iNL, 'ko', 'MarkerFaceColor', 'c');
plot(tST, iST, 'ks', 'MarkerFaceColor', 'c');
xlabel('Torque \tau_L (N\cdotm)'); ylabel('Current i (A)');
title(sprintf('i_{NL} = %.3f A, i_{ST} = %.2f A', iNL, iST));

subplot(2,2,3); hold on; grid on; box on;
plot(tau, P, 'm-', 'LineWidth', 2);
plot(tau(ip), Pmax, 'ko', 'MarkerFaceColor', 'y');
xlabel('Torque \tau_L (N\cdotm)'); ylabel('Power P_{out} (W)');
title(sprintf('P_{max} = %.2f W at \\tau = %.3f N\\cdotm', Pmax, tau(ip)));

subplot(2,2,4); hold on; grid on; box on;
plot(tau, eta, 'g-', 'LineWidth', 2);
plot(tau(ie), etamax, 'ko', 'MarkerFaceColor', 'y');
xlabel('Torque \tau_L (N\cdotm)'); ylabel('Efficiency \eta (%)');
title(sprintf('\\eta_{max} = %.1f %% at \\tau = %.3f N\\cdotm', etamax, tau(ie)));

sgtitle(sprintf('DC Motor Characteristics at %d V (run 4)', V), 'FontSize', 14);

% ---- ตัวเลขสรุป ------------------------------------------------------------
fprintf('>> 12 V: P_max = %.2f W ที่ τ = %.4f N·m, ω = %.1f rad/s\n', Pmax, tau(ip), w(ip));
fprintf('>> 12 V: η_max = %.1f %% ที่ τ = %.4f N·m, ω = %.1f rad/s, i = %.3f A\n', etamax, tau(ie), w(ie), i(ie));

exportgraphics(f, fullfile(script_dir, 'Characteristic_4panel_12V_run4.png'), 'Resolution', 300);
fprintf('>> บันทึก Characteristic_4panel_12V_run4.png แล้ว\n');
