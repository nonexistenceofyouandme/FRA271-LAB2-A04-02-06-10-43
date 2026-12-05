"""Analysis and evidence bookkeeping only; no hardware interfaces.
Reads reviewed cursor values (ms), retained CW CSV and sparse Pilot logs.
Outputs CSV, PNG/PDF, review and provenance. See Code_Explanation.md.
"""
from pathlib import Path
import csv, json, hashlib, shutil
from datetime import datetime, timezone
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
R=Path(__file__).resolve().parents[2]; C=R/'03_Section_C'; A=C/'analysis'; F=C/'figures'
F.mkdir(exist_ok=True)
def read(p):
    with p.open(encoding='utf-8-sig',newline='') as f:return list(csv.DictReader(f))
def write(p,rows):
    with p.open('w',encoding='utf-8-sig',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
ms=read(A/'Measurements.csv')
r=dict(zip(ms[0],['C_T03','CCW',-2004,43.1,4.32,10000/43.1,600000/43.1/7,1.46,1.54,1.32,360*1.46/4.32,360*1.54/4.32,110,360,'accepted_with_nonuniform_phase_spacing','User confirms stopped and CCW; shared edges -6.520,-5.060,-3.520,-2.200ms; preserve phase deviation; no inferred correction']))
ms=[x for x in ms if x['trial_id']!='C_T03']+[r];write(A/'Measurements.csv',ms)
manifest=read(R/'00_Plan_and_References/Capture_Manifest.csv')
for suffix,role in [('1','overview'),('10','period10'),('11','period_local'),('13','phase13'),('32','phase32'),('21','phase21')]:
    src=C/'raw/screenshots'/f'RTTT{suffix}.png';dst=src.with_name(f'L23_C_T03_{role}.png');shutil.copy2(src,dst)
    cid=f'C_T03_{role}';manifest=[x for x in manifest if x['capture_id']!=cid]
    manifest.append(dict(zip(manifest[0],[cid,'C','C_T03',role,src.name,'',datetime.now(timezone.utc).isoformat(),str(dst.relative_to(R)),hashlib.sha256(src.read_bytes()).hexdigest().upper(),'C_T03_SCOPE','accepted_with_nonuniform_phase_spacing','Six required images visually inspected; extras RTTT12/31 unused; original preserved'])))
write(R/'00_Plan_and_References/Capture_Manifest.csv',manifest)
logs=read(C/'config/Trial_Log.csv')
for x in logs:
    if x['trial_id']=='C_T03':
        x.update(physical_direction='CCW',status='accepted_images_user_reported_stopped');x['notes']+='; user reports scope/motor stopped and CCW; stop time unknown; RTTT images accepted with phase nonuniformity'
write(C/'config/Trial_Log.csv',logs)
cw=read(R/'02_Section_B/analysis/All_Speeds_Reviewed_Trials.csv')[:3]
rows=[]
for direction,source in [('CW',cw),('CCW',ms)]:
    for i,x in enumerate(source):
        dt=float(x['ten_cycles_ms'] if direction=='CW' else x['delta10_ms']);local=float(x['local_period_ms'] if direction=='CW' else x['period_ms'])
        if direction=='CW':angles=[float(x[k]) for k in ['phase12_deg','phase23_deg','phase31_deg']]
        else:angles=[float(x[k])*360/local for k in ['phase13_ms','phase32_ms','phase21_ms']]
        assert abs(sum(angles)-360)<2
        rows.append(dict(direction=direction,repeat=i+1,trial=x['trial'] if direction=='CW' else x['trial_id'],reference_rpm=2004 if direction=='CW' else -2004,ten_cycles_ms=dt,mean_period_ms=dt/10,local_period_ms=local,frequency_Hz=10000/dt,speed_magnitude_p7_rpm=600000/dt/7,adjacent1_deg=angles[0],adjacent2_deg=angles[1],adjacent3_deg=angles[2],sum_deg=sum(angles)))
write(A/'Direction_Reviewed_Trials.csv',rows)
summ=[]
for direction in ['CW','CCW']:
    rr=[x for x in rows if x['direction']==direction];s=dict(direction=direction,n=3)
    for k in ['mean_period_ms','frequency_Hz','speed_magnitude_p7_rpm','adjacent1_deg','adjacent2_deg','adjacent3_deg']:
        v=np.array([x[k] for x in rr]);s[k+'_mean']=v.mean();s[k+'_sample_sd']=v.std(ddof=1)
    s['frequency_cv_pct']=100*s['frequency_Hz_sample_sd']/s['frequency_Hz_mean'];s['frequency_vs_reference_pct']=100*(s['frequency_Hz_mean']/233.8-1);summ.append(s)
write(A/'Direction_Summary.csv',summ)
plt.rcParams.update({'font.size':14,'axes.spines.top':False,'axes.spines.right':False,'lines.linewidth':2.3})
colors={'CW':'#2166ac','CCW':'#b35806'};markers={'CW':'o','CCW':'s'}
fig,axes=plt.subplots(1,2,figsize=(12,5.4),layout='constrained')
for d in colors:
    rr=[x for x in rows if x['direction']==d]
    axes[0].plot([1,2,3],[x['frequency_Hz'] for x in rr],marker=markers[d],color=colors[d],label=d)
    for j,x in enumerate(rr):axes[1].scatter([1,2,3],[x[f'adjacent{k}_deg'] for k in [1,2,3]],color=colors[d],marker=markers[d],alpha=.45,s=45)
    s=next(x for x in summ if x['direction']==d)
    axes[1].errorbar([1,2,3],[s[f'adjacent{k}_deg_mean'] for k in [1,2,3]],yerr=[s[f'adjacent{k}_deg_sample_sd'] for k in [1,2,3]],color=colors[d],marker=markers[d],capsize=5,label=d+' mean ± SD')
axes[0].axhline(233.8,color='black',ls='--',label='Reference prediction (p = 7)');axes[0].set(xlabel='Repeat number',ylabel='Electrical frequency (Hz)',xticks=[1,2,3],title='Ten-cycle measurement');axes[0].legend(fontsize=11)
axes[1].axhline(120,color='black',ls='--');axes[1].set(xticks=[1,2,3],xticklabels=['1→2 / 1→3','2→3 / 3→2','3→1 / 2→1'],ylabel='Adjacent phase delay (°)',xlabel='Pair: CW / CCW',title='Local-period normalization');axes[1].legend(fontsize=11)
for ax in axes:ax.grid(alpha=.25)
fig.suptitle('Direction comparison: 3 captures per direction\nCCW trial 1 has speed/inference limitations',fontsize=14)
for ext in ['png','pdf']:fig.savefig(F/f'Direction_Comparison.{ext}',dpi=300)
plt.close(fig)
fig,ax=plt.subplots(figsize=(10,5),layout='constrained')
for d in colors:
    rr=[x for x in rows if x['direction']==d]
    order=[1,2,3,1] if d=='CW' else [1,3,2,1]
    for i,x in enumerate(rr):
        times=np.cumsum([0]+[x[f'adjacent{k}_deg']*x['local_period_ms']/360 for k in [1,2,3]])
        # Each row depicts measured edge times, not a synthesized voltage trace.
        y=(3-i) if d=='CCW' else (7-i)
        ax.plot(times,[y]*4,color=colors[d],marker=markers[d])
        for t,ch in zip(times,order):ax.annotate(f'CH{ch}',(t,y),xytext=(0,8),textcoords='offset points',ha='center',fontsize=11)
ax.set(yticks=[1,2,3,5,6,7],yticklabels=['CCW 3','CCW 2','CCW 1*','CW 3','CW 2','CW 1'],xlabel='Time from first CH1 rising edge (ms)',ylim=(.5,7.8),title='Measured rising-envelope order (not voltage waveforms)');ax.grid(axis='x',alpha=.25)
for ext in ['png','pdf']:fig.savefig(F/f'Phase_Order.{ext}',dpi=300)
plt.close(fig)
print(json.dumps(summ,indent=2))
