# A five-point Paschen curve of argon with ZAPDOS

**Paper (always the latest build):**
[paschen_zapdos_mini.pdf](https://github.com/wences999/paschen-zapdos-mini/releases/latest/download/paschen_zapdos_mini.pdf)

Direct-current breakdown of argon between plane-parallel electrodes (d = 1 cm, γ = 0.10) at
pd = 0.3, 0.6, 1, 2 and 5 Torr cm, computed with the one-dimensional ZAPDOS fluid model.

| Folder | Content |
|---|---|
| `simulation/` | ZAPDOS input file, case generator, Slurm batch script, breakdown classifier |
| `results/` | `paschen_zapdos.csv`: breakdown bracket of each case (the only data the paper uses) |
| `paper/` | manuscript (`main.tex`, IOP class) and `make_figures.py` (figure, table and numbers) |

Every push that changes `results/` or `paper/` rebuilds the PDF with GitHub Actions and publishes
it at the link above. Figures, numbers and the PDF are generated, never committed.

Reproduce: `python3 simulation/make_cases.py <run_dir>`, then
`sbatch --array=0-4 --export=ALL,RUN=<run_dir> simulation/batch.sbatch`, then
`python3 simulation/classify.py <run_dir> results/paschen_zapdos.csv`.
