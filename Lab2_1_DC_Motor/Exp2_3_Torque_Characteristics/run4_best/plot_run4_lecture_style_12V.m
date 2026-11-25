% =========================================================================
% plot_run4_lecture_style_12V.m
% กราฟเดียวแบบ DC Motor Performance (ตัวอย่างในสไลด์) ที่ 12 V
%   แกนซ้าย   : Speed (rpm) และแกนล่าง Torque (N·m)
%   แกนขวา 3 แกน: Current (A), Power out (W), Efficiency (%)
% ทุกเส้น normalize ลง [0,1] บนแกนหลัก แกนขวาแต่ละแกนแสดงค่าจริง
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
eta = 100 * P ./ (V * i);                 % สไลด์ 28
rpm = w * 60 / (2*pi);

rpm_max = wNL * 60 / (2*pi);
i_max   = max(i);
P_max   = max(P);
eta_max = max(eta);
[~, ip] = max(P);
[~, ie] = max(eta);

% ---- แกนหลัก: ซ้าย = Speed (rpm), ล่าง = Torque -------------------------
f   = figure('Name', 'DC Motor Performance 12 V', 'Color', 'w', 'Position', [100 100 1100 640]);
pos = [0.08 0.14 0.60 0.78];
ax0 = axes('Position', pos); hold(ax0, 'on'); grid(ax0, 'on'); box(ax0, 'on');

c_spd = [0.12 0.40 0.60];
c_cur = [0.85 0.10 0.10];
c_pow = [0.70 0.62 0.50];
c_eff = [0.10 0.60 0.15];

h1 = plot(ax0, tau, rpm / rpm_max, '-', 'Color', c_spd, 'LineWidth', 2.5);
h2 = plot(ax0, tau, i / i_max,     '-', 'Color', c_cur, 'LineWidth', 2.5);
h3 = plot(ax0, tau, P / P_max,     '-', 'Color', c_pow, 'LineWidth', 2.5);
h4 = plot(ax0, tau, eta / eta_max, '-', 'Color', c_eff, 'LineWidth', 2.5);

% จุด max ของ P และ η
plot(ax0, tau(ip), 1, 'o', 'MarkerSize', 7, 'MarkerFaceColor', 'y', 'Color', 'k', 'HandleVisibility', 'off');
plot(ax0, tau(ie), 1, 'o', 'MarkerSize', 7, 'MarkerFaceColor', 'y', 'Color', 'k', 'HandleVisibility', 'off');

xlim(ax0, [0, tST]); ylim(ax0, [0, 1.05]);
ax0.YTick = linspace(0, 1, 6);
ax0.YTickLabel = arrayfun(@(v) sprintf('%.0f', v), linspace(0, rpm_max, 6), 'UniformOutput', false);
ax0.XTick = linspace(0, tST, 7);
ax0.XTickLabel = arrayfun(@(v) sprintf('%.3f', v), linspace(0, tST, 7), 'UniformOutput', false);
ylabel(ax0, 'Speed (rpm)', 'FontSize', 13, 'Color', c_spd);
xlabel(ax0, 'Torque \tau_L (N\cdotm)', 'FontSize', 13);
set(ax0, 'FontSize', 11, 'YColor', c_spd);
title(ax0, sprintf('DC Motor Performance at %d V (run 4)', V), 'FontSize', 14);
legend(ax0, [h1 h2 h3 h4], ...
    {sprintf('Speed (rpm), max %.0f', rpm_max), ...
     sprintf('Current (A), max %.2f', i_max), ...
     sprintf('Power out (W), max %.2f at \\tau = %.3f', P_max, tau(ip)), ...
     sprintf('Efficiency (%%), max %.1f at \\tau = %.3f', eta_max, tau(ie))}, ...
    'Location', 'northeast', 'FontSize', 9);

% ---- แกนขวา: แยกแกนซ้อนแต่ละตัว ------------------------------------------
right = struct('max', {i_max, P_max, eta_max}, ...
               'label', {'Current (A)', 'Power out (W)', 'Efficiency (%)'}, ...
               'color', {c_cur, c_pow, c_eff});
for n = 1:numel(right)
    shift = 0.065 * n;
    axn = axes('Position', [pos(1) + pos(3) + shift - 0.065 + 0.0, pos(2), 0.0001, pos(4)], ...
               'Color', 'none', 'Box', 'off');
    % หมายเหตุ: axes ความกว้างเกือบศูนย์ ใช้เฉพาะให้แกนขวาแสดงตัวเลข
    axn.YLim = [0, 1.05];
    axn.YAxisLocation = 'right';
    axn.XTick = [];
    axn.XColor = 'none';
    axn.YTick = linspace(0, 1, 6);
    axn.YTickLabel = arrayfun(@(v) sprintf('%.3g', v), linspace(0, right(n).max, 6), 'UniformOutput', false);
    axn.YColor = right(n).color;
    axn.FontSize = 11;
    ylabel(axn, right(n).label, 'FontSize', 12, 'Color', right(n).color);
end

fprintf('>> 12 V: P_max = %.2f W ที่ τ = %.4f N·m\n', P_max, tau(ip));
fprintf('>> 12 V: η_max = %.1f %% ที่ τ = %.4f N·m\n', eta_max, tau(ie));

exportgraphics(f, fullfile(script_dir, 'Characteristic_lecture_style_12V_run4.png'), 'Resolution', 300);
fprintf('>> บันทึก Characteristic_lecture_style_12V_run4.png แล้ว\n');
