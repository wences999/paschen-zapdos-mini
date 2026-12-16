#!/usr/bin/env python3
"""Bracket the breakdown voltage of each case from the ZAPDOS CSV journal.

A plateau counts as a discharge when, over its last 20 %, the cathode conduction current is
>= 1 uA and the ionization source integrated over the gap is >= 1e3 times the background source.
Vb lies in (U_minus, U_plus]: last plateau without discharge, first plateau with discharge.

Usage:  python3 classify.py <run_dir> <output.csv>
"""
import csv
import json
import sys
from pathlib import Path

import numpy as np


def read_journal(path):
    rows, header = [], None
    with open(path) as f:
        for line in f:
            if line.startswith("time"):
                header = line.strip().split(",")
                continue
            try:
                rows.append([float(x) for x in line.split(",")])
            except ValueError:
                continue
    data = np.array([r for r in rows if len(r) == len(header)])
    # a restart can repeat times: keep the last value written for each time
    _, keep = np.unique(data[::-1, 0], return_index=True)
    return header, data[::-1][keep]


def classify(cdir):
    c = json.loads((cdir / "case.json").read_text())
    p = c["params"]
    header, r = read_journal(cdir / "circuit1d_threegaps_csv_journal.csv")
    ix = header.index
    t = [float(x) for x in p["src_t"].strip("'").split()]
    u = [float(x) for x in p["src_U"].strip("'").split()]
    s_bg = float(p["S_bg"]) * float(p["L"])
    t_last = r[-1, 0]
    plateaus = []
    for k in range(1, len(t) - 1, 2):
        a, b = t[k], t[k + 1]
        if b - a < 1e-4 or b > c["t_bg_off"] + 1e-12 or b > t_last + 1e-12:
            continue
        w = r[(r[:, 0] >= b - 0.2 * (b - a)) & (r[:, 0] <= b)]
        current = float(np.abs(w[:, ix("I_out_cathode_cond_A")]).mean())
        source = float(w[:, ix("S_iz_per_area")].mean())
        plateaus.append((u[k], current, current >= 1e-6 and source >= 1e3 * s_bg))
    off = [U for U, _, d in plateaus if not d]
    on = [U for U, _, d in plateaus if d]
    return dict(pd=c["pd"], d_cm=c["d_cm"], gamma=c["gamma"],
                U_minus=off[-1] if off else None, U_plus=on[0] if on else None,
                finished=bool(t_last >= c["t_end"] - 1e-9))


def main():
    run = Path(sys.argv[1])
    out = []
    for cid in (run / "cases.txt").read_text().split():
        res = classify(run / "cases" / cid)
        print(cid, res)
        out.append(res)
    with open(sys.argv[2], "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(out[0]))
        w.writeheader()
        w.writerows(out)


if __name__ == "__main__":
    main()
