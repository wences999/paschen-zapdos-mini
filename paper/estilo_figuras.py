"""Consistent figure style for all papers/reports (user's format, 2026-12-13).

Usage:
    from estilo_figuras import myplot, ESTILO

    @myplot                       # -> figuras/<function name>.pdf (+ .png)
    def paschen_curve(ax, pd, vb):
        ax.plot(pd, vb, label=r"$V_b$")
        ax.set_xlabel(r"$pd$ (Torr cm)"); ax.set_ylabel(r"$V_b$ (V)")
        ax.legend()
        return ax.figure

    fig = paschen_curve(pd, vb)

For multi-panel figures:  with plt.rc_context(ESTILO): fig, axs = plt.subplots(...)
then call aplicar_ejes(ax) on each axis and guardar(fig, "name").

Paper target: Journal of Physics D: Applied Physics (IOP). Titles are kept for
reports/notebooks; for the paper pass titulo=False so the caption carries it.
"""
import os
from functools import wraps

import matplotlib.pyplot as plt

ESTILO = {
    "font.size": 12,
    "font.family": "serif",
    "mathtext.fontset": "dejavuserif",   # math in serif too (default was sans)
    "axes.titlesize": 16,
    "axes.labelsize": 14,
    "axes.linewidth": 1.2,
    "xtick.labelsize": 12,
    "ytick.labelsize": 12,
    "xtick.direction": "in",
    "ytick.direction": "in",
    "legend.fontsize": 12,
    "lines.linewidth": 2,
    "pdf.fonttype": 42,                  # embedded TrueType: editable, accepted by IOP
    "savefig.dpi": 300,
}

CARPETA = os.environ.get("FIGURAS_DIR", "figuras")


def aplicar_ejes(ax):
    ax.minorticks_on()
    ax.tick_params(which="both", top=True, right=True)
    ax.grid(True, linestyle="--", alpha=0.3)


def guardar(fig, nombre, carpeta=None, png=True):
    carpeta = carpeta or CARPETA
    os.makedirs(carpeta, exist_ok=True)
    ruta = os.path.join(carpeta, nombre + ".pdf")
    fig.savefig(ruta, format="pdf", bbox_inches="tight")
    if png:
        fig.savefig(os.path.join(carpeta, nombre + ".png"), bbox_inches="tight")
    print(f"Figure saved as: {ruta}")
    return ruta


def myplot(function=None, *, figsize=(8, 5), titulo=True, carpeta=None, png=True):
    """Decorator: the plotting function receives `ax` first and may return the figure (or nothing)."""
    def deco(func):
        @wraps(func)
        def wrapper(*args, **kwargs):
            with plt.rc_context(ESTILO):
                fig, ax = plt.subplots(figsize=figsize, dpi=120)
                aplicar_ejes(ax)
                out = func(ax, *args, **kwargs)
                fig = out if isinstance(out, plt.Figure) else fig
                if not titulo:
                    for a in fig.axes:
                        a.set_title("")
                fig.tight_layout()
                guardar(fig, func.__name__, carpeta, png)
                return fig
        return wrapper
    return deco(function) if callable(function) else deco
