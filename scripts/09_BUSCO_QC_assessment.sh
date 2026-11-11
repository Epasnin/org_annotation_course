#!/bin/bash
#SBATCH --job-name=MAKER_BUSCO
#SBATCH --partition=pibu_el8
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G
#SBATCH --time=03:00:00
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.err

set -euo pipefail

cd "$SLURM_SUBMIT_DIR/output/MAKER/final"

# Use the GFF3 Parent field to group transcript IDs by gene.
python3 - <<'PY'
from pathlib import Path

gene_for_transcript = {}

with Path("filtered.genes.renamed.gff3").open() as gff:
    for line in gff:
        if line.startswith("#"):
            continue
        fields = line.rstrip("\n").split("\t")
        if len(fields) != 9 or fields[2] != "mRNA":
            continue
        attrs = dict(item.split("=", 1) for item in fields[8].split(";") if "=" in item)
        gene_for_transcript[attrs["ID"]] = attrs["Parent"]

if not gene_for_transcript:
    raise SystemExit("No mRNA records found in filtered.genes.renamed.gff3.")

for kind in ("proteins", "transcripts"):
    stem = f"assembly.all.maker.{kind}.fasta.renamed"
    source = Path(f"{stem}.filtered.fasta")
    output = Path(f"{stem}.longest.fasta")
    longest = {}

    for record in source.read_text().split(">")[1:]:
        header, *sequence_lines = record.splitlines()
        transcript_id = header.split()[0]
        gene_id = gene_for_transcript[transcript_id]
        length = sum(len(line.strip()) for line in sequence_lines)

        if gene_id not in longest or length > longest[gene_id][0]:
            longest[gene_id] = (length, record)

    missing = set(gene_for_transcript.values()) - longest.keys()
    if missing:
        raise SystemExit(f"{source}: {len(missing)} genes have no matching sequence.")

    with output.open("w") as fasta:
        for _, record in longest.values():
            fasta.write(f">{record.rstrip()}\n")

    print(f"{output}: {len(longest)} sequences")
PY

module load BUSCO/5.4.2-foss-2021a
export PYTHONNOUSERSITE=1

lineage=(-l brassicales_odb10)
# To use your local dataset, replace the line above with:
# lineage=(-l /absolute/path/to/brassicales_odb10 --offline)

busco -i assembly.all.maker.proteins.fasta.renamed.longest.fasta \
    "${lineage[@]}" -o busco_proteins -m proteins \
    -c "$SLURM_CPUS_PER_TASK"

busco -i assembly.all.maker.transcripts.fasta.renamed.longest.fasta \
    "${lineage[@]}" -o busco_transcripts -m transcriptome \
    -c "$SLURM_CPUS_PER_TASK"