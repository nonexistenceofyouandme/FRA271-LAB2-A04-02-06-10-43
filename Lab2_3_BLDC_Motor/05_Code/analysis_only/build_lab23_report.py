"""Report authoring only. No device, COM, or motor-control calls.
Inputs reviewed CSVs, approved report prose, existing PNGs, retained DOCX.
Outputs report DOCX; plots are made by plot_report_figures.py.
Run with Codex bundled Python. Rendering is a separate native Word QA step.
"""
from pathlib import Path
from copy import deepcopy
import csv, zipfile, hashlib, json, re
import numpy as np
from docx import Document
from docx.shared import Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.opc.constants import RELATIONSHIP_TYPE as RT

R=Path(__file__).resolve().parents[2]; W=R.parents[1]; OUT=R/'04_Report'; AS=OUT/'assets';AS.mkdir(exist_ok=True)
TEMPLATE=W/'Lab2/Report+Format.docx'; FINAL=OUT/'Lab23_BLDC_Motor_Report.docx'
def read(p):
    with p.open(encoding='utf-8-sig',newline='') as f:return list(csv.DictReader(f))
cw=read(R/'02_Section_B/analysis/All_Speeds_Reviewed_Trials.csv')
cc=read(R/'03_Section_C/analysis/Direction_Reviewed_Trials.csv')[3:]
summ=read(R/'02_Section_B/analysis/All_Speeds_Summary.csv')
araw=read(R/'01_Section_A/analysis/Section_A_Reviewed_Trials.csv')

d=Document(TEMPLATE)
# Retain source logos/line and all package infrastructure; replace placeholder body.
body=d._element.body
for el in list(body)[2:]:
    if el.tag!=qn('w:sectPr'):body.remove(el)
def font(run,size=16,bold=False):
 run.font.name='TH Sarabun New';run.font.size=Pt(size);run.font.bold=bold;run.font.color.rgb=RGBColor(0,0,0)
 pr=run._element.get_or_add_rPr();rf=pr.find(qn('w:rFonts'))
 if rf is None:rf=OxmlElement('w:rFonts');pr.append(rf)
 for k in ['ascii','hAnsi','eastAsia','cs']:rf.set(qn('w:'+k),'TH Sarabun New')
 sc=OxmlElement('w:szCs');sc.set(qn('w:val'),str(size*2));pr.append(sc)
 if bold:b=OxmlElement('w:bCs');pr.append(b)
for name,size in [('Normal',16),('Title',16),('Heading 1',18),('Heading 2',16),('Heading 3',16)]:
 st=d.styles[name];st.font.name='TH Sarabun New';st.font.size=Pt(size);st.font.color.rgb=RGBColor(0,0,0)
 st.font.bold=name!='Normal';st.paragraph_format.space_after=Pt(5);st.paragraph_format.line_spacing=1.0
 if name!='Normal':st.paragraph_format.keep_with_next=True
def para(text='',style=None,size=16,bold=False):
 p=d.add_paragraph(style=style);p.paragraph_format.space_after=Pt(3);p.paragraph_format.line_spacing=1.0
 p.paragraph_format.widow_control=True
 font(p.add_run(text),size,bold);return p
def head(text,level=2):
 p=para(text,f'Heading {level}',18 if level==1 else 16,True);p.paragraph_format.space_before=Pt(7);return p
