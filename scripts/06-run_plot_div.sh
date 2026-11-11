#!/bin/bash
#SBATCH --job-name=TE_landscape
#SBATCH --partition=pibu_el8
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=00:20:00
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.err

set -euo pipefail

WORKDIR=/data/users/epasnin/org_annotation_course
COURSEDIR=/data/courses/genome_annotation_resources/2026
ANNO="$WORKDIR/output/EDTA/assembly.fasta.mod.EDTA.anno"

if command -v apptainer >/dev/null 2>&1; then
    ENGINE=apptainer
elif command -v singularity >/dev/null 2>&1; then
    ENGINE=singularity
else
    echo "ERROR: Neither apptainer nor singularity is available on this compute node." >&2
    exit 1
fi

cd "$ANNO"
mkdir -p plots

"$ENGINE" exec -C \
    --bind "$WORKDIR" \
    --bind "$COURSEDIR" \
    --pwd "$ANNO" \
    "$COURSEDIR/containers/Annotation_analysis_R4.4.sif" \
    Rscript --vanilla "$WORKDIR/scripts/06-plot_div.R"

ls -lh plots/output.pdf
