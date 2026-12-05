# Lab 2.1: Brushed DC Motor

| โฟลเดอร์ | สคริปต์ | ผลลัพธ์ | สั่งมอเตอร์ |
|---|---|---|---|
| `Exp1_Current_Calibration` | `data_current.m` | สมการสอบเทียบ WCS1700 (CSV, TXT, กราฟ) | ใช่ |
| `Exp2_3_Torque_Characteristics` | `exp2_3_motor_torque.m` (เก็บข้อมูล), `plot_exp2_3_from_excel.m` | R, Kt, Ke, stall torque และกราฟคุณลักษณะ ชุดที่ใช้ในรายงานคือ `run4_best` | เฉพาะสคริปต์เก็บข้อมูล |
| `Exp4_PWM_Control` | `exp4_pwm_sweep.m` | ความเร็ว กระแส ที่ PWM 200 Hz, 2 kHz, 10 kHz (`run1`) | ใช่ |
| `Exp5_HBridge_Modes` | `exp5_lap_estimate.m` | ความเร็ว Locked Anti-Phase **ประมาณจากข้อมูล Sign-Magnitude ไม่ได้วัดในโหมด LAP** | ไม่ |
| `Exp6_FFT_LPF_Bode` | `exp6_fft_lpf_bode.m` | FFT, Low-Pass, Bode (เขียนผลลง `run2`) | ไม่ |

`data_current.m` เพิ่ม path แบบสัมพัทธ์ ให้ตั้ง current folder ที่ `FRA271_LAB2_ACTUATOR_FRAB12-main` ก่อนรัน
