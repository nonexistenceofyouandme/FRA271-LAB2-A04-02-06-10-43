% =========================================================================
% สคริปต์เก็บข้อมูล Current Sensor (Hall Sensor / Clamp Meter) ร่วมกับ MD20A:
% โหมดอัตโนมัติ: แก้ SampleTime = 0.001 ให้ Serial Tx ยิงข้อมูลจริง -> รัน 5 วิ -> ตัดไฟ -> กรอกแอมป์
% =========================================================================
clear; close all;

fprintf('\n=========================================================================\n');
fprintf('   เริ่มรันโปรแกรมใหม่: เก็บข้อมูล Hall Current Sensor (ADC 12-bit 4096)\n');
fprintf('=========================================================================\n');
drawnow;

% 0. กำหนด COM Port ของบอร์ด STM32 (ตรวจพบในเครื่องคือ COM11)
stm32_com_port = 'COM11';

% 1. ลำดับค่า PWM Range ที่ต้องการทดสอบ (ใน MotorXploer ค่าเต็มสเกลคือ 65535)
% ใส่เครื่องหมายลบ (-) เพื่อกลับทิศทางการหมุนของมอเตอร์
pwm_percent_steps = [0, 10, 20, 30, 40, 50]; 
pwm_raw_steps = -round((pwm_percent_steps / 100) * 65535);
num_points = length(pwm_percent_steps);

% เพิ่ม Path โฟลเดอร์ DC Motor and Stepper เพื่อให้เปิด MotorXploer.slx ได้ทันที
if exist('DC Motor and Stepper', 'dir')
    addpath('DC Motor and Stepper');
end

% กำหนดชื่อโมเดล Simulink
model_name = 'MotorXploer'; 

% สร้าง Array สำหรับเก็บค่ากระแสจริงจาก Multimeter (A) และค่าเฉลี่ย RAW Data (12-bit: 0-4095)
target_currents_A = zeros(num_points, 1);
avg_raw = zeros(num_points, 1);

% เช็คว่าเปิดโมเดลไว้หรือยัง ถ้ายังให้เปิดขึ้นมา
if ~bdIsLoaded(model_name)
    fprintf('>> กำลังเปิดโมเดล Simulink (%s)... กรุณารอสักครู่\n', model_name);
    drawnow;
    open_system(model_name);
end

% 1) ลบบล็อก Slider ที่คอยบังคับรีเซ็ตค่า PWM Range กลับเป็น 0 ตอนกด Run
slider_blk = find_system(model_name, 'SearchDepth', 1, 'Name', 'Slider');
if ~isempty(slider_blk)
    delete_block([model_name, '/Slider']);
    fprintf('>> [Auto-Fix 1]: ลบบล็อก Slider ที่ล็อกค่า PWM Range เป็น 0 ออกแล้ว!\n');
end

% 2) ตั้งค่า Solver เป็น Fixed-step Discrete (0.001s) ตาม README ข้อ 4.2
try
    set_param(model_name, 'SolverType', 'Fixed-step');
    set_param(model_name, 'Solver', 'FixedStepDiscrete');
    set_param(model_name, 'FixedStep', '0.001');
    set_param(model_name, 'InheritedTsInSrcMsg', 'none');
    set_param(model_name, 'EnablePacing', 'on');
    set_param(model_name, 'PacingRate', '1');
    warning('off', 'Simulink:Engine:SourceInheritedSampleTime');
    fprintf('>> [Auto-Fix 2]: ตั้งค่า Fixed-step discrete solver (0.001s) เรียบร้อยแล้ว!\n');
catch
end

% 3) บังคับ SampleTime = 0.001 ให้บล็อก Constant ทั้งหมดที่ต่อเข้า Host Serial Tx
% (ถ้า SampleTime เป็น inf บล็อก Host Serial Tx จะไม่ยอมส่ง Packet ออกทาง Serial เลย!)
const_blocks = {'PWM Range', 'Motor Frequency', 'Stepper Frequency', 'M0', 'M1', 'M2', 'DIR', 'EN'};
for c_idx = 1:length(const_blocks)
    c_path = [model_name, '/', const_blocks{c_idx}];
    if ~isempty(find_system(model_name, 'SearchDepth', 1, 'Name', const_blocks{c_idx}))
        try
            set_param(c_path, 'SampleTime', '0.001');
        catch
        end
    end
