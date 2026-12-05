# A_T01R1 cursor review
Period10 screenshot: scope STOP,5ms/div. X1=-31.30ms; X2=11.60ms; delta42.90ms.
Visual check: both cursors align with starts of CH1 rising envelope; count10 cycles. Accepted at screenshot resolution; no subpixel/absolute accuracy claim.
Te=42.90/10=4.290ms;fe=10/0.04290=233.100233Hz;n=60fe/7=1998.001998rpm conditional on configured p7.
Difference from nominal2000rpm ~-0.10%; from reference2004rpm ~-0.30%. No simultaneous independent speed reference; uncertainty not yet evaluated. Do not interpret this as demonstrated accuracy or replace raw by rounded values.
Next: keep STOP, zoom stored waveform to1ms/div, X1 at central CH1 rising envelope start and X2 at next corresponding CH2 rising envelope start. Save L23_A_T01R1_phase12.png, show cursor delta and channel scales. No motor restart.

## CH1 -> CH2
X1=-1.260ms;X2=+0.180ms;delta1.440ms. Both cursors align with rising-envelope starts at screenshot resolution (approximately x320 and392). CH2 occurs later than CH1. Angle360*1.440/4.290=120.839161deg electrical; deviation from120deg=0.839161deg (0.699%). Close to ideal but no significance/accuracy claim before uncertainty evaluated.
Next on same STOP waveform: X1 at current CH2 rise x392;X2 at next CH3 rise x464; positions only visual guidance, use actual signal. Save L23_A_T01R1_phase23.png.

## CH2 -> CH3
X1=0.160ms X2=1.620ms delta1.460ms; phase=122.517483deg, excess over120=2.517483deg. Cursors visually at rising-envelope starts. Shared CH2 feature was0.180ms in phase12, now0.160ms: discrepancy20us, equivalent1.678deg usingTe4.290ms. This is evidence of cursor placement variability, not a formal uncertainty bound; preserve both readings, do not silently correct.
Next measure CH3->next CH1 withX1 kept at1.620ms andX2 at next CH1 rising-envelope start nearx534 in current800px image; actual edge dictates value. Save L23_A_T01R1_phase31.png. Check cyclic closure with local period, distinguish local vs10-cycle mean.

## CH3 -> CH1 next and closure
X1=1.620ms, X2=3.040ms, delta1.420ms; visually correct feature pair, phase=119.160839deg.
Raw pair sum1.440+1.460+1.420=4.320ms =>362.517483deg with10-cycle meanTe4.290ms; excess2.517483deg (0.6993%).
Do not normalize to360 or overwrite raw values. Shared CH2 edge0.180 vs0.160ms means raw sum includes20us extra (1.678322deg). CH3 shared1.620ms consistent. First CH1=-1.260, nextCH1=3.040 implies local interval4.300ms,10us longer than10-cycle mean; equivalent0.839161deg. Algebraic decomposition20us+10us explains sum difference but is not proof of physical cause; waveform drift/placement and timing uncertainty unresolved.
Next direct cursor image same frozen data: X1 CH1 rise at-1.260ms, X2 unchanged nextCH1 rise3.040ms. SaveL23_A_T01R1_period_local.png. Use actual edges, do not force values; record any placement difference. Then compare local period against multi-cycle mean. Still one run, not three repeats.
