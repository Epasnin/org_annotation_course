#!/bin/bash
#SBATCH --job-name=GENESPACE
#SBATCH --partition=pibu_el8
#SBATCH --cpus-per-task=20
#SBATCH --mem=64G
#SBATCH --time=02:00:00
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.err

set -euo pipefail

WORKDIR="$SLURM_SUBMIT_DIR"
COURSEDIR=/data/courses/genome_annotation_resources/2026
GS="$WORKDIR/output/comparisons/GENESPACE"
R_TMP="$WORKDIR/output/comparisons/GENESPACE_R_tmp"

mkdir -p "$R_TMP"

apptainer exec --cleanenv \
    --bind /data --bind "$R_TMP":/temp \
    --env TMPDIR=/temp --pwd "$WORKDIR" \
    "$COURSEDIR/containers/genespace_latest.sif" \
    Rscript "$WORKDIR/scripts/13-genespace.R" "$GS"