def page():d.add_page_break()
def table(headers,rows,widths=None):
 if d.paragraphs:d.paragraphs[-1].paragraph_format.keep_with_next=True
 t=d.add_table(rows=1,cols=len(headers));t.alignment=WD_TABLE_ALIGNMENT.CENTER;t.autofit=False
 if widths is None:
  if len(headers)==2:widths=[5.0,12.1]
  elif len(headers)==3:widths=[3.3,6.3,7.5] if headers[0]!='ข้อ / คะแนน' else [2.2,6.3,8.6]
  else:widths=[17.1/len(headers)]*len(headers)
 for c,w in zip(t.columns,widths):c.width=Cm(w)
 for j,h in enumerate(headers):t.rows[0].cells[j].text=str(h)
 for row in rows:
  for c,v in zip(t.add_row().cells,row):c.text=str(v)
 for i,row in enumerate(t.rows):
  trPr=row._tr.get_or_add_trPr();trPr.append(OxmlElement('w:cantSplit'))
  if i==0:trPr.append(OxmlElement('w:tblHeader'))
  for j,cell in enumerate(row.cells):
   cell.width=Cm(widths[j]);cell.vertical_alignment=WD_CELL_VERTICAL_ALIGNMENT.CENTER
   tcPr=cell._tc.get_or_add_tcPr();mar=OxmlElement('w:tcMar')
   for edge in ['top','left','bottom','right']:
    e=OxmlElement('w:'+edge);e.set(qn('w:w'),'65');e.set(qn('w:type'),'dxa');mar.append(e)
   tcPr.append(mar)
   if i==0:
    shade=OxmlElement('w:shd');shade.set(qn('w:fill'),'E8E8E8');tcPr.append(shade)
   for p in cell.paragraphs:
    p.paragraph_format.space_after=Pt(0);p.paragraph_format.line_spacing=1.0
    p.paragraph_format.space_before=Pt(0)
    snap=OxmlElement('w:snapToGrid');snap.set(qn('w:val'),'0');p._p.get_or_add_pPr().append(snap)
    if len(rows)<=7 and i<len(t.rows)-1:p.paragraph_format.keep_with_next=True
    p.alignment=WD_ALIGN_PARAGRAPH.CENTER if i==0 or (len(headers)>=4 and j>0) else WD_ALIGN_PARAGRAPH.LEFT
    for r in p.runs:font(r,14 if headers[0]=='ข้อ / คะแนน' else 16,i==0)
 borders=OxmlElement('w:tblBorders')
 for edge in ['top','left','bottom','right','insideH','insideV']:
  e=OxmlElement('w:'+edge);e.set(qn('w:val'),'single');e.set(qn('w:sz'),'4');e.set(qn('w:color'),'D9D9D9');borders.append(e)
 t._tbl.tblPr.append(borders)
def fig(path,caption,width=16):
 after_table=body[-2].tag==qn('w:tbl')
 p=para();p.alignment=WD_ALIGN_PARAGRAPH.CENTER;p.paragraph_format.keep_with_next=True
 if after_table:p.paragraph_format.space_before=Pt(8)
 p.add_run().add_picture(str(path),width=Cm(width))
 q=para(caption,size=14);q.paragraph_format.space_after=Pt(7)
def link(label,target):
 p=para();h=OxmlElement('w:hyperlink');h.set(qn('r:id'),d.part.relate_to(target,RT.HYPERLINK,is_external=True))
 r=OxmlElement('w:r');pr=OxmlElement('w:rPr');rf=OxmlElement('w:rFonts')
 for k in ['ascii','hAnsi','cs']:rf.set(qn('w:'+k),'TH Sarabun New')
 pr.append(rf);sz=OxmlElement('w:sz');sz.set(qn('w:val'),'32');pr.append(sz);r.append(pr);tt=OxmlElement('w:t');tt.text=label;r.append(tt);h.append(r);p._p.append(h)
