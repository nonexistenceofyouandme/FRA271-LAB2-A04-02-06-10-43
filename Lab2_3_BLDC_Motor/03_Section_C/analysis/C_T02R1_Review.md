# C_T02R1 screenshot review

User confirms scope and motor stopped and CCW viewed from shaft end. RTT set belongs to redo; C_T02 excluded. Original PNGs and standardized copies retained with SHA256 manifest.

|Measurement|X1 ms|X2 ms|Delta ms|Angle using local T|
|---|---:|---:|---:|---:|
|10 CH1 cycles|-28.600|14.800|43.400|—|
|Local CH1 period|-2.500|1.800|4.300|360°|
|CH1 to CH3|-2.500|-1.080|1.420|118.88°|
|CH3 to CH2|-1.080|0.380|1.460|122.23°|
|CH2 to next CH1|0.380|1.800|1.420|118.88°|

All six required PNGs inspected. Cursors follow rising envelope edges (not individual PWM edges); shared phase endpoints match. Phase chain totals4.300ms and360°. Closure is a consistency check with shared endpoints, not independent proof of exact120° spacing. Extra RTT12/RTT31 are not used.

Ten-cycle mean T=4.340ms, fe=230.4147Hz, |n|=60fe/7=1974.98rpm conditional on7 pole pairs. Local T is0.92% smaller; retain both, use local denominator for phase angles. At reference magnitude2004rpm, predicted fe233.8Hz; observed ten-cycle fe is1.45% lower. Pilot late-window mean-1974rpm agrees in magnitude to0.98rpm, but readings are sparse controller estimates and not scope-synchronized or independent tachometry. Do not infer sub-rpm accuracy. Cursor placement, rounded readouts and within-capture speed changes limit precision; no calibrated uncertainty available.

Observed reverse order1→3→2 supports approved direction hypothesis relative to CW baseline1→2→3. Three-repeat summary awaits C_T03.
