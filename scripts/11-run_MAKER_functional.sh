#!/bin/bash
#SBATCH --job-name=MAKER_functional
#SBATCH --partition=pibu_el8
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=00:30:00
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.err

set -euo pipefail

COURSEDIR=/data/courses/genome_annotation_resources/2026
WORKDIR="$SLURM_SUBMIT_DIR"
FINALDIR="$WORKDIR/output/MAKER/final"
OUTDIR="$WORKDIR/output/comparisons"

PROTEINS="$FINALDIR/assembly.all.maker.proteins.fasta.renamed.filtered.fasta"
GENES="$FINALDIR/filtered.genes.renamed.gff3"
UNIPROT="$COURSEDIR/data/uniprot_viridiplantae_reviewed.fa"
BESTHITS="$OUTDIR/blastp_uniprot.besthits.maker.tsv"
MAKER_SIF=/data/courses/genome_annotation_resources/2026/containers/MAKER_3.01.03.sif

for file in "$PROTEINS" "$GENES" "$UNIPROT" "$BESTHITS" "$MAKER_SIF"; do
    if [[ ! -r "$file" || ! -s "$file" ]]; then
        echo "Missing, empty, or unreadable input: $file" >&2
        exit 1
    fi
done

mkdir -p "$OUTDIR/tmp"
cd "$OUTDIR"

maker_exec=(apptainer exec --cleanenv --env TMPDIR=/tmp
    --bind /data --bind "$OUTDIR/tmp":/tmp
    --pwd "$OUTDIR" "$MAKER_SIF")

"${maker_exec[@]}" maker_functional_fasta "$UNIPROT" "$BESTHITS" "$PROTEINS" \
    > maker_proteins.filtered.Uniprot.fasta.tmp

"${maker_exec[@]}" perl -e '
    my $script = shift @ARGV;
    open my $fh, "<", $script or die "Cannot read $script: $!\n";
    my $code = do { local $/; <$fh> };
    close $fh;

    my $old = q{if ($blast->{$id}{note})};
    my $new = q{if (ref($blast->{$id}) eq "HASH" && $blast->{$id}{note})};

    my $changes = ($code =~ s/\Q$old\E/$new/g);
    die "Expected exactly one matching line in $script\n"
        unless $changes == 1;

    $0 = $script;
    eval $code;
    die $@ if $@;
' /usr/local/bin/maker_functional_gff "$UNIPROT" "$BESTHITS" "$GENES" \
    > filtered.genes.Uniprot.gff3.tmp

test -s maker_proteins.filtered.Uniprot.fasta.tmp
test -s filtered.genes.Uniprot.gff3.tmp
mv maker_proteins.filtered.Uniprot.fasta.tmp maker_proteins.filtered.Uniprot.fasta
mv filtered.genes.Uniprot.gff3.tmp filtered.genes.Uniprot.gff3