# Lab 2.3 criteria audit and proposed supplementary study

> SUPERSEDED APPROACH, 2026-11-27: User confirms points were measured correctly and requests maximal analysis of existing A–C data. The unverified divider/reference speculation is withdrawn. D is not a prerequisite or an approved new experiment. Current coverage/discussion is 04_Report/Lab23_Integrated_Analysis.md. Old proposal retained as history; do not initiate it automatically.

2026-11-27. Status: A/B/C approved collections complete; entire manual analysis NOT yet complete. No new hardware run authorized or started by this audit. Manual pp31,34,35 visually reviewed. Page35 has six analysis headings and17 rubric rows totalling12.5points. This is evidence coverage, not a predicted grade.

|Rubric row, points|Coverage and remaining work|
|---|---|
|Three-phase drive principle,1|A/B/C evidence available; integrate explanatory theory|
|Hall versus Back EMF,0.5|Theory comparison still needed; no Hall experiment explicitly required|
|6-Step and FOC principles,1|Theory explanation still needed|
|6-Step/FOC advantages and disadvantages,1|Theory comparison still needed; no FOC hardware run explicitly required|
|Actual6-Step using BEMF,0.5|Motor operation/Pilot6STEP observed; source/config BEMF support available, exact flashed-build identity not established|
|Trapezoidal BEMF shape,1|Partial: powered measurement-point envelopes observed, not isolated BEMF; need transfer-function and interval interpretation|
|BEMF phase shift,1|Terminal-envelope timing measured; distinguish from isolated BEMF phase|
|Direction and phase order,0.5|Covered: CW1→2→3,CCW1→3→2; user viewpoint recorded|
|Speed from frequency,0.5|Covered conditional on source p7|
|Frequency/speed relationship,0.5|Covered at2000/3000/4000nominal; reference not actualspeed|
|Nonideal discrepancies,1|Covered in A/B/C discussions; synthesize and retain limits|
|Repeats and plausibility,0.5|Three descriptive captures/condition; C_T01 and B_T01 stability caveats must remain|
|Objectives/hypotheses/variables/literature,1|Plans/predictions available; supplemental plan pending approval|
|Complete procedure,0.5|Logs available; source of start/stop timestamps and actual order limitations retained|
|Presentation/summary/reasoning,1|Per-section outputs complete; final integrated report pending closure of gaps|
|Recommendations/references,0.5|Need consolidated bibliography and targeted recommendations|
|Program/circuit in each mode,0.5|Code explanation/source snapshots available; detailed signal chain/control diagram still needed; distinguish source from loaded build|

Additional explicit analysis headings on p35: trapezoidal signal divided into3regions, conducting/floating periods, zero crossing. Existing A discussion explicitly states these cannot be quantitatively identified from its screenshots alone. Do not claim completion merely because A/B/C labels are complete. The manual does not define the three-region boundaries here; distinguish geometric rising/flat/falling descriptions from electrical switch states and map them only with evidence.

## Proposed D: measurement-point interpretation, conducting/floating and zero crossing

Purpose: close specific evidence gaps without repeating the speed sweep or direction experiment. This proposed set has two stages; successful D0 is a prerequisite to D1. If D0 fails, report the missing mapping/reference rather than start an uninformative run.

D0, motor stopped, read-only/inspection: identify points1–3 and GND from manualp31 against actual lab adapter circuit/labels. Determine whether each is terminal voltage, divided/conditioned phase voltage or differentialBEMF; document gain, offset, clamp and reference. The official IHM08M1 schematic alone does not prove the lab adapter transfer function. Inspect available Workbench/Pilot configuration for6STEP sensorless, PWM, BEMF on/off sensing, ZCD delays; do not flash/change firmware. Source snapshot has p7, PWM70000Hz, rising/fallingZCD30deg, nominalbus12V, sensing thresholds and divider; these are source values, not automatically actual firmware settings. Establish an accessible commutation-state marker and correct BEMF reference before claiming direct ZC timing. If an additional probe is necessary, specify the exact verified node and ground in a separate concrete brief before connection; do not infer a pin from an image. Existing CH1–3/commonGND stay as documented until then. Never call oscilloscope trigger0V the BEMF zero crossing.

