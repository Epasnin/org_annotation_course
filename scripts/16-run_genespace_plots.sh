#!/bin/bash
#SBATCH --job-name=GENESPACE_plots
#SBATCH --partition=pibu_el8
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G
#SBATCH --time=00:30:00
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.err

set -euo pipefail

WORKDIR="$SLURM_SUBMIT_DIR"
COURSEDIR=/data/courses/genome_annotation_resources/2026
R_TMP="$WORKDIR/output/comparisons/Annotation_R_tmp"

case "${1:-pangenome}" in
    pangenome)
        SCRIPT=15-process_pangenome.R
        CONTAINER=Annotation_analysis_R4.4.sif
        ;;
    riparian)
        SCRIPT=17-riparian.R
        CONTAINER=genespace_latest.sif
        ;;
    *)
        echo "Choose pangenome or riparian." >&2
        exit 1
        ;;
esac

mkdir -p "$R_TMP"

apptainer exec --cleanenv \
    --bind /data --bind "$R_TMP":/temp \
    --env TMPDIR=/temp --pwd "$WORKDIR" \
    "$COURSEDIR/containers/$CONTAINER" \
    Rscript "$WORKDIR/scripts/$SCRIPT"