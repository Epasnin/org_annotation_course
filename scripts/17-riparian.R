library(GENESPACE)

wd <- "/data/users/epasnin/org_annotation_course/output/comparisons/GENESPACE"
focal_genome <- "Istisu_1"
load(file.path(wd, "results", "gsParams.rda"))

plot_dir <- file.path(wd, "processed_riparian")
dir.create(plot_dir, showWarnings = FALSE)

plot_riparian(
  gsParam, genomeIDs = c("TAIR10", focal_genome),
  refGenome = "TAIR10", reorderBySynteny = TRUE,
  pdfFile = file.path(plot_dir, "Istisu_1_vs_TAIR10.pdf")
)

plot_riparian(
  gsParam, refGenome = "TAIR10", reorderBySynteny = TRUE,
  syntenyWeight = 1, scalePlotWidth = 1.5,
  pdfFile = file.path(plot_dir, "all_genomes_TAIR10.pdf")
)