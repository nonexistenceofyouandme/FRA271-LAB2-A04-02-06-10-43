% =========================================================================
% plot_run4_characteristic.m
% กราฟ Speed-Torque characteristic รวมทุกแรงดันในกราฟเดียว (แบบ RMX Lecture 11 สไลด์ 34)
% + คำนวณ P_max, η_max ที่ 12 V จากสมการสไลด์ 26–28
% อ่านจาก Lab2_1_DCMotor_Torque_Data.xlsx ในโฟลเดอร์เดียวกับสคริปต์นี้
% =========================================================================
clear; close all; clc;

script_dir = fileparts(mfilename('fullpath'));
excel_file = fullfile(script_dir, 'Lab2_1_DCMotor_Torque_Data.xlsx');
if ~isfile(excel_file)
    error('ไม่พบไฟล์ %s', excel_file);
end

S = readtable(excel_file, 'Sheet', 'Exp2_Summary_Constants');
duty   = S.Duty_Pct;
Vin    = S.Vin_V;
w_NL   = S.w_NL_rad_s;
tau_ST = S.Tau_ST_Nm;
i_NL   = S.i_NL_A;
i_ST   = S.i_ST_A;
Kt     = S.Kt_Nm_A;
Ke     = S.Ke_Vs_rad;

% ---- Figure: speed-torque ทุกแรงดันทับกัน ------------------------------
f = figure('Name', 'Speed-Torque Characteristic', 'Color', 'w', 'Position', [100 100 900 600]);
hold on; grid on; box on;
colors = lines(numel(duty));
for k = 1:numel(duty)
    t_k = linspace(0, tau_ST(k), 100);
    w_k = w_NL(k) * (1 - t_k / tau_ST(k));       % สไลด์ 25: ω = −(ω_NL/τ_ST)·τ + ω_NL
    plot(t_k, w_k, '-', 'LineWidth', 2.2, 'Color', colors(k,:), ...
        'DisplayName', sprintf('%d %% (%.0f V)', duty(k), Vin(k)));
    % จุด no-load และ stall ของแต่ละแรงดัน
    plot(0, w_NL(k), 'o', 'MarkerSize', 6, 'MarkerFaceColor', colors(k,:), 'Color', colors(k,:), 'HandleVisibility', 'off');
    plot(tau_ST(k), 0, 's', 'MarkerSize', 6, 'MarkerFaceColor', colors(k,:), 'Color', colors(k,:), 'HandleVisibility', 'off');
    text(0.003, w_NL(k) + 4, sprintf('\\omega_{NL} = %.1f', w_NL(k)), 'FontSize', 9, 'Color', colors(k,:));
    text(tau_ST(k), 8, sprintf('\\tau_{ST} = %.3f', tau_ST(k)), 'FontSize', 9, ...
        'Color', colors(k,:), 'HorizontalAlignment', 'center');
end
xlabel('Torque \tau_L (N\cdotm)', 'FontSize', 13);
ylabel('Speed \omega (rad/s)', 'FontSize', 13);
title('DC Motor Speed-Torque Characteristic at Different PWM Voltages', 'FontSize', 14);
legend('Location', 'northeast', 'FontSize', 11);
xlim([0, max(tau_ST) * 1.1]); ylim([0, max(w_NL) * 1.1]);
set(gca, 'FontSize', 12);

% ---- คำนวณ P_max และ η_max ที่ 12 V ---------------------------------------
k12 = find(duty == 100, 1);
V   = Vin(k12); wNL = w_NL(k12); tST = tau_ST(k12);
iNL = i_NL(k12); iST = i_ST(k12);
tau = linspace(0, tST, 2000);
w   = wNL * (1 - tau / tST);
i   = iNL + (iST - iNL) * tau / tST;          % สไลด์ 26
P_out = tau .* w;                              % สไลด์ 27
P_in  = V * i;
eta   = 100 * P_out ./ P_in;                   % สไลด์ 28

[Pmax, ip] = max(P_out);
[etamax, ie] = max(eta);
fprintf('\n>> 12 V: P_max = %.2f W ที่ τ = %.4f N·m (ω = %.1f rad/s)\n', Pmax, tau(ip), w(ip));
fprintf('>> 12 V: η_max = %.1f %% ที่ τ = %.4f N·m (ω = %.1f rad/s, i = %.3f A)\n', etamax, tau(ie), w(ie), i(ie));
fprintf('>> Kt (mean) = %.4f N·m/A, Ke (mean) = %.4f V·s/rad\n', mean(Kt), mean(Ke));

% ---- บันทึกรูป -----------------------------------------------------------
exportgraphics(f, fullfile(script_dir, 'Characteristic_Speed_Torque_run4.png'), 'Resolution', 300);
fprintf('>> บันทึก Characteristic_Speed_Torque_run4.png แล้ว\n');
