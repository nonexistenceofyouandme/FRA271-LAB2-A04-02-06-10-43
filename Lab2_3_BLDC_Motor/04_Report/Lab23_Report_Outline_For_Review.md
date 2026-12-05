# Outline รายงาน Lab 2.3 BLDC Motor เพื่อให้ผู้ใช้ตรวจ

สถานะ 2026-11-27: เสนอoutlineเท่านั้น ยังไม่สร้างรายงานฉบับเต็มหรือสไลด์ รอผู้ใช้เห็นชอบตามคำสั่งล่าสุด. ใช้Lab2/Report+Format.docxเป็นแม่แบบเนื้อหา และmanual_lab2.pdf หน้า35เป็นcriteria. ตรวจlectureจริงแล้ว ใช้Lecture13เป็นแหล่งทฤษฎีหลัก ไม่อ้างว่าlectureมีสมการ/รายละเอียดที่ยังไม่ได้พบ

## รูปแบบเอกสาร

ชื่อLAB,Name,รายชื่อ/รหัสสมาชิก,Objectives ตามแม่แบบ. หัวข้อLAB TH Sarabun New18ตัวหนา;ชื่อการทดลอง16ตัวหนา;เนื้อหา16. ภายในLab2.3แบ่งการทดลอง1=A,2=B,3=C. แต่ละการทดลองใช้ลำดับเดิม:จุดประสงค์ → สมมติฐาน → ตัวแปร → เอกสารและงานวิจัยที่เกี่ยวข้อง → ขั้นตอน → ผลการทดลอง → สรุปผล → อภิปรายผล → ข้อเสนอแนะ → อ้างอิง. เพิ่มบทสังเคราะห์A–Cและภาคผนวกหลังสามการทดลองเพื่อไม่ให้ข้อมูลเปรียบเทียบกระจัดกระจาย. เป็นการจัดรายงานเฉพาะLab2.3 ไม่ขยายเป็นรายงานอีก3Labจากplaceholder4LABS

แม่แบบระบุเอกสารที่เกี่ยวข้องให้ใช้เนื้อหาอธิบายผล ไม่คัดเนื้อหาเรียนทั้งหมด จึงเลือกlectureเฉพาะที่ใช้กับสมมติฐาน/การคำนวณ/อภิปราย. รายการอ้างอิงตามแม่แบบเป็นlink;ในเนื้อหากำกับชื่อlectureและหน้า. ถ้าไม่มีURLlectureสาธารณะ ใช้ลิงก์ไฟล์ภายในเอกสารทำงานและคงชื่อไฟล์/หน้า ไม่แต่งURL;รูปแบบการส่งสุดท้ายจัดตามช่องทางส่งงานจริง

## ดัชนีcriteria

C1 หลักการ3phase1.0; C2 HallกับBEMF0.5; C3 หลักการ6Step/FOC1.0; C4 ข้อดีข้อเสีย6Step/FOC1.0; C5 แสดงการทำงานจริง6StepBEMF0.5; C6 TrapezoidalBEMF1.0; C7 phase shift1.0; C8 phase orderกับทิศ0.5; C9 คำนวณspeedจากfrequency0.5; C10 ความสัมพันธ์frequency-speed0.5; C11 ความต่างจากideal1.0; C12 repeats/plausibility0.5; C13 objective/hypothesis/variables/literature1.0; C14 procedure0.5; C15 results/conclusions/discussion1.0; C16 recommendations/references0.5; C17 program/controlcircuitแต่ละmode0.5. รวม12.5. หมายเลขCเป็นดัชนีที่สร้างเพื่อใช้อ้างในoutline ไม่ใช่หมายเลขพิมพ์ในคู่มือ

หัวข้อวิเคราะห์ที่ระบุเพิ่มเหนือrubric:แบ่งTrapezoidal3ช่วง,conducting/floating,zero crossing ต้องมีบทอภิปราย แม้ไม่แยกแถวคะแนนเฉพาะ

## แหล่งทฤษฎีหลักที่ตรวจแล้ว

