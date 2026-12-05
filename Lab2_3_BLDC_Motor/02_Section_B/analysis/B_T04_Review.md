# First nominal4000rpm trial, B_T04

User reports scope and motor stopped. All six M4T PNGs inspected, accepted at image resolution, original files preserved, standard-name copies SHA256 verified and mapped in Capture_Manifest.csv. STOP,250MSa/s,10X,20V/div shown;overview and period10 use5ms/div;local/phase use1ms/div.

CH1 matching rising envelopes across10 cycles: X1=-24.20ms,X2=-2.600ms=>21.60ms. Local consecutive CH1 edges:-2.600 to-0.440ms=>2.160ms, consistent with10-cycle mean. Phase12:-2.600 to-1.880ms=>0.720ms;phase23:-1.880 to-1.180ms=>0.700ms;phase31:-1.180 to-0.440ms=>0.740ms. Shared endpoints agree across images. Phase angles usinglocalT:120.00,116.67,123.33deg,sum360deg. Correct closure does not remove cursor uncertainty;20us corresponds3.33deg at this period, so small imbalance cannot be established from these PNGs.

fe=1000/2.160=462.963Hz;n=60fe/7=3968.25rpm conditionalp7. Actual reference4008rpm predicts467.6Hz;observed frequency0.992% lower. Pilot final-window mean3972rpm differs from scope-derived speed by only3.75rpm(0.094%), but observations are not time-synchronized and do not establish accuracy. All ramp/fluctuation evidence retained in raw/B_T04_pilot_observations.json. One of three4000rpm repeats complete. No automatic scope PWM Period values used.
