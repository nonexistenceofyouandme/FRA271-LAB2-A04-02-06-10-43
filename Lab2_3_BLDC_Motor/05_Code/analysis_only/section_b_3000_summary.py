"""Analysis/file bookkeeping only. No hardware access. Reviewed PNG cursor inputs in ms."""
from pathlib import Path
import csv, hashlib, json, shutil
from datetime import datetime, timezone, timedelta
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[2]
B = ROOT / '02_Section_B'
mapping = {'1':'overview','11':'period_local','10':'period10','12':'phase12','23':'phase23','31':'phase31'}
manifest = ROOT/'00_Plan_and_References/Capture_Manifest.csv'
with manifest.open(encoding='utf-8-sig',newline='') as f:
    reader=csv.DictReader(f); fields=reader.fieldnames; captures=list(reader)
for suffix,role in mapping.items():
    src=ROOT/'01_Section_A/raw/screenshots'/f'M3TTT{suffix}.png'
    dst=B/'raw/screenshots'/f'L23_B_T03_{role}.png'
    shutil.copy2(src,dst)
    digest=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
    assert digest(src)==digest(dst)
    capture_id=f'B_T03_{role}'
    if not any(r['capture_id']==capture_id for r in captures):
        captures.append(dict(capture_id=capture_id,section='B',trial_id='B_T03',role=role,original_filename=src.name,device_timestamp='',import_timestamp_with_timezone=datetime.now(timezone(timedelta(hours=7))).isoformat(),local_path=str(dst.relative_to(ROOT)),sha256=digest(dst),config_id='B_T03_SCOPE',validity='accepted_with_cursor_note',notes='Shared CH2 and CH3 cursor mismatches20us cancel; see 3000rpm_Discussion.md; source preserved'))
with manifest.open('w',encoding='utf-8-sig',newline='') as f:
    w=csv.DictWriter(f,fieldnames=fields);w.writeheader();w.writerows(captures)

trials=np.arange(1,4)
dt10=np.array([28.40,28.40,28.40])
local=np.array([2.860,2.860,2.840])
delays=np.array([[.960,.940,.960],[.980,.960,.940],[.960,.940,.940]])
pilot=np.array([2988.,2966.4,3048.])
period=dt10/10; freq=1000/period; rpm=60*freq/7
phase=360*delays/local[:,None]
rows=[]
for i in range(3):
    rows.append(dict(trial_id=f'B_T0{i+1}',reference_rpm=3024,delta10_ms=dt10[i],period_ms=period[i],local_period_ms=local[i],frequency_Hz=freq[i],scope_rpm_p7=rpm[i],pilot_window_mean_rpm=pilot[i],phase12_deg=phase[i,0],phase23_deg=phase[i,1],phase31_deg=phase[i,2],phase_sum_deg=phase[i].sum()))
with (B/'analysis/3000rpm_Reviewed_Trials.csv').open('w',newline='',encoding='utf-8-sig') as f:
    w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
log=B/'config/Trial_Log.csv'
with log.open(encoding='utf-8-sig',newline='') as f:
    r=csv.DictReader(f);fields=r.fieldnames;logs=list(r)
for r in logs:
    if r['trial_id']=='B_T03':
        r['status']='accepted_images_user_reported_stopped';r['capture_ids']='M3TTT1 M3TTT11 M3TTT10 M3TTT12 M3TTT23 M3TTT31'
with log.open('w',encoding='utf-8-sig',newline='') as f:
    w=csv.DictWriter(f,fieldnames=fields);w.writeheader();w.writerows(logs)

plt.rcParams.update({'font.size':14,'axes.spines.top':False,'axes.spines.right':False})
fig,axes=plt.subplots(1,2,figsize=(13,5.2),layout='constrained')
axes[0].plot(trials,rpm,'o-',lw=2.5,label='Scope: 10 cycles, p = 7',color='#2166ac')
axes[0].plot(trials,pilot,'s--',lw=2.5,label='Pilot: sampled window mean',color='#b35806')
axes[0].axhline(3024,color='black',ls=':',lw=2,label='Reference: 3024 rpm')
axes[0].set(ylabel='Mechanical speed (rpm)',xlabel='Trial',xticks=trials,ylim=(2945,3070))
axes[0].legend(loc='lower left',fontsize=10)
for j,(label,color,marker) in enumerate(zip(['CH1 to CH2','CH2 to CH3','CH3 to CH1'],['#2166ac','#b35806','#762a83'],['o','s','^'])):
    axes[1].plot(trials,phase[:,j],marker=marker,lw=2.5,color=color,label=label)
axes[1].axhline(120,color='black',ls=':',lw=2,label='Ideal: 120 degrees')
axes[1].set(xlabel='Trial',ylabel='Phase lag (degrees; local period)',xticks=trials,ylim=(116,125.5))
axes[1].legend(loc='upper right',fontsize=10)
for ax in axes:ax.grid(alpha=.3)
fig.suptitle('Nominal 3000 rpm: three repeats (no error bars)')
fig.savefig(B/'figures/3000rpm_repeatability.png',dpi=400)
fig.savefig(B/'figures/3000rpm_repeatability.pdf')
print(json.dumps({'trials':rows,'pilot_mean':pilot.mean(),'pilot_sample_sd':pilot.std(ddof=1),'phase_mean':phase.mean(axis=0).tolist(),'phase_sample_sd':phase.std(axis=0,ddof=1).tolist()},indent=2))
