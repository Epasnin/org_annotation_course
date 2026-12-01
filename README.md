# Genome Annotation of *Arabidopsis thaliana* Istisu-1

**Author:** Emma Pasnin  
**Accession:** Istisu-1 (10012)  
**Origin:** Istisu, Azerbaijan  
**Genetic lineage:** European

## Project overview

This project focuses on the structural and functional genome annotation 
of the *Arabidopsis thaliana* accession Istisu-1 using a de novo genome 
assembly generated with Flye, generated during Genome and Transcriptome Assembly 473637-HS2026-0. 
The workflow includes transposable element annotation, gene prediction, annotation quality assessment, 
functional annotation and comparative genomics.

## Analysis workflow

### 1. TE Annotation and Classification — EDTA and TEsorter

- **01-run_EDTA.sh**: Identification and annotation of transposable elements.
- **02-run_TEsorter_full_length_LTRs.sh**: Classification of full-length LTR retrotransposons.
- **03-full_length_LTRs_identity_copy.R**: Visualisation of LTR sequence identity distributions.
- **04-run_TEsorter_library.sh**: Classification of Copia and Gypsy sequences in the EDTA TE library.
- **05-run_TE_divergence.sh**: Calculation of TE divergence distributions.
- **06-plot_div.R**: Visualisation of the TE divergence landscape.
- **06-run_plot_div.sh**: Execution of the R plotting script on the cluster.

### 2. Structural Annotation and Quality Assessment — MAKER and BUSCO

- **07-run_maker.sh**: Prediction of gene structures using transcript evidence, protein homology and ab initio gene predictions.
- **09_BUSCO_QC_assessment.sh**: Assessment of protein and transcript annotation completeness using the brassicales_odb10 lineage dataset.

Annotation Edit Distance (AED) was used to assess agreement between 
predicted gene models and supporting evidence. Gene structure statistics 
were obtained using AGAT.

### 3. Functional Annotation — InterProScan and BLASTP

- **08-run_InterProScan.sh**: Identification of conserved protein domains and families using Pfam.
- **10-run_blastp.sh**: Comparison of predicted proteins against UniProt and TAIR10 reference proteins.
- **11-run_MAKER_functional.sh**: Integration of UniProt-based functional descriptions into protein FASTA and GFF3 annotation files.

### 4. Comparative Genomics — OrthoFinder and GENESPACE

The comparative analyses included five *Arabidopsis thaliana* genomes:
Istisu-1, Altai-5, Etna-2, Ice-1 and the TAIR10 reference genome (Col-0).

#### GENESPACE preparation

- **12-prepare_genespace.sh**: Preparation of protein sequences and genomic coordinates for comparative analysis.
- **13-genespace.R**: Configuration and execution of the GENESPACE workflow, including orthogroup inference and synteny analysis.
- **14-run_genespace.sh**: Execution of GENESPACE on the cluster.

#### Pangenome analysis

- **15-process_pangenome.R**: Analysis and visualisation of gene presence-absence variation and copy number variation among accessions.
- **16-run_genespace_plots.sh**: Execution of the comparative genomics plotting scripts on the cluster.

#### Synteny analysis

- **17-riparian.R**: Generation of riparian plots to visualise syntenic relationships and conservation of gene order between genomes.

## Main results

| Metric | Istisu-1 |
|---|---:|
| Assembler | Flye |
| Assembly size | 137.70 Mb |
| Number of contigs | 91 |
| Contig N50 | 6.58 Mb |
| Genome covered by TEs | 13.09% |
| Predicted genes | 27,488 |
| Genes after filtering | 27,486 |
| Protein BUSCO completeness | 96.9% |
| Transcript BUSCO completeness | 98.1% |
| Genes with Pfam matches | 77.99% |
| Genes with UniProt BLASTP hits | 75.17% |
| Genes in core orthogroups | 24,060 |
| Genes in accession-specific orthogroups | 263 |

## Computational environment

All computationally intensive analyses were performed on the IBU 
high-performance computing cluster using the SLURM workload manager 
and Apptainer containers. R was used for downstream data analysis 
and visualisation.