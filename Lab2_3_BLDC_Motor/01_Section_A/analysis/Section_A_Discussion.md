# Section A — three-run analysis (27 Nov 2026)

## Scope and equations
Three independent starts: A_T01R1, A_T02, A_T03, each with 2000-rpm nominal command and 2004-rpm Pilot reference. Original A_T01 is an incomplete extra run and is excluded from n=3 summaries, but its raw screenshots/observations are retained. All three captures show scope STOP, CH1–CH3 simultaneously, 5 ms/div overview and 1 ms/div cursor images. Use f_e=10/Δt_10 (seconds), n=60f_e/p with configured p=7, phase=360Δt_pair/T_e. The source code gives p=7; this was not independently measured. Scope trigger CH3 was 6.4 V in T01R1 and 0 V in T02/T03; trigger level is not the BEMF zero crossing.

|run|Δt for 10 cycles ms|T_e ms|f_e Hz|derived rpm if p=7|local T ms|phase12 deg|phase23 deg|phase31 deg|raw sum deg|
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|A_T01R1|42.90|4.290|233.100|1998.0|4.300|120.84|122.52|119.16|362.52|
|A_T02|42.80|4.280|233.645|2002.7|4.280|119.44|121.12|119.44|360.00|
|A_T03|42.70|4.270|234.192|2007.4|4.280|118.03|121.41|119.72|359.16|

## Interpretation and prediction
Mean T_e=4.280 ms, sample SD=0.010 ms (n=3); mean derived speed=2002.7 rpm, sample SD=4.7 rpm, CV=0.234%. The prediction for actual 2000 rpm and p=7 was T_e=4.2857 ms and f_e=233.33 Hz. Mean period differs by -0.0057 ms (-0.133%) and derived speed by +2.7 rpm (+0.134%). This supports the expected timing scale conditional on p=7. Comparing derived speed to the 2000-rpm command does not independently verify accuracy. Pilot speed is also an estimate and was sparsely sampled, not synchronized to scope; use its log only as context.
Three phase-order sequences show CH1→CH2→CH3→next CH1, with each lag near ideal 120 electrical degrees. Across-run mean lags are 119.44°, 121.68°, 119.44°; sample SDs 1.40°, 0.74°, 0.28° respectively. Each phase SD uses three independent runs, not the number of wave cycles or channels. T01R1 raw pair sum is 20 µs longer than the local period because the same CH2 edge was placed 20 µs differently across screenshots; T03 three-pair sum4.260 ms differs from local4.280 ms by20 µs. Thus closure discrepancies of +2.52°,-0.84° versus the 10-cycle mean are consistent with cursor placement/local-cycle differences. The exact physical phase imbalance is not resolved.

## Signal physics and limitations
The screenshots show three PWM-modulated terminal/measurement-point envelopes with recurring sloped and flat regions and an ordered six-step pattern. A displayed automatic Period around14 µs follows PWM switching and is not electrical period. Conducting versus floating phase and BEMF zero crossing cannot be labeled quantitatively from these screenshots alone: the point transfer functions/virtual-neutral reference, independent commutation markers, and raw waveform exports are unavailable. Therefore 30° zero-crossing-to-commutation delay and pure trapezoidal BEMF shape are theoretical expectations, not verified measurements here. The three traces were displayed at20 V/div with vertical offsets; apparent on-screen height does not establish absolute BEMF voltage.
Uncertainty: sample SD represents between-run repeatability only. Cursor placement changed by20 µs in observed images (equivalent ~1.7 electrical degrees at4.28 ms), showing reading variability, not a calibrated uncertainty bound. Scope timebase accuracy, cursor resolution, probe transfer ratio, true pole-pair count, and acquisition-to-Pilot synchronization were not established. No formal CI or accuracy claim is made. Earlier invalid rise-to-fall local-period screenshots and preceding-cycle phase31 remain preserved in the manifest and were excluded from the table.

## Figure captions
- A_period_speed.png: 10-cycle mean period and local period for three runs, with nominal 2000-rpm prediction; derived rpm assumes p=7. Each marker is one independent start (n=3); no error bars because each start provides one reviewed cursor estimate and instrument uncertainty is not calibrated. The tight range is repeatability, not proven absolute accuracy.
- A_phase_lag.png: same-cycle CH1→CH2, CH2→CH3, and CH3→nextCH1 lags across the three starts, compared with ideal 120°. Distinct marker/line styles and fixed colors identify pairs. Each point is one cursor measurement; no error bars for the same reason. Differences include cursor placement variability.
