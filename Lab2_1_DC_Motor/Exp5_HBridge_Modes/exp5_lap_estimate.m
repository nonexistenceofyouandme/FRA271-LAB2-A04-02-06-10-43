% Estimated Locked Anti-Phase (LAP) speed from OUR Sign-Magnitude data (Exp 4, 2 kHz).
% Not a LAP measurement: assumes equal average voltage gives equal speed, and symmetric directions.
here = fileparts(mfilename('fullpath'));
T = readtable(fullfile(here,'..','Exp4_PWM_Control','run1','Lab2_1_Exp4_PWM_Data.xlsx'),'Sheet','Exp4_Summary');
T = T(T.PWM_Freq_Hz==2000,:);
d = T.Duty_Pct; w = T.Speed_Mean; w(w<1) = 0;
assert(all(w(d<=10)==0) && all(w(d>=20)>0), 'dead-zone assumption (stop <=10 %%, move >=20 %%) broken')
p = polyfit(d(d>=20), w(d>=20), 1);                    % fit moving points only
Dm = [50-flipud(d(2:end))/2; 50+d/2];  wm = [-flipud(w(2:end)); w];
Dp = linspace(60,100,50)';  wp = polyval(p, 2*Dp-100);

f = figure('Visible','off','Color','w','Position',[100 100 900 420]);
tiledlayout(1,2,'TileSpacing','compact','Padding','compact');
lims = [0 100; 35 65];  yl = [270 90];  ttl = {'Full range','Zoom around 50 %'};
for k = 1:2
    nexttile; hold on; grid on; box on
    h1 = patch([45 55 55 45], yl(k)*[-1 -1 1 1], [.75 .75 .75], 'EdgeColor','none');
    h2 = patch([40 45 45 40], yl(k)*[-1 -1 1 1], [.91 .91 .91], 'EdgeColor','none');
    patch([55 60 60 55], yl(k)*[-1 -1 1 1], [.91 .91 .91], 'EdgeColor','none')
    h3 = plot(Dp, wp, '--', 'Color',[.85 .33 .1], 'LineWidth',1.5);
    plot(100-Dp, -wp, '--', 'Color',[.85 .33 .1], 'LineWidth',1.5)
    h4 = plot(Dm, wm, 'o', 'Color',[0 .45 .74], 'MarkerFaceColor',[0 .45 .74]);
    xline(50,'k:'); yline(0,'k-')
    xlim(lims(k,:)); ylim(yl(k)*[-1 1]); title(ttl{k})
    xlabel('LAP PWM duty (%)'); ylabel('Speed (rad/s)')
end
text(36, 70, 'D > 50 %: forward'); text(36, 55, 'D = 50 %: stopped'); text(36, -75, 'D < 50 %: reverse')
fontsize(f,'scale',1.3)
lg = legend([h1 h2 h3 h4], {'not rotating (45-55 %)','start point inside','linear fit (model)','SM data (mapped)'}, ...
    'Location','southeast'); lg.FontSize = 9;
exportgraphics(f, fullfile(here,'Exp5_LAP_estimated_speed_report.png'), 'Resolution',220)
exportgraphics(f, fullfile(here,'Exp5_LAP_estimated_speed.png'), 'Resolution',220)
fprintf('fit: w = %.4f*d %+.2f\n', p(1), p(2))
