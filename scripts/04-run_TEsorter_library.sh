#!/bin/bash
#SBATCH --job-name=TE_divergence
#SBATCH --partition=pibu_el8
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G
#SBATCH --time=01:00:00
#SBATCH --output=/data/users/epasnin/org_annotation_course/logs/%x_%j.out
#SBATCH --error=/data/users/epasnin/org_annotation_course/logs/%x_%j.err

set -euo pipefail

WORKDIR=/data/users/epasnin/org_annotation_course
COURSEDIR=/data/courses/genome_annotation_resources/2026

GENOME=assembly.fasta
ANNOTATION="$WORKDIR/output/EDTA/$GENOME.mod.EDTA.anno"
CONTAINER="$COURSEDIR/containers/Annotation_analysis_R4.4.sif"

unset SINGULARITY_BIND SINGULARITY_BINDPATH
unset APPTAINER_BIND APPTAINER_BINDPATH
unset SINGULARITY_TMPDIR APPTAINER_TMPDIR

if command -v apptainer >/dev/null 2>&1; then
    ENGINE=apptainer
elif command -v singularity >/dev/null 2>&1; then
    ENGINE=singularity
else
    echo "ERROR: Neither apptainer nor singularity is available."
    exit 1
fi

cd "$ANNOTATION"

INPUT="$GENOME.mod.EDTA.RM.out"
FILTERED="$GENOME.mod.EDTA.RM.nonzero.out"

test -s "$INPUT" || {
    echo "ERROR: Missing or empty RepeatMasker output: $ANNOTATION/$INPUT"
    exit 1
}

echo "Removing matches with 0% divergence"

# Preserve header lines and filter the numeric alignment records.
awk '
    $1 ~ /^[0-9]+$/ {
        if (($2 + 0) != 0) print
        next
    }
    { print }
' "$INPUT" > "$FILTERED"

echo "Generating divergence tables"

"$ENGINE" exec -C \
    --bind "$WORKDIR" \
    --bind "$COURSEDIR" \
    --pwd "$ANNOTATION" \
    "$CONTAINER" \
    perl "$COURSEDIR/scripts/05-parseRM.pl" \
    -i "$FILTERED" \
    -l 50,1 \
    -v

echo "Generated tables:"
ls -lh "$FILTERED".landscape.*.tab

echo "Divergence parsing completed"