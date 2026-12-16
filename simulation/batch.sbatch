#!/bin/bash
# One array task per case:  sbatch --array=0-4 --export=RUN=<run_dir> batch.sbatch
#SBATCH --job-name=paschen_mini
#SBATCH --cpus-per-task=1
#SBATCH --mem=800M
#SBATCH --nodelist=glowing
#SBATCH --output=%x_%A_%a.out
ID=$(sed -n "$((SLURM_ARRAY_TASK_ID+1))p" "$RUN/cases.txt")
cd "$RUN/cases/$ID" || exit 2
CK=circuit1d_threegaps_checkpoint_cp
REC=""; ls "$CK"/*-restart-*.rd >/dev/null 2>&1 && REC=--recover   # resume after a requeue
./cmd.sh $REC >> run.log 2>&1
