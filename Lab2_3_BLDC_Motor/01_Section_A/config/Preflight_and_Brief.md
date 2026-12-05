# Section A — ยังไม่เริ่ม
## ยืนยันจากไฟล์ / ไม่ใช่ actual hardware
- POLE_PAIR_NUM=7
- OBS_MINIMUM_SPEED_RPM=1480
- DEFAULT_TARGET_SPEED_RPM=1480; คำสั่งทดลองที่อนุมัติคือ 2000 rpm ต้องตั้งแยก
- PWM_FREQUENCY=70000 และ PWM_FREQUENCY_REF=60000; ต้องตรวจค่าที่ใช้งานจริง ไม่ถือว่าได้วัด PWM แล้ว
- ZCD_RISING_TO_COMM=30 และ FALLING=30 deg
- OV_VOLTAGE_THRESHOLD_V=14, UD_VOLTAGE_THRESHOLD_V=10 ขัดกับ adapter 24 V ในคู่มือหากคิดว่าเป็น bus เดียวกัน ต้องตรวจ topology/แรงดันจริง/firmware ก่อนเริ่ม

## ต้องยืนยันก่อน Start
รุ่นและการยึดมอเตอร์, ไม่มีโหลดภายนอกเพิ่ม, แหล่งจ่ายและ actual bus, TA/ช่วงใช้งานตามคู่มือ, firmware/COM/Pilot readback, pole pairs, จุดวัดและ GND, CH mapping, probe ratio ทั้งตัว probe และเมนู, attenuation วงจร, ทิศและด้านมอง.
อ่านค่าเหล่านี้ก่อนลง actual_settings.csv; ช่องว่างหมายถึงยังไม่ทราบ ไม่ใช้ศูนย์แทน.

## ค่าที่เสนอสำหรับบรีฟหลังตรวจจริง
คำสั่ง 2000 rpm; ทิศเดิมหนึ่งทิศ; 3 independent trials.
DC coupling สำหรับดู DC level หากจุดวัด/เครื่องรองรับ; volts/div ต้องเลือกจากระดับสัญญาณจริงไม่ให้ clip.
Overview: ช่วงเวลารวม >=~43 ms ที่ 2000 rpm/7 pairs, เป้าหมาย 50 ms หรือมากกว่า; ถ้าจอมี 10 divisions ให้เริ่ม 5 ms/div แล้วตรวจจำนวนคาบจริง.
Detail: 1-2 คาบ (~4.3-8.6 ms); เป้าหมาย 0.5-1 ms/div เมื่อมี 10 divisions. เพิ่มภาพ cursor เพื่ออ่านหลายคาบและ phase shift.
Trigger source/edge/level เลือกจาก waveform จริงให้คงที่ ไม่สมมติ 0 V เป็น ZC; บันทึกค่า actual.
บันทึก sample rate, record length, bandwidth/filter, acquisition mode จริง ห้ามอ้าง switching ripple จากภาพที่ความละเอียดไม่พอ.

## ขั้นตอนแต่ละ trial
1. บันทึก actual config และช่วงเวลาเริ่ม
2. Start/ramp ไป 2000 เฉพาะหลังผู้ใช้รับฟังบรีฟและยืนยันเริ่ม
3. รอคงตัว +/-2% ของค่าเฉลี่ย 3 s บันทึกวิธีสังเกต/หลักฐาน
4. ผู้ใช้กด overview screenshot แล้วแจ้ง A_T01_overview (ตาม trial)
5. เก็บ detail และ cursor_period, cursor_phase12, cursor_phase23; อาจใช้ภาพเดียวครอบคลุมหลายค่าถ้าอ่านชัด
6. ดึงไฟล์ใหม่จาก STO1004 คัดลอกและตรวจอ่านภาพได้ บันทึกชื่อเดิม/ชื่อ alias/hash ไม่ย้ายหรือลบต้นทาง
7. Stop ให้หยุดนิ่ง แล้วเริ่ม trial ถัดไป
8. วิเคราะห์ 3 trial อัปเดตหลักฐานและหยุดก่อน B

ถ้า fault/ไม่คงตัว/ภาพ clip/ขาด channel ให้บันทึก invalid หรือ incomplete พร้อมเหตุผล เก็บไฟล์ไว้ ไม่ทดแทนเงียบ ๆ.

## ข้อมูลอัปเดตจากผู้ใช้ 2026-11-26
ผู้ใช้ยืนยันว่ามี step-down ก่อนเข้าบอร์ดแล้ว (user-reported). ไม่ต้องถือว่า adapter 24 V ต่อเข้า bus โดยตรง; แรงดัน output จริงยังรออ่านเพื่อบันทึก ไม่ใช่ค่าที่วัดแล้ว. ผู้ใช้จะเปิด Pilot และนำภาพ scope มาวางเองใน raw/screenshots; ใช้ขั้นตอนรับภาพจาก workspace แทนการดึงจาก STO1004 ในข้อ 6.