L13=lecture/Lecture+13+Actuator+03+RMX+2569.pdf;เลขPDFตรงกับเลขสไลด์ที่ตรวจ:
- หน้า7–12:องค์ประกอบ/หลักการ/electroniccommutation;หน้า10ระบุsix-stepและ120degreeelectricalspacing;หน้า11–12ภาพการจ่ายขดลวดและswitch
- หน้า13–16:rotorpositionsensing/Hall/การต่อ;หน้า14กล่าวHall120degreeplacement
- หน้า17–20:TrapezoidalBEMFและZC;หน้า19ภาพHall,แรงดัน,กระแสและZC;หน้า20blockdiagramและตัวอย่างcomparatorDC/2 เป็นตัวอย่างในlecture ไม่ใช้ยืนยันthresholdชุดจริงโดยอัตโนมัติ
- หน้า21–23:ESC,MCU,MOSFET,PWM,monitoringและspeedregulation
- หน้า24–25:pole pairs/ความสัมพันธ์เชิงโครงสร้าง;สมการfe=p*n/60จะderiveจากจำนวนรอบไฟฟ้าต่อรอบกล ไม่อ้างว่าเป็นสมการพิมพ์บนสไลด์
- หน้า26–28:PWM/trapezoidalcontrolเทียบFOC;หน้า27diagram120degreeconducting/60degreestepและswitching;หน้า28แสดงFOC/สัญญาณsinusoidal. FOCก็ใช้PWMได้ จึงใช้ชื่อ6StepกับFOCในการเปรียบเทียบให้ถูกต้อง
L1=lecture/Lecture+1-Introduction_2026.pdf หน้า13–14แกนเวลาจริง;21–27และ30–31line/font/legend/export300–600DPI. ใช้กับกราฟคำนวณใหม่;scopePNGเป็นหลักฐานการวัด ไม่สร้างwaveformเทียมแทน
L10=lecture/Lecture10_Sensor_Localization_2026.pdf หน้า13หลักการHall voltage เป็นแหล่งเสริมเฉพาะHallถ้าจำเป็น

ภายนอกที่ใช้เมื่อเกินlecture:
E1 ST UM3042 Rev2June2024 หน้า3–5sixstep,14–20BEMF/demag/ZC/PWMsampling https://www.st.com/resource/en/user_manual/um3042-stm32-motor-control-sdk--6step-firmware-library-stmicroelectronics.pdf
E2 Microchip FOC1.2 ใช้เฉพาะClarke/Park,dq/currentloopถ้าจะอธิบายลึกกว่าL13p28 https://onlinedocs.microchip.com/oxy/GUID-0A4BC4EE-29F5-4736-8125-17139B84E7B5-en-US-2/GUID-5CCF6974-52BB-4407-9796-20C86F178C71.html
E3 source_snapshot/pmsm_motor_parameters.h,drive_parameters.h,power_stage_parameters.h สำหรับp7,ZCD30deg,PWM70000Hzและbus12Vที่ระบุในsource;แยกจากค่าที่อ่านPilotจริง ไม่ใช้พิสูจน์hashbinaryบนบอร์ด

## โครงเนื้อหาที่เสนอ

### ส่วนต้น
หน้าชื่อLAB2.3BLDCMotor,รายชื่อ/รหัส(ใส่จากข้อมูลที่ผู้ใช้ให้ก่อนfinal),Objectivesรวม4–5ข้อ:รูปคลื่น/เฟส,fe-n,ทิศ/ลำดับ,ความทำซ้ำ,เชื่อมsensorless6Stepกับทฤษฎี. ระบุขอบเขตข้อมูล12capturesที่ใช้สรุป(CW9,CCW3)และreusedAbaseline. ตอบC13,C15

