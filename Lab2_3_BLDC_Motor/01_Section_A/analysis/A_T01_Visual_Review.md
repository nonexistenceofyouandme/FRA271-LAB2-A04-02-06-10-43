# A_T01 ภาพเบื้องต้น — ไม่ใช่สรุป Section A
ได้รับ overview และ detail; คงต้นฉบับและลง SHA-256 ใน manifest.
Overview: 5 ms/div, 250 MSa/s, 17.5M display; ภาพเต็มประมาณ14 divisions=70ms (ต่างจากสมมติฐานจอ10 divisions), เห็นประมาณ16คาบ; 3ช่อง20 V/div,10X, trigger CH3 rising 6V.
Detail: 1 ms/div,250 MSa/s,3.5M display; ช่วงภาพประมาณ14ms เห็นประมาณ3คาบ. รูปคลื่นซองแต่ละเฟสมีช่วงราบและช่วงลาดพร้อม PWM; ลำดับจุดเริ่มยกขึ้นในช่วงกลางภาพคือ CH1->CH2->CH3; ยังไม่ทราบ CW/CCW และด้านมอง.
คาบซองดูคร่าวๆประมาณ4.3ms (screen estimate ไม่ใช่ cursor measurement); เฟสเหลื่อมประมาณ1.4ms. ยังไม่ใส่ Measurements.csv จนมีค่าที่ตรวจย้อนกลับพร้อมความไม่แน่นอน.
Auto Period ~14us มีขนาดสอดคล้องกับ switching PWM ไม่ใช่ electrical cycle; ค่า auto อื่นไม่เสถียรเพราะรูปคลื่นถูกสวิตช์. ห้ามใช้ค่านี้คำนวณ rpm.
สเกลแนวตั้ง20V/div ทำให้แต่ละเฟสสูงน้อยกว่า1division; พอเห็นภาพรวมแต่ยังไม่เหมาะกับการวัด BEMF amplitude/zero crossing อย่างละเอียด. ค่า +60/-66 ที่ด้านซ้ายเกี่ยวกับตำแหน่งแสดงผล/offset ไม่ใช่แรงดัน BEMF ที่ยืนยันแล้ว.
หลังรับภาพตรวจ Pilot พบ IDLE/0rpm, reference2004, VBUS12V,temp32C; ไม่ทราบว่า Stop เมื่อไร/โดยใคร. ห้ามอ้างว่ารูปภาพตรงกับ UI sample เวลาก่อนหน้า หรือ restart แล้วนับเป็นการวิ่งเดิม.
ถ้า scope ยังมี waveform เดิมแบบหยุด/เรียกคืนได้ ให้ใช้ cursor วัดคาบซอง/phase shift. ถ้ามีเพียง PNG ให้เก็บเป็นหลักฐานเดิมและระบุว่าไม่มี raw waveform/cursor; การหมุนใหม่ต้องติดรหัส run ใหม่.