end

% 4) ตั้งค่า COM Port และ SampleTime = 0.001 ทั้ง 3 บล็อก (Setup, Rx1, Tx)
serial_blocks = {'Host Serial Setup', 'Host Serial Rx1', 'Host Serial Tx'};
for b = 1:length(serial_blocks)
    blk_path = [model_name, '/', serial_blocks{b}];
    if ~isempty(find_system(model_name, 'SearchDepth', 1, 'Name', serial_blocks{b}))
        try
            set_param(blk_path, 'port', stm32_com_port);
            set_param(blk_path, 'autoport', ['''', stm32_com_port, '''']);
            set_param(blk_path, 'sampletime', '0.001');
        catch
        end
    end
end
fprintf('>> [Auto-Fix 3]: ตั้งค่า COM Port [%s] และบังคับ SampleTime = 0.001s ให้ Serial Tx ส่งข้อมูลทุก 1ms เรียบร้อยแล้ว!\n', stm32_com_port);

% ตรวจสอบว่ามีบล็อก To Workspace ชื่อ 'raw_data' ต่อกับ Current (PA1) หรือยัง ถ้ายังให้สร้างอัตโนมัติ
tw_blocks = find_system(model_name, 'BlockType', 'ToWorkspace', 'VariableName', 'raw_data');
if isempty(tw_blocks)
    tw_path = [model_name, '/ToWorkspace_Current'];
    add_block('simulink/Sinks/To Workspace', tw_path, ...
        'VariableName', 'raw_data', ...
        'SaveFormat', 'Timeseries', ...
        'Position', [730, 425, 810, 455]);
    add_line(model_name, 'Host Serial Rx1/4', 'ToWorkspace_Current/1', 'autorouting', 'on');
end

% เพิ่มบล็อก To Workspace สำหรับเช็คค่า PWM Range (echo) จากบอร์ดจริง
tw_pwm_blocks = find_system(model_name, 'BlockType', 'ToWorkspace', 'VariableName', 'pwm_echo_data');
if isempty(tw_pwm_blocks)
    tw_pwm_path = [model_name, '/ToWorkspace_PWMEcho'];
    add_block('simulink/Sinks/To Workspace', tw_pwm_path, ...
        'VariableName', 'pwm_echo_data', ...
        'SaveFormat', 'Timeseries', ...
        'Position', [730, 475, 810, 505]);
    add_line(model_name, 'Host Serial Rx1/5', 'ToWorkspace_PWMEcho/1', 'autorouting', 'on');
end
drawnow;

pwm_block = [model_name, '/PWM Range'];

% 2. ลูปกำกับการปรับ PWM และการรัน Simulink ทีละ 5 วินาที
for i = 1:num_points
    fprintf('\n--------------------------------------------------------\n');
    fprintf('>> Step %d/%d: ทดสอบที่ PWM = %d %% (ค่า PWM Range = %d / 65535)\n', ...
        i, num_points, pwm_percent_steps(i), pwm_raw_steps(i));
    drawnow;
    
    % ตั้งค่า PWM Range ใน Simulink อัตโนมัติ
    if bdIsLoaded(model_name) && ~isempty(find_system(model_name, 'Name', 'PWM Range'))
        set_param(pwm_block, 'Value', num2str(pwm_raw_steps(i)));
    end
    
    if pwm_percent_steps(i) == 0
        input('   [Step 1: PWM 0%%] กด Enter เพื่อเริ่มเก็บค่าตอนไม่มีกระแส (5 วินาที)...', 's');
    else
        input(sprintf('   [Step %d: PWM %d%%] ล็อกแกนมอเตอร์ เตรียมมองจอ Multimeter แล้วกด Enter...', i, pwm_percent_steps(i)), 's');
    end
    
    % ย้ำค่า PWM Range อีกครั้งก่อนสั่ง sim()
    set_param(pwm_block, 'Value', num2str(pwm_raw_steps(i)));
    fprintf('   [กำลังจ่ายไฟ PWM = %d และบันทึกข้อมูล 5 วินาที... มองค่าแอมป์บน Multimeter ไว้!]\n', pwm_raw_steps(i));
    drawnow;
    
    % สั่งรัน Simulink เป็นเวลา 5 วินาที
    simOut = sim(model_name, 'StopTime', '5');
    
    % *** ดึงข้อมูล 5 วินาทีออกมาก่อนที่จะสั่งรันตัดไฟ เพื่อไม่ให้ข้อมูลถูกเขียนทับ ***
    try
        if isprop(simOut, 'raw_data')
            raw_ts = simOut.raw_data; 
        else
            raw_ts = evalin('base', 'raw_data'); 
        end
        
        raw_array = squeeze(double(raw_ts.Data));
        
        % ตัดค่าที่เป็น 0 ตอนช่วงเริ่มต้น Serial Handshake ออก (ถ้ามีค่าที่ไม่ใช่ 0 อยู่)
        non_zero_raw = raw_array(raw_array > 0);
        if ~isempty(non_zero_raw)
            start_idx = max(1, round(length(non_zero_raw) * 0.1));
            valid_raw = non_zero_raw(start_idx:end);
            avg_raw(i) = mean(valid_raw);
        else
            avg_raw(i) = mean(raw_array);
        end
        
        % เช็คค่า PWM Echo ที่บอร์ด STM32 ตอบกลับมา
        if isprop(simOut, 'pwm_echo_data')
            pwm_echo_ts = simOut.pwm_echo_data;
        else
            pwm_echo_ts = evalin('base', 'pwm_echo_data');
        end
        pwm_echo_arr = squeeze(double(pwm_echo_ts.Data));
        [~, max_idx] = max(abs(pwm_echo_arr));
        pwm_echo_val = pwm_echo_arr(max_idx);
        
    catch ME
        fprintf('   [Error]: ดึงข้อมูลไม่ได้ โปรดเช็คบล็อก To Workspace ว่าตั้งชื่อ "raw_data" และเป็น "timeseries" หรือไม่\n');
        error(ME.message);
    end
    
    % หลังจากเก็บค่า 5 วินาทีเข้าตัวแปร avg_raw(i) เสร็จแล้ว ค่อยสั่งตัด PWM กลับเป็น 0 เพื่อพักมอเตอร์
    if pwm_percent_steps(i) > 0 && ~isempty(find_system(model_name, 'Name', 'PWM Range'))
        set_param(pwm_block, 'Value', '0');
        sim(model_name, 'StopTime', '0.5'); % ส่งคำสั่ง PWM = 0 ไปหยุด MD20A
        fprintf('   [ตัดไฟมอเตอร์ (PWM = 0) เรียบร้อยแล้ว ปล่อยมือพักมอเตอร์ได้ครับ]\n');
    end
    
    fprintf('   -> ค่า PWM ที่บอร์ด STM32 รับได้จริง (Echo) = %.0f (ตั้งไว้ %d)\n', pwm_echo_val, pwm_raw_steps(i));
    fprintf('   -> ค่าเฉลี่ย RAW ADC (12-bit) ที่เก็บได้ใน Step %d = %.2f / 4095\n', i, avg_raw(i));
    drawnow;
    
    % รับค่ากระแสที่อ่านได้จริงจาก Multimeter หลังตัดไฟแล้ว
    if pwm_percent_steps(i) == 0
        val = input('   เมื่อกี้ Multimeter อ่านได้กี่ A? (กด Enter เพื่อใช้ค่า 0 A): ');
        if isempty(val)
            target_currents_A(i) = 0;
        else
            target_currents_A(i) = val;
        end
    else
        val = input(sprintf('   เมื่อกี้ตอนรัน Step %d (PWM %d%%) อ่านค่ากระแสจาก Multimeter ได้กี่ A?: ', i, pwm_percent_steps(i)));
        while isempty(val) || ~isnumeric(val)
            val = input('   [!] กรุณาพิมพ์ตัวเลขกระแส (A) จาก Multimeter (เช่น 0.85): ');
        end
        target_currents_A(i) = val;
    end
    
    fprintf('   -> บันทึก Step %d/%d สำเร็จ: กระแสจริง = %.3f A | RAW เฉลี่ย = %.2f\n', ...
        i, num_points, target_currents_A(i), avg_raw(i));
    drawnow;
end

fprintf('\n>> เก็บครบ %d จุดแล้ว! กำลังประมวลผลสมการและกราฟ...\n', num_points);

% =========================================================================
% 3. สร้างสมการ Calibration และแปลงค่า RAW (12-bit: 0-4095) เป็นกระแส (A)
% =========================================================================
p = polyfit(avg_raw, target_currents_A, 1);
m = p(1);
c = p(2);

fprintf('\n********************************************************\n');
fprintf(' นำตัวเลขสองค่านี้ไปใส่ในบล็อก Simulink เพื่อทำ Real-time\n');
fprintf('   บล็อก Gain (ค่า m)     = %.6f\n', m);
fprintf('   บล็อก Constant (ค่า c) = %.6f\n', c);
fprintf('********************************************************\n');

measured_current_A = m * avg_raw + c;
error_A = measured_current_A - target_currents_A;

% =========================================================================
% 4. สรุปผล สร้างตาราง และบันทึก CSV & TXT
% =========================================================================
results_table = table(pwm_percent_steps', pwm_raw_steps', target_currents_A, avg_raw, measured_current_A, error_A, ...
    'VariableNames', {'PWM_Percent', 'PWM_Raw_65535', 'True_Current_A', 'Avg_Raw_ADC_12bit', 'Measured_Current_A', 'Error_A'});

disp('สรุปผลการทดลอง:');
disp(results_table);

% 4.1 บันทึกข้อมูลตารางลง CSV
csv_filename = 'Hall_Current_Avg5Sec.csv';
writetable(results_table, csv_filename);
fprintf('>> บันทึกไฟล์ข้อมูล "%s" เรียบร้อยแล้ว\n', csv_filename);

% 4.2 บันทึกค่าสมการ m และ c แยกเป็นไฟล์ TXT
txt_filename = 'Hall_Current_Calibration_Eq.txt';
fid = fopen(txt_filename, 'w');
if fid ~= -1
    fprintf(fid, '--- Hall Current Sensor Calibration Parameters (12-bit ADC: 0-4095) ---\n');
    fprintf(fid, 'Equation: Current (A) = m * RAW + c\n\n');
    fprintf(fid, 'm (Gain)     = %.8f\n', m);
    fprintf(fid, 'c (Constant) = %.8f\n', c);
    fclose(fid);
    fprintf('>> บันทึกค่า m และ c ลงไฟล์ "%s" เรียบร้อยแล้ว\n', txt_filename);
else
    fprintf('>> [Warning]: ไม่สามารถสร้างไฟล์ %s ได้\n', txt_filename);
end

% =========================================================================
% 5. พล็อตกราฟผลลัพธ์
% =========================================================================
figure('Name', 'Hall Current Sensor Linearity (5-Sec Averaged)', 'Position', [150, 150, 800, 500]);
hold on; grid on;

plot(target_currents_A, target_currents_A, '--k', 'LineWidth', 1.5); 
plot(target_currents_A, measured_current_A, '-o', 'LineWidth', 2, 'MarkerSize', 6, 'MarkerFaceColor', 'r', 'Color', 'r');

title('Hall Current Sensor Linearity (5-Second Averaged Method)', 'FontSize', 14);
xlabel('True Current from Multimeter (A)', 'FontSize', 12);
ylabel('Measured Current from Equation (A)', 'FontSize', 12);
legend('Ideal Line (Ground Truth)', 'Measured Line', 'Location', 'NorthWest', 'FontSize', 11);

max_curr = max(target_currents_A);
if max_curr > 0
    xlim([0 max_curr * 1.05]);
    ylim([0 max_curr * 1.1]);
end

ax = gca; ax.GridAlpha = 0.6; ax.GridLineStyle = '--';
hold off;
