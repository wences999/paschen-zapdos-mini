#!/usr/bin/env python3
"""Figure and numbers of the paper, from results/paschen_zapdos.csv (the only data file).

Writes figures/fig_paschen.pdf and values.tex (LaTeX macros used in main.tex).
Both are machine-generated and are NOT under version control.
"""
import csv
import math
import os
from pathlib import Path

import numpy as np
from scipy.optimize import curve_fit

HERE = Path(__file__).resolve().parent
os.environ.setdefault("FIGURAS_DIR", str(HERE / "figures"))
from estilo_figuras import myplot  # noqa: E402

rows = list(csv.DictReader(open(HERE.parent / "results" / "paschen_zapdos.csv")))
pd = np.array([float(r["pd"]) for r in rows])
lo = np.array([float(r["U_minus"]) for r in rows])
hi = np.array([float(r["U_plus"]) for r in rows])
vb = 0.5 * (lo + hi)
gamma = float(rows[0]["gamma"])
LG = math.log(1.0 + 1.0 / gamma)


def paschen(x, A, B):
    """Townsend breakdown law with constant A, B (cm^-1 Torr^-1, V cm^-1 Torr^-1)."""
    return B * x / np.log(A * x / LG)


(A, B), cov = curve_fit(paschen, pd, vb, p0=(12.0, 180.0), sigma=0.5 * (hi - lo), absolute_sigma=True)
dA, dB = np.sqrt(np.diag(cov))
pd_min = math.e * LG / A
v_min = paschen(pd_min, A, B)


@myplot(titulo=False, figsize=(6.4, 4.4), png=False)
def fig_paschen(ax):
    x = np.geomspace(pd_min * 0.75, 7.0, 300)
    ax.plot(x, paschen(x, A, B), color="0.35", lw=1.6,
            label=rf"Townsend fit, $A={A:.1f}$, $B={B:.0f}$")
    ax.errorbar(pd, vb, yerr=0.5 * (hi - lo), fmt="o", ms=7, capsize=4, color="C0",
                label=r"ZAPDOS, $\gamma=%.2f$, $d=1$ cm" % gamma)
    ax.set_xscale("log")
    from matplotlib.ticker import FixedLocator, NullFormatter, ScalarFormatter
    ax.xaxis.set_major_locator(FixedLocator([0.2, 0.3, 0.5, 1, 2, 3, 5]))
    ax.xaxis.set_major_formatter(ScalarFormatter())
    ax.xaxis.set_minor_formatter(NullFormatter())
    ax.set_xlabel(r"$pd$ (Torr cm)")
    ax.set_ylabel(r"$V_b$ (V)")
    ax.legend(frameon=False)


fig_paschen()
macros = {
    "gammaval": f"{gamma:.2f}", "npoints": str(len(pd)),
    "pdlo": f"{pd.min():g}", "pdhi": f"{pd.max():g}",
    "vblo": f"{vb.min():.0f}", "vbhi": f"{vb.max():.0f}",
    "fitA": f"{A:.1f}", "fitdA": f"{dA:.1f}", "fitB": f"{B:.0f}", "fitdB": f"{dB:.0f}",
    "pdmin": f"{pd_min:.2f}", "vmin": f"{v_min:.0f}",
}
(HERE / "values.tex").write_text("".join(f"\\newcommand{{\\{k}}}{{{v}}}\n" for k, v in macros.items()))

table = "".join(f"{p:g} & {a:.0f} & {b:.0f} \\\\\n" for p, a, b in zip(pd, lo, hi))
(HERE / "table.tex").write_text(table)
print(macros)
