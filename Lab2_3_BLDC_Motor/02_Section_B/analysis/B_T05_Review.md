# B_T05 image review — same-cycle local period pending

User reports scope and motor stopped. Six M4TT PNGs copied with SHA256 verification to standard B_T05 names; originals preserved and manifest updated. All show STOP,250MSa/s,10X,20V/div;overview/period10 at5ms/div,local/phase at1ms/div.

10-cycle CH1 envelope: X1=-17.70ms,X2=3.800ms,delta21.50ms. Matching rising features ten cycles apart; Te2.150ms,fe465.116Hz,n3986.71rpm conditionalp7. This is0.531% below reference4008rpm and0.827% above Pilot window mean3954rpm; readings not synchronized.

Local image:CH1 rise-2.620 to-0.480ms=>2.140ms, valid consecutive features but previous cycle relative to phase chain. Phase12:-0.480 to+0.240ms=>0.720ms;phase23:+0.240 to+0.960ms=>0.720ms;phase31:+0.960 to+1.700ms=>0.740ms. Shared phase endpoints consistent. Phase chain spans2.180ms. Using previous local2.140ms would yield366.73deg, a cross-cycle comparison, not established phase imbalance. Do not normalize or accept same-cycle closure until new local image inspected.

Requested M4TT11_v2.png on existing STOP waveform at1ms/div: X1 onCH1 rise-0.480ms (x~359), X2 nextCH1 rise+1.700ms (x~468), same features as phase-chain endpoints. Positions are guidance; actual waveform features determine values. Keep original previous-cycle measurement. B_T06 not started, since user authorized next trial conditional on current data passing review.

Correction received M4TT11.2.png: X1=-0.480ms,X2=+1.700ms,delta2.180ms,matching CH1 rising envelopes on same cycle as phase chain. Accepted. Phases118.90/118.90/122.20deg,sum360. Local2.180 differs from10cyclemean2.150 by0.030ms(1.40%);cannot separate cursor placement from real cycle variation. Earlierlocal2.140ms remains valid for previouscycle. B_T05 complete.
