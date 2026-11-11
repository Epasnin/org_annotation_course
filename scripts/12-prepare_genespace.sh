#!/bin/bash
set -euo pipefail

if [[ $# -ne 3 ]]; then
    echo "Usage: bash $0 ACCESSION1 ACCESSION2 ACCESSION3" >&2
    exit 1
fi

COURSEDIR=/data/courses/genome_annotation_resources/2026
WORKDIR=/data/users/epasnin/org_annotation_course
FINALDIR="$WORKDIR/output/MAKER/final"
GS="$WORKDIR/output/comparisons/GENESPACE"
REF="$COURSEDIR/data/Lian_et_al/GENESPACE"
FOCAL=Istisu_1

for accession in "$@"; do
    if [[ "$accession" == "$FOCAL" || "$accession" == TAIR10 ||
          "$accession" == *-* || "$accession" == */* ]]; then
        echo "Choose a different prepared accession: $accession" >&2
        exit 1
    fi
    test -s "$REF/bed/$accession.bed"
    test -s "$REF/peptide/$accession.fa"
done
if [[ "$1" == "$2" || "$1" == "$3" || "$2" == "$3" ]]; then
    echo "Choose three distinct accessions." >&2
    exit 1
fi

mkdir -p "$GS"/{bed,peptide,tmp}

python3 - "$FINALDIR" "$GS" "$FOCAL" <<'PY'
from pathlib import Path
import sys

finaldir, gs = map(Path, sys.argv[1:3])
focal = sys.argv[3]
genes = {}
parents = {}

with (finaldir / "filtered.genes.renamed.gff3").open() as gff:
    for line in gff:
        if line.startswith("#"):
            continue
        fields = line.rstrip("\n").split("\t")
        if len(fields) != 9 or fields[2] not in {"gene", "mRNA"}:
            continue
        attrs = dict(a.split("=", 1) for a in fields[8].split(";") if "=" in a)
        if fields[2] == "gene":
            gene = attrs["ID"]
            if gene in genes:
                raise SystemExit(f"Duplicate gene ID: {gene}")
            genes[gene] = (fields[0], str(int(fields[3]) - 1), fields[4])
        else:
            parents[attrs["ID"]] = attrs["Parent"]

source = finaldir / "assembly.all.maker.proteins.fasta.renamed.longest.fasta"
proteins = {}
for record in source.read_text().split(">")[1:]:
    header, *sequence = record.splitlines()
    gene = parents[header.split()[0]]
    if gene in proteins:
        raise SystemExit(f"More than one longest protein for {gene}")
    proteins[gene] = "\n".join(sequence)

if not genes or genes.keys() != proteins.keys():
    raise SystemExit(
        f"BED-only genes: {len(genes.keys() - proteins.keys())}; "
        f"FASTA-only genes: {len(proteins.keys() - genes.keys())}"
    )

with (gs / "bed" / f"{focal}.bed").open("w") as bed, \
     (gs / "peptide" / f"{focal}.fa").open("w") as fasta:
    for gene, coordinates in genes.items():
        bed.write("\t".join((*coordinates, gene)) + "\n")
        fasta.write(f">{gene}\n{proteins[gene]}\n")
PY

cp "$COURSEDIR/data/TAIR10.bed" "$GS/bed/"
cp "$COURSEDIR/data/TAIR10.fa" "$GS/peptide/"

for accession in "$@"; do
    cp "$REF/bed/$accession.bed" "$GS/bed/"
    cp "$REF/peptide/$accession.fa" "$GS/peptide/"
done

for accession in "$FOCAL" TAIR10 "$@"; do
    cut -f4 "$GS/bed/$accession.bed" | LC_ALL=C sort > "$GS/tmp/bed.ids"
    awk '/^>/ {print substr($1, 2)}' "$GS/peptide/$accession.fa" |
        LC_ALL=C sort > "$GS/tmp/fasta.ids"

    if [[ ! -s "$GS/tmp/bed.ids" ]] ||
       grep -qx '' "$GS/tmp/bed.ids" ||
       [[ -n "$(uniq -d "$GS/tmp/bed.ids")" ]] ||
       ! cmp -s "$GS/tmp/bed.ids" "$GS/tmp/fasta.ids"; then
        echo "Missing, duplicate, or mismatched IDs for $accession" >&2
        exit 1
    fi

    echo "$accession: $(wc -l < "$GS/tmp/bed.ids") matching gene IDs"
done