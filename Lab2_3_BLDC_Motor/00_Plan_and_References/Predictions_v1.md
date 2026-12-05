# Predictions v1 — บันทึกก่อนเก็บข้อมูล
วันที่ 2026-11-26; ไม่มีข้อมูลทดลองที่เก็บใหม่ใน session นี้.
สมมติ p=7 ตาม source ซึ่งยังไม่ยืนยันกับฮาร์ดแวร์ และความเร็วจริงเท่าคำสั่ง.

| rpm | f_e Hz | T_e ms | 120deg delay ms |
|---:|---:|---:|---:|
|2000|233.333|4.28571|1.42857|
|3000|350.000|2.85714|0.95238|
|4000|466.667|2.14286|0.71429|

A: phase separation ประมาณ 120deg; step interval=T_e/6 (0.71429 ms ที่ 2000 rpm); ideal ZC-to-commutation=T_e/12 (0.35714 ms). ต้องเห็น reference และ commutation จริงก่อนอ้างว่าวัดได้.
B: f_e เพิ่มตามความเร็วจริง; การเปรียบเทียบกับคำสั่งยังรวม tracking error. rpm ที่คำนวณจาก f_e ไม่ใช่หลักฐานอิสระพิสูจน์สมการ.
C: สลับทิศแล้วลำดับเฟสกลับ โดยคง channel mapping และด้านมองเดิม.
สนับสนุนเมื่อผลสอดคล้องภายใน uncertainty ที่ประเมิน; ขัดแย้งเมื่อคลาดเกิน uncertainty อย่างทำซ้ำได้ หลังตรวจ mapping/pole pairs/วิธีวัด.

## ความไม่แน่นอน
ยังไม่ทราบ timebase accuracy, cursor resolution, probe/divider ratio และ actual sample rate จึงยังไม่กำหนดตัวเลข uncertainty.
วัด N คาบ: f=N/delta_t_N; u_f/f ~ u_delta_t/delta_t_N; u_n/n=u_f/f เมื่อ p ยืนยันแน่นอน.
phase uncertainty ต้องรวมการอ่าน delta_t, T_e และ covariance ถ้าใช้ขอบอ้างอิงร่วมกัน; ไม่สมมติความอิสระโดยไม่ตรวจ.
SD ระหว่าง 3 trial เป็น repeatability ไม่ใช่ CI; ความไม่แน่นอน p เป็นข้อจำกัดของโมเดล ห้ามซ่อนใน error bar.
หากปรับ prediction ให้เก็บ v1 และเพิ่มรุ่นใหม่พร้อมเหตุผล/เวลาว่าก่อนหรือหลังเห็นข้อมูล.

## ก่อนเริ่ม A_T01 วันที่ 2026-11-27
บอร์ดรายงาน SPEED_REF=2004 rpm ก่อน Start; ไม่ได้เปลี่ยน prediction เดิม. หากความเร็วจริงเท่ากับ reference นี้และ p=7: f_e=233.8 Hz; T_e=4.27716 ms; 120deg delay=1.42572 ms. ต่างจากเป้าหมาย 2000 rpm +0.2%; สาเหตุยังไม่ยืนยัน ไม่อ้างว่าเป็น quantization ที่พิสูจน์แล้ว.

## ก่อนรอบ A_T01R1 2026-11-27T00:11:42.789941+07:00
ผู้ใช้อนุมัติเริ่ม run ใหม่เพื่อเก็บ cursor เนื่องจาก T01 เหลือเพียง PNG. Reference observed2004rpm, VBUS12V,temp32C,IDLE. ใช้ prediction เดิม p=7: f233.8Hz,T4.27716ms,phase120delay1.42572ms โดยยังเป็น conditional prediction. ไม่ถือ run นี้เป็น acquisition เดียวกับ T01 และไม่เพิ่ม independent-repeat count อัตโนมัติ.
