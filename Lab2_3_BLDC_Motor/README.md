# Lab 2.3 BLDC Motor

สถานะล่าสุด 2026-11-27: เก็บ A–C และวิเคราะห์รวมแล้ว อ่าน 04_Report/Lab23_Integrated_Analysis.md เป็นบทสรุปปัจจุบัน ผู้ใช้ยืนยันการต่อวัดถูกต้อง ยกเลิกข้อสันนิษฐานเรื่อง divider ที่ไม่มีหลักฐานและใช้ผลเดิมก่อน D ยังไม่ได้อนุมัติ/เริ่ม ข้อความเตรียมงานด้านล่างเป็นประวัติเดิม
วันที่เตรียม: 2026-11-26 (Asia/Bangkok)
สถานะ: ผู้ใช้อนุมัติแผนและการเตรียมงาน ยังไม่ได้อนุมัติเริ่มเก็บ Section A หลังบรีฟค่าจริง ไม่มีผลทดลองใหม่

- 00_Plan_and_References: แผนที่อนุมัติ prediction แหล่งข้อมูล และสำเนา source พร้อม SHA-256
- 01_Section_A: รูปคลื่นสามเฟสที่คำสั่ง 2000 rpm จำนวน 3 trial
- 02_Section_B: คำสั่ง 2000/3000/4000 rpm อย่างละ 3 trial ใช้ A ร่วมได้เมื่อเงื่อนไขตรงกัน
- 03_Section_C: สองทิศที่ขนาดคำสั่ง 2000 rpm อย่างละ 3 trial เมื่อยืนยันว่าชุดรองรับ
- แต่ละ section แยก raw/screenshots, raw/waveforms, config, analysis, figures
- 04_Report: บทอภิปรายและรูปสำหรับรายงาน
- 05_Code: แยก hardware_control และ analysis_only (ยังไม่มีสคริปต์ทดลอง)
- 06_Handoff: สถานะและดัชนีหลักฐาน

อ่าน 00_Plan_and_References/Approved_Plan.md และ 01_Section_A/config/Preflight_and_Brief.md ก่อนดำเนินงาน
