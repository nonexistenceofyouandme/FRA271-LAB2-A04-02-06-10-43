# รับภาพจาก STO1004
ต้นทางที่ผู้ใช้ระบุ: This PC\STO1004\Internal shared storage\Pictures\Screenshots
ตรวจพบชื่อ STO1004 ผ่าน Windows Shell วันที่ 2026-11-26 แต่ยัง enumerate โฟลเดอร์ภายในไม่ได้; ยังไม่ทดสอบ copy สำเร็จ.
เป็นอุปกรณ์ MTP ไม่ใช่ drive-letter path จึงไม่ใช้ pathlib/Copy-Item กับชื่อ This PC โดยตรง.

## ขั้นตอนร่วมกัน
ผู้ใช้ไม่ต้องเปลี่ยนชื่อบน scope ให้ใช้ชื่อที่เครื่องสร้างเพื่อรักษา original provenance.
ก่อน trial ให้ตรวจรายการเดิมเป็น baseline (ชื่อ/ขนาด/เวลา) เมื่อเข้าถึงได้; ภาพเดิมไม่ถือเป็นผลของ session.
ผู้ใช้แจ้งก่อน/หลังการกด เช่น A_T01_overview แล้วผู้ช่วยตรวจไฟล์ใหม่. เก็บครั้งละชนิดเพื่อไม่ให้สับสน.
หากพบหลายไฟล์ต้องตรวจภาพ/เวลาและถาม mapping ที่ไม่ชัด ไม่เดาจาก newest อย่างเดียว.
คัดลอกต้นฉบับไป section/raw/screenshots โดยใช้ชื่อเดิม; ถ้าชื่อซ้ำใช้โฟลเดอร์ย่อย import_YYYYMMDD_HHMMSS ไม่ overwrite.
ใช้ alias ใน manifest เช่น L23_A_T01_S2000_DIR-unconfirmed_overview; DIR ใช้ CW/CCW ได้เมื่อยืนยันด้านมองแล้ว.
ลง original filename, device time, import time พร้อม timezone, local path, trial, role, hash และ validity.
เปิดภาพตรวจ channels/scales/cursors/clipping แล้วค่อยยืนยันว่าได้หลักฐาน; ไม่ลบหรือย้ายไฟล์บนเครื่อง.
Screenshot ไม่ใช่ waveform ดิบ; raw/waveforms ว่างได้ ไม่สร้างข้อมูลเทียมให้เต็ม.
ถ้าต่อ MTP แล้วยังอ่านไม่ได้ ให้ตรวจหน้าจออุปกรณ์/โหมดส่งไฟล์; ทางเลือกคือผู้ใช้ copy ภาพเข้าโฟลเดอร์ raw/screenshots ใน workspace.

## ภาพเป้าหมายต่อ trial
- overview: สามช่องและอย่างน้อย 10 คาบ ถ้าไม่เห็นครบเพิ่มภาพแยก/record ที่เหมาะสม
- detail: หนึ่งถึงสองคาบ ดูช่วง conducting/floating
- cursor_period: delta time ข้าม N คาบ พร้อมระบุ N
- cursor_phase12 และ cursor_phase23: จุดอ้างอิงชนิดเดียวกันและคาบประกอบ
- ภาพค่าตั้ง/Pilot ที่จำเป็น ไม่จำเป็นต้องถ่ายซ้ำทุก trial เมื่อไม่เปลี่ยน แต่ต้องอ้าง config เดิม

## อัปเดตการตรวจผ่าน UI
ตรวจ File Explorer ผ่าน computer-use ได้แล้ว: เปิดเส้นทาง This PC/STO1004/Internal shared storage/Pictures/Screenshots ได้จริง แสดง 370 items. นี่เป็นจำนวนก่อนเก็บ ไม่ใช่รายชื่อ baseline ครบทุกไฟล์; ยังไม่มีการทดสอบ copy และยังไม่มีภาพใหม่ของ session. ไฟล์ที่เห็นมีทั้งชื่อเดิมจากปี 2025 และ 2026 ห้ามนำมานับเป็นผลใหม่. ใช้ชื่อเฉพาะ L23_A_T01_overview.png หากผู้ใช้ตั้งได้ หรือแจ้งชื่อที่เครื่องสร้างและชนิดภาพเพื่อจับคู่.

## วิธีรับภาพปัจจุบัน — ผู้ใช้ปรับแผน 2026-11-26
ใช้ข้อนี้แทนขั้นตอนดึงไฟล์ผ่าน MTP/File Explorer ด้านบน: ผู้ใช้กด screenshot แล้วนำไฟล์มาวางในโฟลเดอร์เอง ผู้ช่วยไม่ต้องเข้าอุปกรณ์เพื่อดึงไฟล์. สำหรับ A ใช้ 01_Section_A/raw/screenshots/. เมื่อผู้ใช้แจ้งว่าวางแล้ว ให้ตรวจไฟล์และภาพจาก workspace จับคู่ trial/role และบันทึก manifest/hash. ห้ามถือภาพตั้งต้นเป็น trial ใหม่. คงชื่ออัตโนมัติได้ หากผู้ใช้ตั้งชื่อใหม่ให้บันทึกชื่อที่ได้รับและไม่อ้างว่าทราบชื่อบนอุปกรณ์เดิม.