def data_table(which):
 if which=='A':
  table(['รอบ','10T (ms)','Tlocal (ms)','fe (Hz)','n (rpm)'],[[x['trial'],f"{float(x['ten_cycles_ms']):.2f}",f"{float(x['local_period_ms']):.3f}",f"{float(x['frequency_Hz']):.2f}",f"{float(x['scope_rpm_p7']):.2f}"] for x in cw[:3]],[3.3,3.2,3.4,3.5,3.7])
 elif which=='Aphase':
  table(['รอบ','φ12 (°)','φ23 (°)','φ31 (°)','ผลรวม (°)'],[[x['trial']]+[f"{float(x[k]):.2f}" for k in ['phase12_deg','phase23_deg','phase31_deg','phase_sum_deg']] for x in cw[:3]],[3.3,3.2,3.4,3.5,3.7])
 elif which=='Bsummary':
  table(['Nominal\n(rpm)','Reference\n(rpm)','T ± SD\n(ms)','fe ± SD\n(Hz)','n ± SD\n(rpm)'],[[s['nominal_rpm'],s['reference_rpm'],f"{float(s['mean_period_ms_mean']):.3f} ± {float(s['mean_period_ms_sample_sd']):.3f}",f"{float(s['frequency_Hz_mean']):.2f} ± {float(s['frequency_Hz_sample_sd']):.2f}",f"{float(s['scope_rpm_p7_mean']):.2f} ± {float(s['scope_rpm_p7_sample_sd']):.2f}"] for s in summ],[2.3,2.6,3.8,4.1,4.3])
 elif which=='Bphase':
  table(['Nominal (rpm)','φ12 ± SD (°)','φ23 ± SD (°)','φ31 ± SD (°)'],[[s['nominal_rpm']]+[f"{float(s[k+'_mean']):.2f} ± {float(s[k+'_sample_sd']):.2f}" for k in ['phase12_deg','phase23_deg','phase31_deg']] for s in summ],[3.3,4.6,4.6,4.6])
 elif which=='C':
  table(['รอบ CCW','10T (ms)','Tlocal (ms)','fe (Hz)','n magnitude\n(rpm)'],[[x['trial'],f"{float(x['ten_cycles_ms']):.2f}",f"{float(x['local_period_ms']):.3f}",f"{float(x['frequency_Hz']):.2f}",f"{float(x['speed_magnitude_p7_rpm']):.2f}"] for x in cc],[3.3,3.2,3.4,3.3,3.9])
 elif which=='Cphase':
  table(['รอบ CCW','φ13 (°)','φ32 (°)','φ21 (°)','ผลรวม (°)'],[[x['trial']]+[f"{float(x[k]):.2f}" for k in ['adjacent1_deg','adjacent2_deg','adjacent3_deg','sum_deg']] for x in cc],[3.3,3.2,3.4,3.5,3.7])
 elif which=='rawCW':
  table(['Trial','10T\n(ms)','Tlocal\n(ms)','Δ12 / Δ23 / Δ31 (ms)','Pilot\n(rpm)'],[[x['trial'],f"{float(x['ten_cycles_ms']):.2f}",f"{float(x['local_period_ms']):.3f}",' / '.join(f"{float(x[k])*float(x['local_period_ms'])/360:.3f}" for k in ['phase12_deg','phase23_deg','phase31_deg']),f"{float(x['pilot_window_mean_rpm']):.1f}"] for x in cw],[3.2,2.2,2.6,6.1,3.0])
 elif which=='rawCCW':
  table(['Trial','10T\n(ms)','Tlocal\n(ms)','Δ13 / Δ32 / Δ21 (ms)','Pilot\n(rpm)'],[[x['trial'],f"{float(x['ten_cycles_ms']):.2f}",f"{float(x['local_period_ms']):.3f}",' / '.join(f"{float(x[k])*float(x['local_period_ms'])/360:.3f}" for k in ['adjacent1_deg','adjacent2_deg','adjacent3_deg']),['ไม่กำหนด*','−1974','−1970'][i]] for i,x in enumerate(cc)],[3.2,2.2,2.6,6.1,3.0])

