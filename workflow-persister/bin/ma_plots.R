#!/usr/bin/env Rscript
# MA-plots à partir de deseq2_results.csv
# Expression pour utiliser le script : ma_plots.R <deseq2_results.csv> [padj]
#
# Comme dans l'article (Methods) : les gènes KEGG de S. aureus (organisme "sao") sont
# téléchargés avec le package R Bioconductor EnrichmentBrowser (getGenesets), et non plus
# lus dans un fichier local. Sorties :
#   - total_plot.png : MA-plot de tous les gènes
#   - ma_plot.png    : MA-plot des gènes de la fonction KEGG "Translation"
#                      (voies sao03010 Ribosome et sao00970 Aminoacyl-tRNA biosynthesis)
suppressPackageStartupMessages(library(EnrichmentBrowser))

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 1) stop("Il manque un ou des arguments : ma_plots.R <deseq2_results.csv> [padj]")
padj_cutoff <- if (length(args) >= 2) as.numeric(args[2]) else 0.05 # si la valeur de padj est indiquée

res <- read.csv(args[1], check.names = FALSE)
res <- res[!is.na(res$baseMean) & res$baseMean > 0 & !is.na(res$log2FoldChange), ]
res$locus <- sub(".*(SAOUHSC_[A-Za-z0-9]+).*", "\\1", res$Geneid) # ex. "gene-SAOUHSC_00001" -> "SAOUHSC_00001"

# Gènes KEGG de S. aureus NCTC 8325 (code organisme "sao"), identifiants = locus tags KEGG
kegg <- getGenesets(org = "sao", db = "kegg", gene.id.type = "KEGG")
translation_paths <- grep("^sao(03010|00970)", names(kegg), value = TRUE)
if (length(translation_paths) == 0) stop("Voies KEGG de traduction introuvables pour l'organisme sao")
translation_genes <- sub("^sao:", "", unique(unlist(kegg[translation_paths])))
message("Voies KEGG utilisées : ", paste(translation_paths, collapse = ", "),
        " (", length(translation_genes), " gènes)")

ma_plot <- function(d, file, title) {
  sig <- !is.na(d$padj) & d$padj < padj_cutoff
  png(file, width = 1000, height = 800, res = 150)
  plot(d$baseMean, d$log2FoldChange, log = "x", pch = 20, cex = 0.5,
       col = ifelse(sig, "red", "grey60"),
       xlab = "Moyenne des comptages normalisés", ylab = "log2 fold change (persisters / contrôles)",
       main = sprintf("%s (padj < %g)", title, padj_cutoff))
  abline(h = 0, lty = 2)
  legend("topright", legend = c("significatif", "non significatif"),
         col = c("red", "grey60"), pch = 20, bty = "n")
  invisible(dev.off())
}

ma_plot(res, "total_plot.png", "MA-plot, tous les gènes")
ma_plot(res[res$locus %in% translation_genes, ], "ma_plot.png", "MA-plot, gènes KEGG Translation")
