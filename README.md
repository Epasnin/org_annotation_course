# Genome Annotation of *Arabidopsis theliana* Istisu-1
**Author**: Emma Pasnin

## Analysis workflow
### annotaton of TEs into superfamiles and clades
- **01-run_EDTA.sh**: identification and annotation of transposable elements
- **02-run_TEsorter_full_length_LTRs.sh**: classification of full-length LTR retrotransposons
- **03-full_length_LTRs_identity_copy.R**: visualization of LTR sequence identify distributions
- **04-run_TEsorter_library.sh**: classification of Copia and Gypsy sequences in the EDTA TE library
- **05-run_TE_divergence.sh**: calculation of TE divergence distributions
- **06-plot_div.R**: visualization of the TE divergence landscape
- **06-run_plot_div.sh**: execution of the R plotting scripts on the lcuster