D1 proposed collection only after D0: nominal+2000rpm CW, expected actualref near+2004;bus readback near12V, same motor/no addedload/controller settings. Three independent stop/start runs, one condition only. Assistant verifies settings and logs Pilot estimates;user freezes scope then stopsmotor and supplies images. Scope probes10X at both probe/menu,DCcoupling. Initial overview5ms/div;detail0.5–1ms/div for an electrical cycle;zoom100–200us/div for candidate ZC/commutation,10–20us/div only for PWM/edge interpretation. Verticalscale chosen after D0: start existing20V/div foroverview, reduce only as appropriate to verified signal amplitude, ensuring no clipping and visible zero/reference. Acquisition settings/offsets/probe factors recorded perrun. Use scope zoom on frozen memory when possible, preserving association; if resolution insufficient acquire a separately identified capture, never present it as same event.

Independent/design variable: time within six-step electrical cycle and phase; fixed-speed diagnostic experiment, not a new speed sweep. Dependent:Te, interval boundaries/durations, voltage relative to verifiedreference, ZC-to-next-commutation delay. Controls:mapping,load,bus,command,direction,probe scale,controller and waveform reference. Three runs quantify between-run variation; multiple windows/channels within one run are not independent repeats.

Preregistered conditional predictions (new proposed experiment only, not retroactive A/B/C predictions): if p7 and actualspeed2004rpm,fe233.8Hz,Te4.27716ms;60degstepTe/6=0.71286ms;120degblockTe/3=1.42572ms;30degZC-to-commutationTe/12=0.35643ms. Ideal120degree six-step: perphase positiveconduction120deg,floating60deg,negativeconduction120deg,floating60deg. Thus two floating windows each~0.713ms per electricalcycle and conduction blocks~1.426ms; actual diode demagnetization means high-impedance switch command is not proof of zero current immediately. If30deg configured, expect ZC delay nearTe/12 after excluding demagnetization and accounting for PWM sampling. Compare normalized angles using measuredlocalTe, not exact reference-derived durations. A20us placement variation corresponds~1.68deg; this is sensitivity, not calibrated uncertainty. No formal acceptance tolerance invented without measurement capability. Consistent state sequence, identifiable reference crossing and delay near30deg support the model; unresolved reference/marker means inconclusive, not failed motor. Persistent resolved departures are retained and investigated.

Pertrial proposed records: overview;onecycle with visible amplitude/reference;CH1 floating/conducting intervals and3shape regions annotated after verification;CH1 risingZC and nextcommutation;CH1 fallingZC and nextcommutation;representative CH2/CH3 floating windows;actualconfig/Pilotlog. Suggested names D_T01_overview,cycle,float,zcrise,zcfall,phasecheck;user shortnames allowed,assistant maps/hashcopies. Record endpointtimes,delta_t,localTe,angle360delta_t/Te,signal/reference identity,and whether each label is measured,inferred or theoretical. PNGs sufficient only if necessary timing/reference is visible;CSV export optional,not assumed available.

Deliverables:annotated true captures,state/interval table,three-run timing/angle plot,mean/sampleSD,comparison to predictions,signal-chain/control explanation and consolidated A–D discussion. No need to rerun A/B/C or add4000rpm/CCW repeats solely for this diagnostic objective. C_T01 strictsteady replacement remains optional for stronger repeatability,not silently counted as fully qualified. Hall/FOC comparison is literature work unless user separately requests hardware comparison.

## Sources used for this proposal

- Lab2/manual_lab2.pdf pp31(probes),34(required background),35(analysis and rubric).
- ST UM3042 Rev2 June2024, pp3–5 six-step;pp14–20 sensor feedback,BEMF sampling,demagnetization,thresholds,ZCD timing: https://www.st.com/resource/en/user_manual/um3042-stm32-motor-control-sdk--6step-firmware-library-stmicroelectronics.pdf . In particularpp16–19 distinguish PWM-on halfbus threshold from PWM-off thresholds depending on recirculation; do not set arbitrary6V crossing from12Vbus.
- ST6-step firmware algorithm, sensing/configuration sections: https://wiki.st.com/stm32mcu/wiki/STM32MotorControl:6-step_Firmware_Algorithm . Used to cross-check nominal30degree timing and sampling-delay qualifications.
- Local source_snapshot/pmsm_motor_parameters.h line31 p7;drive_parameters.h lines38–66 BEMF/PWM/ZCD;power_stage_parameters.h divider and nominalbus. Source provenance is retained in Source_Manifest.csv; flashed-build equality is unknown.

Await user's agreement with proposed staged study before hardware work. On agreement, complete D0 and brief actual measurement points/settings before D1. If mapping cannot be established, explain what is unmeasurable and request the relevant lab circuit information instead of adding arbitrary runs.
