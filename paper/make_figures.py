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

HERE = Path(__file__).resolve().parent
os.environ.setdefault("FIGURAS_DIR", str(HERE / "figures"))
from estilo_figuras import myplot  # noqa: E402

rows = list(csv.DictReader(open(HERE.parent / "results" / "paschen_zapdos.csv")))
pd = np.array([float(r["pd"]) for r in rows])
lo = np.array([float(r["U_minus"]) for r in rows])
hi = np.array([float(r["U_plus"]) for r in rows])
vb = 0.5 * (lo + hi)
gamma = float(rows[0]["gamma"])


@myplot(titulo=False, figsize=(6.4, 4.4), png=True)
def fig_paschen(ax):
    ax.errorbar(pd, vb, yerr=0.5 * (hi - lo), fmt="o-", ms=8, capsize=4, color="C0", lw=1.2,
                label=r"ZAPDOS, argon, $\gamma=%.2f$, $d=1$ cm" % gamma)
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
    "pdvmin": f"{pd[np.argmin(vb)]:g}",
    "vbleft": f"{vb[0]:.0f}",
    "pdratio": f"{pd[-1] / pd[np.argmin(vb)]:.1f}",
    "vbratio": f"{vb[-1] / vb.min():.1f}",
}
(HERE / "values.tex").write_text("".join(f"\\newcommand{{\\{k}}}{{{v}}}\n" for k, v in macros.items()))

table = "".join(f"{p:g} & {a:.0f} & {b:.0f} \\\\\n" for p, a, b in zip(pd, lo, hi))
(HERE / "table.tex").write_text(table)
print(macros)
