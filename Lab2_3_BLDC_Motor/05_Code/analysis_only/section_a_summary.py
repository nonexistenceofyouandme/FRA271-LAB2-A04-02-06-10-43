"""Summarize reviewed Section A oscilloscope cursor readings (no hardware access).

Input: the six reviewed time differences per trial below, in milliseconds.
Output: a CSV table and two 400-DPI report figures under Section A.
The input values are transcribed from retained, hashed scope screenshots;
this script never controls the motor or reads COM ports.
"""
from pathlib import Path
import csv
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "01_Section_A"
P = 7  # configured pole pairs, not independently measured
TRIALS = [
    # id, 10-cycle interval, local interval, 1->2, 2->3, 3->1; all ms
    ("A_T01R1", 42.90, 4.300, 1.440, 1.460, 1.420),
    ("A_T02",   42.80, 4.280, 1.420, 1.440, 1.420),
    ("A_T03",   42.70, 4.280, 1.400, 1.440, 1.420),
]

def main():
    ids = [r[0] for r in TRIALS]
    ten = np.array([r[1] for r in TRIALS], float)
    local = np.array([r[2] for r in TRIALS], float)
    delays = np.array([r[3:] for r in TRIALS], float)
    period = ten / 10
    freq = 1000 / period
    rpm = 60 * freq / P
    angles = 360 * delays / period[:, None]
    closure = angles.sum(axis=1)

    with (OUT / "analysis" / "Section_A_Reviewed_Trials.csv").open("w", newline="", encoding="utf-8-sig") as f:
        w = csv.writer(f)
        w.writerow(["trial", "ten_cycles_ms", "mean_period_ms", "local_period_ms",
                    "frequency_Hz", "speed_rpm_assuming_7_pairs", "phase12_ms",
                    "phase23_ms", "phase31_ms", "phase12_deg", "phase23_deg",
                    "phase31_deg", "angle_sum_deg"])
        for i, r in enumerate(TRIALS):
            w.writerow([ids[i], ten[i], period[i], local[i], freq[i], rpm[i],
                        *delays[i], *angles[i], closure[i]])

    plt.rcParams.update({"font.size": 14, "axes.labelsize": 14,
                         "axes.titlesize": 15, "legend.fontsize": 11})
    x = np.arange(1, 4)
    fig, ax = plt.subplots(2, 1, figsize=(8, 8), sharex=True, constrained_layout=True)
    ax[0].plot(x, period, "o-", lw=2.5, ms=8, color="#145da0", label="10-cycle mean")
    ax[0].plot(x, local, "s--", lw=2, ms=7, color="#b05d00", label="Local cycle")
    ax[0].axhline(60 / (P * 2000) * 1000, color="0.35", ls=":", lw=2,
                  label="Prediction at 2000 rpm")
    ax[0].set(ylabel="Electrical period (ms)", title="Period and derived speed across independent runs")
    ax[0].grid(True, alpha=.3)
    ax[0].legend(loc="best")
    ax[1].plot(x, rpm, "o-", lw=2.5, ms=8, color="#146b65",
               label="From 10-cycle period; p = 7")
    ax[1].axhline(2000, color="0.35", ls=":", lw=2, label="Nominal command")
    ax[1].set(xlabel="Run", ylabel="Derived speed (rpm)", xticks=x,
              xticklabels=ids)
    ax[1].grid(True, alpha=.3)
    ax[1].legend(loc="best")
    fig.savefig(OUT / "figures" / "A_period_speed.png", dpi=400)
    plt.close(fig)

    fig, ax = plt.subplots(figsize=(9, 5.5), constrained_layout=True)
    colors = ["#d48b00", "#008b9b", "#a042a5"]  # phase-pair consistent colors
    markers = ["o", "s", "^"]
    labels = ["CH1 to CH2", "CH2 to CH3", "CH3 to next CH1"]
    for j in range(3):
        ax.plot(x, angles[:, j], marker=markers[j], color=colors[j],
                lw=2.5, ms=8, label=labels[j])
    ax.axhline(120, color="0.35", ls=":", lw=2, label="Ideal 120°")
    ax.set(xlabel="Run", ylabel="Phase lag (electrical degrees)",
           title="Phase timing from frozen scope captures", xticks=x,
           xticklabels=ids)
    ax.grid(True, alpha=.3)
    ax.legend(loc="best")
    fig.savefig(OUT / "figures" / "A_phase_lag.png", dpi=400)
    plt.close(fig)

    print("period mean/SD (ms):", period.mean(), period.std(ddof=1))
    print("speed mean/SD (rpm):", rpm.mean(), rpm.std(ddof=1))
    print("phase mean/SD (deg):", angles.mean(axis=0), angles.std(axis=0, ddof=1))

if __name__ == "__main__":
    main()
