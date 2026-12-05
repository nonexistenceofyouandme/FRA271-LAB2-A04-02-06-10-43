# Section C: direction and repeatability

Completed 2026-11-27. User reports scope/motor stopped and CCW for C_T03. No hardware commands were issued during this analysis. Approved plan and preregistered predictions: ../config/Section_C_Brief_and_Predictions.md. Source criterion: Lab2/manual_lab2.pdf p35. Positive CW baseline is Section A, with viewpoint retrospectively confirmed by user as shaft end toward motor body. Three reverse captures are C_T01, C_T02R1 and C_T03; original C_T02 is excluded at user's request and retained.

## Final image review

RTTT1/10/11/13/32/21 visually inspected. Overview uses 5ms/div, local views 1ms/div, probes10X, channels20V/div. All show STOP. Ten-cycle cursors: -28.10 to15.00ms, delta43.10ms (11 matching CH1 edges). Local CH1: -6.520 to-2.200ms, T4.320ms. Phase chain: CH1(-6.520)→CH3(-5.060)→CH2(-3.520)→CH1(-2.200)ms. Shared timestamps match and cursors coincide with rising envelope edges at image resolution. Extra RTTT12/31 are unused; originals retained.

Delays1.460/1.540/1.320ms yield121.67/128.33/110.00°. Sum360° establishes consistent shared endpoints, not independent evidence of equally spaced phases. No cursor relocation is justified merely to force120°. Local T differs from ten-cycle mean4.310ms by0.23%.

## Results

|CCW repeat|10-cycle mean T (ms)|Local T (ms)|fe (Hz)|Conditional speed magnitude (rpm)|13 / 32 / 21 (degrees)|
|---|---:|---:|---:|---:|---|
|1 C_T01*|4.300|4.300|232.56|1993.36|122.23 /117.21 /120.56|
|2 C_T02R1|4.340|4.300|230.41|1974.98|118.88 /122.23 /118.88|
|3 C_T03|4.310|4.320|232.02|1988.73|121.67 /128.33 /110.00|

*C_T01 phase13 was inferred from two images of the same frozen capture; its direct phase13 screenshot was invalid. Its sampled speed failed the preliminary±2% stability criterion. Include it for descriptive phase-order/capture statistics with this limitation, not as a fully qualified steady repeat. C_T02R1 replaces excluded C_T02.

|Quantity, mean ± sample SD (n=3)|CW|CCW|
|---|---:|---:|
|Electrical frequency (Hz)|233.65 ±0.55|231.66 ±1.11|
|10-cycle mean period (ms)|4.280 ±0.010|4.317 ±0.021|
|Conditional speed magnitude (rpm), p=7|2002.68 ±4.68|1985.69 ±9.56|
|Frequency CV|0.234%|0.481%|

All three CCW captures have temporal order1→3→2→1, opposite to CW1→2→3→1, supporting the primary direction prediction. Physical CCW was reported for each run. Positive CW observations were user-confirmed retrospectively. Reversal is supported for this setup and mapping; it does not establish a universal sign-to-direction convention.

Using fe=p|n|/60 at |reference|2004rpm and p7 predicts233.8Hz. CW mean is0.066% below this and CCW0.914% below. CCW frequency is0.848% below CW (equivalent conditional speed difference16.99rpm). Periods remain close but are not identical. Reference is not actual speed; controller regulation, capture timing and cursor placement can contribute. These data do not isolate a causal effect of direction on attainable speed or efficiency.

CCW adjacent phase means±SD are120.93±1.79°,122.59±5.57°,116.48±5.67° for13/32/21. CW corresponding temporal steps are119.25±1.41°,121.49±0.64°,119.25±0.32° for12/23/31. CCW trial3 is the main source of spread; its largest departure from120° is-10° (8.33%). A20us cursor shift corresponds to~1.67° at T4.32ms, so a single20us adjustment cannot explain all of this deviation. Possible causes include selected envelope-edge ambiguity/PWM features or nonuniform commutation timing; these remain hypotheses. No raw time-series or calibrated timebase/probe uncertainty is available to distinguish them. Do not describe the three phases as proven exactly120° apart.

Pilot last-window means for C_T02R1 and C_T03 were-1974 and-1970rpm. The C_T03 scope estimate magnitude1988.73rpm differs by18.73rpm (~0.95%). Pilot is a sparse controller estimate, not independent tachometry, and windows are not synchronized with scope. C_T03 first observation was alreadyRUN; exact start actor/time is unknown. All24 C_T03 sampled fault flags were0. Repeated UI values may reflect polling refresh. No single steady Pilot mean is assigned to C_T01 after its criterion failure.

SD quantifies between-capture scatter, not instrument uncertainty or confidence intervals. n3 is small and the C_T01 qualification is material. Powered terminal-voltage envelopes do not directly establish pure back-EMF, mechanical rotor angle or zero-crossing timing. Measured phase here means360 delta_t/localT, not an independently measured rotor phase.

## Figure captions and evidence

Direction_Comparison.png/.pdf: blue circles CW, orange squares CCW. Left shows measured electrical frequency from10cycles for each capture; connecting lines only guide the eye across repeat indices. Dashed reference233.8Hz assumes actualspeed equals2004rpm and p7. Right shows all phase observations (faint markers), means and sampleSD (n3), using localT in both directions. CCW shows greater phase scatter, particularly trial3. Same ordinal temporal step is compared; channel-pair labels differ by direction.

Phase_Order.png/.pdf: numerical time-axis diagram of cumulative measured delays from CH1, not synthesized voltage waveforms. The phase order reverses consistently. Asterisk marks C_T01 cross-image inference and sampled-speed limitation. CW accumulated endpoints can differ slightly from separately measured localT; closure errors are retained (about±1.68°), not normalized away.

Tables: Measurements.csv (local period), Direction_Reviewed_Trials.csv (separate mean/local periods), Direction_Summary.csv. Raw images and Pilot JSON remain under ../raw. Capture_Manifest.csv records original filenames, standard copies and SHA256 hashes. Code: ../../05_Code/analysis_only/section_c_summary.py; explanation: ../../05_Code/Code_Explanation.md. PNG300DPI and vectorPDF exports were visually inspected for labels, bounds and legend placement.

Section C collection and analysis complete. Stop for user discussion; no next experimental set started.
