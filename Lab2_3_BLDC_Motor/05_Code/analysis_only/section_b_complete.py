"""Reviewed screenshot analysis/bookkeeping only; never controls hardware.
Inputs: retained A CSV, B 3000 CSV and manually reviewed 4000 cursor times (ms).
Output: all-speed tables, report figures, summary statistics, B_T06 evidence index.
"""
from pathlib import Path
import csv,json,hashlib,shutil
from datetime import datetime,timezone,timedelta
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
R=Path(__file__).resolve().parents[2]; B=R/'02_Section_B'
def read(p):
    with p.open(encoding='utf-8-sig',newline='') as f:return list(csv.DictReader(f))
def write(p,rows):
    with p.open('w',encoding='utf-8-sig',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
manifest=R/'00_Plan_and_References/Capture_Manifest.csv'; captures=read(manifest)
for suffix,role in {'1':'overview','11':'period_local','10':'period10','12':'phase12','23':'phase23','31':'phase31'}.items():
    src=R/'01_Section_A/raw/screenshots'/f'M4TTT{suffix}.png';dst=B/'raw/screenshots'/f'L23_B_T06_{role}.png'
    shutil.copy2(src,dst)
    sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
    assert sha(src)==sha(dst)
    cid=f'B_T06_{role}'
    if not any(x['capture_id']==cid for x in captures):
        captures.append(dict(capture_id=cid,section='B',trial_id='B_T06',role=role,original_filename=src.name,device_timestamp='',import_timestamp_with_timezone=datetime.now(timezone(timedelta(hours=7))).isoformat(),local_path=str(dst.relative_to(R)),sha256=sha(dst),config_id='B_T06_SCOPE',validity='accepted_at_image_resolution',notes='Consistent same-cycle edges;10cycles21.60ms,local2.160ms,three delays0.720ms;source preserved'))
write(manifest,captures)
logs=read(B/'config/Trial_Log.csv')
for x in logs:
    if x['trial_id']=='B_T06':x['status']='accepted_images_user_reported_stopped';x['capture_ids']='M4TTT1 M4TTT11 M4TTT10 M4TTT12 M4TTT23 M4TTT31'
write(B/'config/Trial_Log.csv',logs)
ms=read(B/'analysis/Measurements.csv')
if not any(x['trial_id']=='B_T06' for x in ms):ms.append(dict(trial_id='B_T06',capture_id='B_T06_period10',delta_t_10_ms=21.60,electrical_period_ms=2.160,electrical_frequency_Hz=10000/21.60,scope_rpm_if_p7=600000/21.60/7,pilot_rpm=3966,validity='accepted_at_image_resolution',notes='samecyclelocal2.160ms;phase0.720/0.720/0.720ms=>120/120/120deg;sum360'))
write(B/'analysis/Measurements.csv',ms)
rows=[]
def add(trial,nom,ref,dt,local,delays,pilot):
    period=dt/10;f=1000/period;angles=np.array(delays)*360/local
    rows.append(dict(trial=trial,nominal_rpm=nom,reference_rpm=ref,ten_cycles_ms=dt,mean_period_ms=period,local_period_ms=local,frequency_Hz=f,scope_rpm_p7=f*60/7,pilot_window_mean_rpm=pilot,phase12_deg=angles[0],phase23_deg=angles[1],phase31_deg=angles[2],phase_sum_deg=angles.sum()))
for a,p in zip(read(R/'01_Section_A/analysis/Section_A_Reviewed_Trials.csv'),[1992,1989.6,2005.5]):
    add(a['trial'],2000,2004,float(a['ten_cycles_ms']),float(a['local_period_ms']),[float(a[k]) for k in ['phase12_ms','phase23_ms','phase31_ms']],p)
for a,d in zip(read(B/'analysis/3000rpm_Reviewed_Trials.csv'),[[.96,.94,.96],[.98,.96,.94],[.96,.94,.94]]):
    add(a['trial_id'],3000,3024,float(a['delta10_ms']),float(a['local_period_ms']),d,float(a['pilot_window_mean_rpm']))
for t,dt,local,d,p in [('B_T04',21.6,2.16,[.72,.70,.74],3972),('B_T05',21.5,2.18,[.72,.72,.74],3954),('B_T06',21.6,2.16,[.72,.72,.72],3966)]:add(t,4000,4008,dt,local,d,p)
write(B/'analysis/All_Speeds_Reviewed_Trials.csv',rows);write(B/'analysis/4000rpm_Reviewed_Trials.csv',rows[-3:])
summ=[]
for nom in [2000,3000,4000]:
    rr=[x for x in rows if x['nominal_rpm']==nom];s={'nominal_rpm':nom,'reference_rpm':rr[0]['reference_rpm'],'n':3}
    for k in ['mean_period_ms','frequency_Hz','scope_rpm_p7','pilot_window_mean_rpm','phase12_deg','phase23_deg','phase31_deg']:
        v=np.array([x[k] for x in rr]);s[k+'_mean']=float(v.mean());s[k+'_sample_sd']=float(v.std(ddof=1))
    s['frequency_vs_reference_pct']=(s['frequency_Hz_mean']/(7*s['reference_rpm']/60)-1)*100
    summ.append(s)
write(B/'analysis/All_Speeds_Summary.csv',summ)
plt.rcParams.update({'font.size':14,'axes.spines.top':False,'axes.spines.right':False})
colors={2000:'#2166ac',3000:'#b35806',4000:'#762a83'}
fig,ax=plt.subplots(1,3,figsize=(17,5.5),layout='constrained')
xx=np.linspace(1900,4100,100)
ax[0].plot(xx,7*xx/60,'k--',lw=2,label='Theory: p = 7')
for s in summ:
    nom=s['nominal_rpm'];rr=[r for r in rows if r['nominal_rpm']==nom];c=colors[nom]
    ax[0].errorbar(s['reference_rpm'],s['frequency_Hz_mean'],yerr=s['frequency_Hz_sample_sd'],fmt='o',color=c,capsize=5,label=f'{nom} rpm')
    ax[1].errorbar(s['pilot_window_mean_rpm_mean'],s['frequency_Hz_mean'],xerr=s['pilot_window_mean_rpm_sample_sd'],yerr=s['frequency_Hz_sample_sd'],fmt='o',color=c,capsize=5)
    ax[1].scatter([r['pilot_window_mean_rpm'] for r in rr],[r['frequency_Hz'] for r in rr],color=c,marker='x',s=55)
ax[1].plot(xx,7*xx/60,'k--',lw=2)
for k,label,marker in [('phase12_deg','CH1 to CH2','o'),('phase23_deg','CH2 to CH3','s'),('phase31_deg','CH3 to CH1','^')]:
    for s in summ:ax[2].errorbar(s['reference_rpm'],s[k+'_mean'],yerr=s[k+'_sample_sd'],fmt=marker,color=colors[s['nominal_rpm']],capsize=4)
    ax[2].plot([],[],marker=marker,ls='none',color='black',label=label)
ax[2].axhline(120,color='black',ls='--',lw=2)
ax[0].set(xlabel='Actual reference (rpm)',ylabel='Electrical frequency (Hz)')
ax[1].set(xlabel='Pilot sampled speed (rpm)',ylabel='Electrical frequency (Hz)')
ax[2].set(xlabel='Actual reference (rpm)',ylabel='Phase lag (degrees; local period)',ylim=(115,125))
ax[0].legend(fontsize=10);ax[2].legend(fontsize=10)
for a in ax:a.grid(alpha=.3);a.set_xticks([2004,3024,4008])
fig.suptitle('Three repeats per speed; error bars = sample SD (not uncertainty or CI)')
for ext in ['png','pdf']:fig.savefig(B/f'figures/All_Speeds_Comparison.{ext}',dpi=400)
plt.close(fig)
fig,ax=plt.subplots(1,2,figsize=(13,5.2),layout='constrained');rr=rows[-3:];tt=[1,2,3]
ax[0].plot(tt,[r['scope_rpm_p7'] for r in rr],'o-',lw=2.5,label='Scope: 10 cycles, p=7',color='#2166ac')
ax[0].plot(tt,[r['pilot_window_mean_rpm'] for r in rr],'s--',lw=2.5,label='Pilot window mean',color='#b35806')
ax[0].axhline(4008,color='black',ls=':',lw=2,label='Reference: 4008 rpm');ax[0].set(ylabel='Mechanical speed (rpm)',ylim=(3920,4020));ax[0].legend(loc='lower left',fontsize=10)
for k,label,marker,c in [('phase12_deg','CH1 to CH2','o','#2166ac'),('phase23_deg','CH2 to CH3','s','#b35806'),('phase31_deg','CH3 to CH1','^','#762a83')]:ax[1].plot(tt,[r[k] for r in rr],marker=marker,lw=2.5,label=label,color=c)
ax[1].axhline(120,color='black',ls=':',lw=2);ax[1].set(ylabel='Phase lag (degrees; local period)',ylim=(115,126));ax[1].legend(loc='upper right',fontsize=10)
for a in ax:a.set(xlabel='Trial',xticks=tt);a.grid(alpha=.3)
fig.suptitle('Nominal 4000 rpm: three repeats (no error bars)')
for ext in ['png','pdf']:fig.savefig(B/f'figures/4000rpm_repeatability.{ext}',dpi=400)
print(json.dumps(summ,indent=2))
