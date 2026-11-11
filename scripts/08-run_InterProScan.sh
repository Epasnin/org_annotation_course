#!/bin/bash
#SBATCH --job-name=InerProScan_annotation
#SBATCH --partition=pibu_el8
#SBATCH --cpus-per-task=8
#SBATCH --mem=16G
#SBATCH --time=02:00:00
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=emma.pasnin@students.unibe.ch
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.err

COURSEDIR=/data/courses/genome_annotation_resources/2026
WORKDIR="$SLURM_SUBMIT_DIR"
FINALDIR="$WORKDIR/output/MAKER/final"
PROTEIN_FASTA="$FINALDIR/assembly.all.maker.proteins.fasta.renamed.fasta"
INTERPROSCAN_SIF="$COURSEDIR/containers/InterProScan_5.70.sif"

apptainer exec --cleanenv --pwd "$FINALDIR" \
--bind $COURSEDIR/data/interproscan-5.70-102.0/data:/opt/interproscan/data \
--bind "$COURSEDIR" --bind "$WORKDIR" \
--bind "$FINALDIR/tmp":/temp \
"$INTERPROSCAN_SIF" \
/opt/interproscan/interproscan.sh \
-appl pfam --disable-precalc -f TSV \
--goterms --iprlookup --seqtype p \
-i ${PROTEIN_FASTA} -o output.iprscan