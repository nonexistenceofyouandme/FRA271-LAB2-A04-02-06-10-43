# FRA271 Lab 2: Actuators (Group A04)

รายวิชา FRA271 Robotics Modelling and Experimentation

## เริ่มอ่านที่นี่

| ต้องการ | ไฟล์ |
|---|---|
| รายงานฉบับส่ง | [report/A04.pdf](report/A04.pdf) (ต้นฉบับ [report/A04.docx](report/A04.docx)) |
| Lab 2.1 Brushed DC Motor | [Lab2_1_DC_Motor/](Lab2_1_DC_Motor/README.md) |
| Lab 2.2 Stepper Motor | [Lab2_2_Stepper_Motor/](Lab2_2_Stepper_Motor/README.md) |
| Lab 2.3 BLDC Motor | [Lab2_3_BLDC_Motor/](Lab2_3_BLDC_Motor/README.md) |
| โมเดล Simulink, firmware, ไฟล์จากวิชา | `FRA271_LAB2_ACTUATOR_FRAB12-main/` (สคริปต์อ้างชื่อนี้ ห้ามเปลี่ยน) |

## เครื่องมือ

- MATLAB R2026a, Simulink (`DC Motor and Stepper/MotorXploer.slx`), บอร์ด NUCLEO-G474RE
- สคริปต์เก็บข้อมูล**สั่งมอเตอร์จริง** ตรวจพอร์ต COM การต่อสาย และไฟเลี้ยงก่อนรัน
- สคริปต์ `plot_*`, `analyze_*` และ `exp5_lap_estimate.m` ใช้ข้อมูลที่บันทึกไว้ ไม่สั่งฮาร์ดแวร์
