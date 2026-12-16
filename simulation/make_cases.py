#!/usr/bin/env python3
"""Generate the five Paschen cases (argon, d = 1 cm, gamma = 0.10) for the original ZAPDOS build.

Each case applies a voltage staircase (10 V steps, 0.5 ms per plateau) to the gap through the
ballast resistor; the breakdown voltage is bracketed by the last plateau without discharge and
the first plateau with discharge (criterion in classify.py).

Usage (on the cluster):  python3 make_cases.py <run_dir>
Writes <run_dir>/cases/<id>/{cmd.sh, case.json, circuit1d_threegaps.i} and <run_dir>/cases.txt
"""
import json
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
TORR = 133.322368            # Pa
GAMMA = 0.10                 # effective secondary-electron yield
ZAPDOS = "/home/guillermo-plasma/laboratorio_de_plasma/glow-2D-lab/external/zapdos/zapdos-opt"
CONDA = "/home/guillermo-plasma/miniforge3/bin/conda"

# pd (Torr cm) -> voltage staircase (V). Windows chosen wide enough to contain breakdown.
CASES = {
    0.3: list(range(160, 231, 10)),
    0.6: list(range(140, 201, 10)),
    1.0: list(range(150, 211, 10)),
    2.0: list(range(180, 241, 10)),
    5.0: list(range(250, 331, 10)),
}


def staircase(levels, ramp=2.5e6, plateau=500e-6, step=2e-6):
    """Piecewise-linear source: ramp to the first level, then 10 V steps; background off after."""
    t, u = [0.0], [0.0]
    tc = levels[0] / ramp
    t.append(tc); u.append(levels[0])
    tc += plateau; t.append(tc); u.append(levels[0])
    for lv in levels[1:]:
        tc += step; t.append(tc); u.append(lv)
        tc += plateau; t.append(tc); u.append(lv)
    t_bg_off = tc + 1.0e-3
    t_end = t_bg_off + 0.3e-3
    t.append(t_end); u.append(levels[-1])
    return t, u, t_bg_off, t_end


def main():
    run = Path(sys.argv[1]).resolve()
    base = json.loads((HERE / "base_params.json").read_text())
    ids = []
    for pd, levels in CASES.items():
        cid = f"Ar_g010_d1_pd{pd:g}"
        cdir = run / "cases" / cid
        cdir.mkdir(parents=True, exist_ok=False)
        shutil.copy2(HERE / "circuit1d_threegaps.i", cdir)
        t, u, t_bg_off, t_end = staircase(levels)
        p = dict(base)
        p.update(p_gas=repr(pd * TORR / 1.0), gamma=str(GAMMA),
                 t_bg_off=f"{t_bg_off:.8f}", t_end=f"{t_end:.8f}",
                 src_t="'" + " ".join(f"{x:.9f}" for x in t) + "'",
                 src_U="'" + " ".join(f"{x:.1f}" for x in u) + "'",
                 src_Uneg="'" + " ".join(f"{-x:.1f}" for x in u) + "'")
        args = " \\\n  ".join(f"{k}={v}" for k, v in p.items())
        (cdir / "cmd.sh").write_text(
            f"#!/bin/bash\n# {cid}: argon, original ZAPDOS, gamma = {GAMMA}\n"
            'cd "$(dirname "$0")"\nexport HWLOC_COMPONENTS=-gl; unset DISPLAY\n'
            f"exec {CONDA} run --no-capture-output -n zapdos mpiexec -n 1 -bind-to none "
            f'{ZAPDOS} -i circuit1d_threegaps.i "$@" \\\n  {args}\n')
        (cdir / "cmd.sh").chmod(0o755)
        (cdir / "case.json").write_text(json.dumps(dict(
            id=cid, gas="Ar", pd=pd, d_cm=1.0, gamma=GAMMA, levels_V=levels,
            t_bg_off=t_bg_off, t_end=t_end, params=p), indent=1))
        ids.append(cid)
        print(f"{cid}: {levels[0]}..{levels[-1]} V ({len(levels)} plateaus), t_end = {t_end * 1e3:.2f} ms")
    (run / "cases.txt").write_text("\n".join(ids) + "\n")


if __name__ == "__main__":
    main()
