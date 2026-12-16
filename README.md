# A five-point Paschen curve of argon with ZAPDOS

A small, self-contained piece of my doctoral research on direct-current gas breakdown
(Pontificia Universidad Católica del Perú and University of Milano-Bicocca).

It computes the breakdown voltage of argon between plane-parallel electrodes 1 cm apart at five
values of the pressure–gap product, *pd* = 0.3, 0.6, 1, 2 and 5 Torr cm, and summarises them in a
short note.

The simulations use [ZAPDOS](https://github.com/shannon-lab/zapdos), an open-source plasma fluid
code built on the [MOOSE](https://mooseframework.inl.gov) framework: one-dimensional drift–diffusion
of electrons and Ar⁺ ions, an electron energy equation and Poisson's equation, with coefficients
from BOLSIG+. The applied voltage is raised in 10 V steps until a self-sustained discharge appears.

![Paschen curve of argon computed with ZAPDOS](docs/simulation.png)

The breakdown voltage has its minimum, about 165 V, near *pd* = 0.6 Torr cm and rises on both sides.

**Paper (PDF):** [paschen_zapdos_mini.pdf](https://github.com/wences999/paschen-zapdos-mini/releases/download/v1.0/paschen_zapdos_mini.pdf)

| Folder | Content |
|---|---|
| `simulation/` | ZAPDOS input file and the scripts that generate, run and classify the five cases |
| `results/` | breakdown voltage of each case |
| `paper/` | LaTeX manuscript and figure script |