### การทดลอง1 Section A รูปคลื่นสามเฟสที่ประมาณ2000rpm CW
1. จุดประสงค์:ศึกษาสัญญาณTrapezoidal/PWM,phase/time/orderและsixstep;C1,C5,C6,C7,C13
2. สมมติฐาน:คาบ/feจากpredictionเดิม,เฟสใกล้120degree,ขอบซ้ำและลำดับคงที่. ใช้predictionที่บันทึกก่อนวัด ไม่เขียนสมมติฐานใหม่จากผลย้อนหลัง
3. ตัวแปร:ไม่มีการsweepในA;conditionคงที่2000CW,ผลคือTe,fe,phase,รูปคลื่น;controlledmotor,bus/load/probes/mapping. C13
4. เอกสารที่เกี่ยวข้อง:L13p9–12,13–20,21–23,27. อธิบาย6step/HallvsBEMFและdiagramconduct/floating;E1เสริมdemag/ZC30degree;C1,C2,C3,C6,C17
5. ขั้นตอน:รูปต่อจุดตามmanualp31และactualsettings,readback/Pilot,STOPscope,10cycle/local/3phasecursors,สามstopstart,ชื่อภาพและหน่วย. C5,C14,C17
6. ผล:ตาราง3รอบและภาพoverview/localตัวแทน;แสดงขึ้น/ราบ/ลงจากภาพเดิมพร้อมคำอธิบาย;ตัวอย่างคำนวณTe,fe,n,phaseหนึ่งรอบ;กราฟTe/phaseรายรอบ. C5,C6,C7,C9,C12,C15
7. สรุป:Te4.280ms,fe233.65Hz,เฟส119.25/121.49/119.25degreeเมื่อใช้localT. ไม่ปะปนตัวหารจากAฉบับแรก
8. อภิปราย:เทียบรูปกับL13p19,27;ความหมายconduct/floating,ZCและPWM;คาบไฟฟ้าmsต่างจากPWMus;phaseclosureและcursor20us;แยกobserved/derived/theory. C1,C6,C7,C11,C12,C15
9. ข้อเสนอแนะและอ้างอิง:วิธีวางขอบร่วม,การเก็บraw/syncถ้าต้องการเพิ่มความแม่นยำในอนาคต;ไม่สร้างrequirementทดลองD. C16

### การทดลอง2 Section B ความเร็ว2000/3000/4000rpm CW
1. จุดประสงค์/สมมติฐาน:feแปรตามn,Teแปรผกผัน,มุมใกล้120แม้เวลาห่างลด. C9,C10,C13
2. ตัวแปรและแหล่งทฤษฎี:referenceเป็นต้น,fe/Te/phase/Pilotเป็นตาม;L13p9,24–25สำหรับpolepairs,p21–23สำหรับspeedcontroller,p10/27สำหรับมุม;derivefe=p*n/60,p7จากE3. C13,C17
3. ขั้นตอน:ใช้Aสามรอบเดิมเป็น2000baselineและเพิ่ม3000/4000อย่างละ3;รายงานactual3024/4008และลำดับจริงที่เก็บ3000ครบก่อน4000. C14
4. ผล:ตาราง9รอบ+mean/sampleSDn3;fevsreferenceพร้อมเส้นทฤษฎี,fevsPilot,phasevsrpm;ตัวอย่างคำนวณ. C9,C10,C12,C15
5. สรุป/อภิปราย:fe233.65→352.11→463.68Hz;referenceเท่าตัวแต่fe1.9846เท่า;deviation-0.066/-0.195/-0.838%;ความเร็วคำนวณ2002.68/3018.11/3974.41. แยกreferenceกับactualestimate,SD3000เป็น0จากค่าที่บันทึก,ความไวcursorเพิ่มตามrpm,Pilotไม่sync,phaseยังใกล้120. C10,C11,C12,C15
6. ข้อเสนอแนะ/อ้างอิง:C16,L1การทำกราฟ,L13และE3ค่าพารามิเตอร์

