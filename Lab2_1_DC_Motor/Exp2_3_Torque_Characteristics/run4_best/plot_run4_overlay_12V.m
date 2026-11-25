% =========================================================================
% plot_run4_overlay_12V.m
% ซ้อน ω, i, P_out, η ทั้ง 4 เส้นในกราฟเดียวที่ 12 V (แบบ RMX Lecture 11 สไลด์ 28 แต่รวมเป็นกราฟเดียว)
% ค่าแต่ละเส้นถูก normalize ให้ค่าสูงสุดเป็น 1 เพื่อให้ใส่ในแกนเดียวกันได้
% ค่าจริงของแต่ละเส้นแสดงใน legend
% ค่าที่ใช้: แถว 100 % ของ Exp2_Summary_Constants ใน run4
% =========================================================================
clear; close all; clc;

script_dir = fileparts(mfilename('fullpath'));
excel_file = fullfile(script_dir, 'Lab2_1_DCMotor_Torque_Data.xlsx');
if ~isfile(excel_file)
    error('ไม่พบไฟล์ %s', excel_file);
end

S   = readtable(excel_file, 'Sheet', 'Exp2_Summary_Constants');
k   = find(S.Duty_Pct == 100, 1);
V   = S.Vin_V(k);
wNL = S.w_NL_rad_s(k);
tST = S.Tau_ST_Nm(k);
iNL = S.i_NL_A(k);
iST = S.i_ST_A(k);

% ---- คำนวณตามสไลด์ 25–28 ---------------------------------------------------
tau = linspace(0, tST, 400);
w   = wNL * (1 - tau / tST);             % สไลด์ 25
i   = iNL + (iST - iNL) * tau / tST;     % สไลด์ 26
P   = tau .* w;                           % สไลด์ 27
Pin = V * i;
eta = 100 * P ./ Pin;                     % สไลด์ 28

[Pmax, ip]   = max(P);
[etamax, ie] = max(eta);

% ---- Figure: ซ้อนทุกเส้นในแกนเดียว ----------------------------------------
f = figure('Name', 'DC Motor Characteristics Overlay 12 V', 'Color', 'w', 'Position', [100 100 900 600]);
hold on; grid on; box on;

plot(tau, w / wNL, 'b-', 'LineWidth', 2.2, ...
    'DisplayName', sprintf('\\omega / \\omega_{NL}  (\\omega_{NL} = %.1f rad/s)', wNL));
plot(tau, i / iST, 'r-', 'LineWidth', 2.2, ...
    'DisplayName', sprintf('i / i_{ST}  (i_{ST} = %.2f A)', iST));
plot(tau, P / Pmax, 'm-', 'LineWidth', 2.2, ...
    'DisplayName', sprintf('P_{out} / P_{max}  (P_{max} = %.2f W)', Pmax));
plot(tau, eta / etamax, 'g-', 'LineWidth', 2.2, ...
    'DisplayName', sprintf('\\eta / \\eta_{max}  (\\eta_{max} = %.1f %%)', etamax));

% เส้นแนวตั้งที่จุด P_max และ η_max
xline(tau(ip), 'm:', 'LineWidth', 1.2, 'HandleVisibility', 'off');
xline(tau(ie), 'g:', 'LineWidth', 1.2, 'HandleVisibility', 'off');
text(tau(ip), 1.03, sprintf('\\tau_{P_{max}} = %.3f', tau(ip)), 'Color', 'm', ...
    'HorizontalAlignment', 'center', 'FontSize', 10);
text(tau(ie), 0.94, sprintf('\\tau_{\\eta_{max}} = %.3f', tau(ie)), 'Color', 'g', ...
    'HorizontalAlignment', 'center', 'FontSize', 10);

xlabel('Torque \tau_L (N\cdotm)', 'FontSize', 13);
ylabel('Normalized value (max = 1)', 'FontSize', 13);
title(sprintf('DC Motor Characteristics at %d V (run 4): \\omega, i, P_{out}, \\eta vs \\tau_L', V), 'FontSize', 14);
legend('Location', 'northeast', 'FontSize', 10);
xlim([0, tST]); ylim([0, 1.12]);
set(gca, 'FontSize', 12);

fprintf('>> 12 V: P_max = %.2f W ที่ τ = %.4f N·m\n', Pmax, tau(ip));
fprintf('>> 12 V: η_max = %.1f %% ที่ τ = %.4f N·m\n', etamax, tau(ie));

exportgraphics(f, fullfile(script_dir, 'Characteristic_overlay_12V_run4.png'), 'Resolution', 300);
fprintf('>> บันทึก Characteristic_overlay_12V_run4.png แล้ว\n');