# Cover retains the source artwork.
para('LAB 2.3 BLDC Motor','Title',16,True);para('Name',bold=True)
for i in range(3):para('ชื่อ–นามสกุล ................................................................ รหัสนักศึกษา ................................')
para('Objectives',bold=True)
for i,t in enumerate(['ศึกษารูปคลื่นสามเฟสและอธิบายการขับมอเตอร์แบบ 6-Step','วัดคาบ ความถี่ และมุมเฟส พร้อมคำนวณความเร็วจากจำนวนคู่ขั้ว','ตรวจความสัมพันธ์ระหว่างความเร็วกับความถี่ที่ 2,000 / 3,000 / 4,000 rpm','เปรียบเทียบทิศ CW และ CCW กับลำดับเฟสที่วัดได้','วิเคราะห์ความทำซ้ำ ความต่างจากทฤษฎี และเชื่อมผลกับ Hall/BEMF และ FOC'],1):para(f'{i}. {t}')
para('รายงานผลการทดลองวันที่ 26–27 พฤศจิกายน 2569')
para('ผลหลัก: ความถี่เพิ่มตามความเร็ว มุมเฟสส่วนใหญ่ใกล้ 120° และลำดับเฟสกลับจาก 1→2→3 เป็น 1→3→2 เมื่อกลับทิศหมุน ทั้งนี้ระยะห่างเฟสของ CCW มีความแปรปรวนมากกว่า CW')

text=(OUT/'Lab23_Report_Content.md').read_text(encoding='utf-8')
lines=text.splitlines();i=0;reference_mode=False
while i<len(lines):
 ln=lines[i].strip()
 if not ln:i+=1;continue
 if ln=='@page':pass  # Major headings control pagination; subsections flow naturally.
 elif ln.startswith('@data '):data_table(ln[6:])
 elif ln.startswith('@fig '):
  path,caption,width=ln[5:].split('|')
  width=float(width)
  if path.endswith('A_repeatability.png'):width=13.5
  if path.endswith('L23_B_T06_period_local.png'):width=12.5
  fig(R/path,caption,width)
 elif ln.startswith('@link '):label,target=ln[6:].split('|',1);link(label,target)
 elif ln.startswith('# '):
  reference_mode=ln.startswith('# 8 ')
  head(ln[2:],1).paragraph_format.page_break_before=ln.startswith(('# 1 ','# 2 ','# 3 ','# 4 ','# 5 ','# ภาคผนวก ก'))
 elif ln.startswith('## '):head(ln[3:],2)
 elif ln.startswith('### '):head(ln[4:],3)
 elif ln.startswith('|'):
  chunk=[]
  while i<len(lines) and lines[i].strip().startswith('|'):
   cells=[x.strip() for x in lines[i].strip().strip('|').split('|')]
   if not all(re.fullmatch(r'[-: ]+',c) for c in cells):chunk.append(cells)
   i+=1
  table(chunk[0],chunk[1:]);continue
 else:para(ln)
 if reference_mode:d.paragraphs[-1].paragraph_format.line_spacing=Pt(18)
 i+=1
update=OxmlElement('w:updateFields');update.set(qn('w:val'),'true');d.settings.element.append(update)
d.core_properties.title='Lab 2.3 BLDC Motor';d.core_properties.subject='รายงานผลการทดลอง Section A B C';d.core_properties.author='';d.core_properties.last_modified_by=''
d.save(FINAL)
# Preserve noneditable source parts byte for byte (including footer fields/artwork).
with zipfile.ZipFile(TEMPLATE) as z:original={n:z.read(n) for n in z.namelist()}
with zipfile.ZipFile(FINAL) as z:parts={n:z.read(n) for n in z.namelist()}
editable={'word/document.xml','word/_rels/document.xml.rels','word/styles.xml','word/settings.xml','[Content_Types].xml','docProps/core.xml','docProps/app.xml'}
for n,b in original.items():
 if n not in editable:parts[n]=b
with zipfile.ZipFile(FINAL,'w',zipfile.ZIP_DEFLATED) as z:
 for n,b in parts.items():z.writestr(n,b)
assert all(parts[n]==b for n,b in original.items() if n not in editable)
(OUT/'report_build_manifest.json').write_text(json.dumps({'template_sha256':hashlib.sha256(TEMPLATE.read_bytes()).hexdigest(),'report_sha256':hashlib.sha256(FINAL.read_bytes()).hexdigest(),'source_parts_preserved':len(original)-len(editable),'input_content':'Lab23_Report_Content.md','graphs':['A_repeatability','B_frequency','B_phase','C_comparison']},indent=2),encoding='utf-8')
print(FINAL)
