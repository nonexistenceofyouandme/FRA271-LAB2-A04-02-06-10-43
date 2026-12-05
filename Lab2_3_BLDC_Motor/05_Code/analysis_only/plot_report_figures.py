"""Analysis-only report plots from reviewed CSVs; no document or hardware controls."""
from pathlib import Path
import csv
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
R=Path(__file__).resolve().parents[2];AS=R/'04_Report/assets';AS.mkdir(exist_ok=True)
def read(p):
    with p.open(encoding='utf-8-sig',newline='') as f:return list(csv.DictReader(f))
cw=read(R/'02_Section_B/analysis/All_Speeds_Reviewed_Trials.csv')
cc=read(R/'03_Section_C/analysis/Direction_Reviewed_Trials.csv')[3:]
summ=read(R/'02_Section_B/analysis/All_Speeds_Summary.csv')
plt.rcParams.update({'font.size':13,'axes.spines.top':False,'axes.spines.right':False,'lines.linewidth':2.4,'savefig.dpi':350})
COL={2000:'#2166ac',3000:'#b35806',4000:'#762a83'}
def save(fig,name):
    fig.savefig(AS/(name+'.png'),dpi=350);fig.savefig(AS/(name+'.pdf'));plt.close(fig)
fig,axs=plt.subplots(2,1,figsize=(6.6,6.0),layout='constrained')
axs[0].plot([1,2,3],[float(x['mean_period_ms']) for x in cw[:3]],'o-',color=COL[2000],label='10-cycle mean')
axs[0].axhline(60000/(7*2004),ls='--',color='black',label='Reference-based prediction')
axs[0].set(ylabel='Electrical period (ms)',xticks=[1,2,3]);axs[0].legend(fontsize=10)
for k,m,label in [('phase12_deg','o','CH1 → CH2'),('phase23_deg','s','CH2 → CH3'),('phase31_deg','^','CH3 → CH1')]:axs[1].plot([1,2,3],[float(x[k]) for x in cw[:3]],marker=m,label=label)
axs[1].axhline(120,ls='--',color='black');axs[1].set(xlabel='Repeat number',ylabel='Phase delay (°)',xticks=[1,2,3],ylim=(116,125));axs[1].legend(ncol=3,fontsize=9)
for a in axs:a.grid(alpha=.25)
save(fig,'A_repeatability')
fig,ax=plt.subplots(figsize=(6.6,4.5),layout='constrained');x=np.linspace(1900,4100,100);ax.plot(x,7*x/60,'k--',label='Prediction: p = 7')
for s in summ:
 n=int(s['nominal_rpm']);ax.errorbar(float(s['reference_rpm']),float(s['frequency_Hz_mean']),yerr=float(s['frequency_Hz_sample_sd']),fmt='o',color=COL[n],capsize=5,label=f'{n} rpm; mean ± SD')
ax.set(xlabel='Actual speed reference (rpm)',ylabel='Electrical frequency (Hz)');ax.grid(alpha=.25);ax.legend(fontsize=10);save(fig,'B_frequency')
fig,ax=plt.subplots(figsize=(6.6,4.5),layout='constrained')
for k,m,label in [('phase12_deg','o','CH1 → CH2'),('phase23_deg','s','CH2 → CH3'),('phase31_deg','^','CH3 → CH1')]:
 ax.errorbar([float(s['reference_rpm']) for s in summ],[float(s[k+'_mean']) for s in summ],yerr=[float(s[k+'_sample_sd']) for s in summ],marker=m,capsize=4,label=label)
ax.axhline(120,color='black',ls='--');ax.set(xlabel='Actual speed reference (rpm)',ylabel='Phase delay (°)',ylim=(115,127));ax.grid(alpha=.25);ax.legend(fontsize=11);save(fig,'B_phase')
fig,axs=plt.subplots(2,1,figsize=(6.6,6.2),layout='constrained')
for d,rr,col,m in [('CW',cw[:3],COL[2000],'o'),('CCW',cc,COL[3000],'s')]:
 axs[0].plot([1,2,3],[float(x['frequency_Hz']) for x in rr],marker=m,color=col,label=d)
 for j in range(3):
  vals=[float(x[['phase12_deg','phase23_deg','phase31_deg'][j]]) if d=='CW' else float(x[f'adjacent{j+1}_deg']) for x in rr]
  xx=j+1+(-.06 if d=='CW' else .06);axs[1].scatter([xx]*3,vals,color=col,marker=m,alpha=.45)
  axs[1].errorbar(xx,np.mean(vals),yerr=np.std(vals,ddof=1),fmt=m,color=col,capsize=5,label=d+' mean ± SD' if j==0 else None)
axs[0].axhline(233.8,color='black',ls='--');axs[0].set(xlabel='Repeat number',ylabel='Frequency (Hz)',xticks=[1,2,3]);axs[0].legend(ncol=2)
axs[1].axhline(120,color='black',ls='--');axs[1].set(ylabel='Phase delay (°)',xticks=[1,2,3],xticklabels=['1→2 / 1→3','2→3 / 3→2','3→1 / 2→1'],xlabel='Pair: CW / CCW',ylim=(107,133));axs[1].legend(fontsize=10,ncol=2)
for a in axs:a.grid(alpha=.25)
save(fig,'C_comparison')
