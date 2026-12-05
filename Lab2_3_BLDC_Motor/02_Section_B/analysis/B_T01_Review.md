# Section B, trial B_T01 — 3000 rpm nominal

User manually set Pilot near 3025 rpm. The register readback was 3024 rpm. Assistant started the motor at 2026-11-27 01:16:53 +07:00; Pilot showed RUN, VBUS 12 V, 33 °C, fault flags 0. Eight sparse speed observations over about 4.5 s were 2934–3054 rpm, mean 2988 rpm. These are UI observations, not continuous or scope-synchronized speed measurements. Raw JSON: `../raw/B_T01_pilot_observations.json`. User reports that both scope and motor are now stopped; exact stop time was not measured.

The six user-supplied PNGs were placed in `01_Section_A/raw/screenshots` under names M3T1, M3T11, M3T10, M3T12, M3T23, M3T31. Originals remain there. Byte-identical copies with standard B names are in `../raw/screenshots`; SHA-256 hashes and mapping are in `../../00_Plan_and_References/Capture_Manifest.csv`. Every screenshot shows scope STOP and three traces with 10X menu and 20 V/div. Overview and 10-cycle images show 5 ms/div; local and phase images show 1 ms/div. Physical probe and connection configuration remain as previously confirmed by user, not reverified from PNGs.

| Measurement | Cursor positions | Observed interval | Review |
|---|---:|---:|---|
| CH1 10-cycle period | −19.50 to +8.900 ms | 28.40 ms | Matching CH1 rising-envelope features across 10 cycles |
| CH1 local period | −2.460 to +0.400 ms | 2.860 ms | Consecutive CH1 rising-envelope features |
| CH1 → CH2 | −2.460 to −1.500 ms | 0.960 ms | Matching rising-envelope feature |
| CH2 → CH3 | −1.500 to −0.560 ms | 0.940 ms | Matching rising-envelope feature |
| CH3 → next CH1 | −0.560 to +0.400 ms | 0.960 ms | Matching rising-envelope feature |

The three phase intervals sum to 2.860 ms, exactly the displayed local period. Using that period, phase angles are 120.84°, 118.32°, 120.84° and sum to 360.00°. The 10-cycle average period is 2.840 ms, 0.020 ms (0.70%) shorter than the single local period. This difference may reflect speed fluctuation, cursor placement, or display resolution; the images alone cannot separate them. Use the local period for phase closure and the 10-cycle period for the main frequency estimate.

From the 10-cycle period, electrical frequency is 352.11 Hz. If the configured seven pole pairs are correct, the scope-derived mechanical speed is 3018.1 rpm. This is 5.9 rpm (0.19%) below the 3024-rpm reference and 30.1 rpm (1.01%) above the 2988-rpm mean Pilot UI observation. At 3024 rpm, the conditional prediction is 352.80 Hz and 28.345 ms over 10 cycles; observed frequency differs by −0.69 Hz (−0.19%). These are descriptive discrepancies, not accuracy or uncertainty bounds. Automatic scope Period values around 14 µs reflect PWM and were not used as electrical period.

Trial accepted at displayed image resolution. This is the first of three planned 3000-rpm runs; no repeatability or speed-frequency trend conclusion yet.