### การทดลอง3 Section C ทิศCWเทียบCCWที่ประมาณ2000rpm
1. จุดประสงค์/สมมติฐาน:กลับลำดับเฟสเมื่อกลับทิศ,คาบใกล้กันที่ขนาดactualspeedใกล้กัน. C8,C13
2. ตัวแปร/ทฤษฎี:sign/directionเป็นต้น,phaseorder/delay/Teเป็นตาม;คงmappingและด้านมองจากปลายเพลา;L13p9–12/27อธิบายย้อนลำดับการจ่าย,E1อธิบายimplementation. C1,C8,C13
3. ขั้นตอน:reuseAเป็นCWbaseline;CCWสามรอบC_T01,C_T02R1,C_T03;C_T02เดิมexcluded;userdirectionconfirmation. C14
4. ผล:ตารางphase13/32/21และTe,n;กราฟedgeorderบนtimeaxisจริงและcomparisonCW/CCW;ตาราง3ซ้ำต่อทิศ. C8,C12,C15
5. สรุป/อภิปราย:CW1→2→3,CCW1→3→2;CCWfeต่ำกว่า0.848%;CV0.234vs0.481%;รอบ3CCW121.67/128.33/110.00degree;รวม360ไม่เท่ากับแต่ละคู่120;อธิบายC_T01stability/crossimageข้อจำกัดอย่างชัด. C8,C11,C12,C15
6. ข้อเสนอแนะ/อ้างอิง:C16 ไม่มีการอ้างความต่างefficiency/torqueจากdirectionเพราะไม่ได้วัด

### บทสังเคราะห์หลังสามการทดลอง
1. เชื่อมAรูปคลื่น/เฟส,Bสเกลเวลา,Cลำดับทิศเป็นคำอธิบายระบบเดียวกัน;C1,C10,C15
2. Conducting/floatingและZC:ภาพจริงคู่กับL13p19/27,table60/120/30degreeเวลาจากTeวัดที่แต่ละspeed. กำกับว่าT/6,T/3,T/12เป็นเวลาแบบจำลอง ไม่ใช่cursorZC/กระแสจริงที่ยังไม่ได้วัด;ตอบหัวข้อวิเคราะห์p35และC3,C5,C6,C11
3. HallvsBEMF:L13p13–20,ข้อดี/ข้อจำกัดการเริ่มและรอบต่ำ;C2
4. SixStepvsFOC:L13p26–28เป็นหลัก,เทียบกลไกความซับซ้อน/ความเรียบ/การใช้จริง;E2เฉพาะรายละเอียดdq. ไม่อ้างผลทดสอบFOC;C3,C4
5. โปรแกรม/วงจร:MotorPilot→UART→MCU→PWM/inverter→motor→BEMFfeedback;เชื่อมL13p20–23/27กับsourceและreadbackจริง. แยกUIcontrolกับanalysis-onlyscripts;C5,C17
6. สรุปสมมติฐานแต่ละข้อsupported/partial/unresolvedพร้อมตัวเลขและข้อจำกัด;ตารางcoveragecriteria;C11,C12,C15,C16

### ภาคผนวกและแหล่งอ้างอิง
ภาคผนวกAตารางrawcursorรายtrial,actualsettings/Pilotwindow;Bภาพoriginal/correctedพร้อมดัชนี;Ccodeexplanation/input-output/equations;Dinvalid/incomplete/redoและqualitynotes;Ecriteria-to-sectionmapครบ17ข้อ. รูปสำคัญอยู่เนื้อหาหลัก ภาพซ้ำอยู่ภาคผนวกเพื่อให้นำเสนออ่านได้. ไม่เอาหลายcycleในหนึ่งcaptureไปเพิ่มn

## กติกาการวิเคราะห์และการนำเสนอ
ผลobservedจากภาพ/ค่าที่อ่าน,derivedจากสูตร,theoryจากlectureแยกให้ชัด. ยอมรับจุดวัดถูกต้องตามผู้ใช้ ไม่มีข้อสันนิษฐานdividerที่ไร้หลักฐาน. จะไม่ตั้งZCcursorแทนผู้ใช้ย้อนหลังโดยไม่มีหลักฐาน. รายงานSDn3และคุณภาพB_T01/C_T01;ไม่มีการกรองเพื่อความสวยงาม. ภาพรูปคลื่นอ้างไฟล์จริงและระบุการตีความ;กราฟสรุปมีหน่วย/สี/marker/legendและcaptionsอธิบายผลกับข้อจำกัด

ขั้นถัดไปหลังผู้ใช้เห็นชอบoutline:สร้างรายงานDOCXตามtemplateพร้อมตรวจrender;ข้อมูลชื่อ/รหัสสมาชิกต้องรับจากผู้ใช้หรือแหล่งที่มีจริงก่อนฉบับส่ง. ยังไม่ทำสไลด์อัตโนมัติเพราะคำขอเป็นรายงานเพื่อนำเสนอ
