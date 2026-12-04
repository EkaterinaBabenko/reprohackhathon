# Rscript ma_plots.R utilisant deseq2_results.csv et seuil_padj

library(ggplot2)
library(ggrepel)

args <- commandArgs(trailingOnly = TRUE)
fichier_csv <- if (length(args) >= 1L) args[1] else "deseq2_results.csv"
seuil_padj <- if (length(args) >= 2L) as.numeric(args[2]) else 0.05

# on utilise les résultats DESeq2
res <- read.csv(fichier_csv, check.names = FALSE, stringsAsFactors = FALSE)
res <- subset(res, is.finite(baseMean) & baseMean > 0 &
                is.finite(log2FoldChange) & is.finite(padj))
res$log2baseMean <- log2(res$baseMean)
res$Significatif <- res$padj < seuil_padj
res$categorie <- ifelse(res$Significatif, "Significatif", "Non-significatif")

# extraction les locus SAOUHSC_ pour comparer DESeq2 et KEGG
extraire_locus <- function(x) {
  motif <- "SAOUHSC_[A-Z]?[0-9]+"
  ifelse(grepl(motif, x), sub(paste0(".*(", motif, ").*"), "\\1", x), NA_character_)
}

res$gene <- rep(NA_character_, nrow(res))
for (colonne in intersect(c("Name", "Geneid"), names(res))) {
  manquants <- is.na(res$gene)
  res$gene[manquants] <- extraire_locus(res[[colonne]][manquants])
}

# voies KEGG de la traduction avec EnrichmentBrowser version 2.14.3 (cf dans l’article)
kegg <- EnrichmentBrowser::getGenesets(org = "sao", db = "kegg")
voies <- c(ribosome = "sao03010", arnt = "sao00970")
noms_voies <- sub("^path:", "", names(kegg))

ids_par_voie <- lapply(voies, function(voie) {
  i <- grep(paste0("^", voie, "([^0-9]|$)"), noms_voies)
  ids <- as.character(unlist(kegg[i], use.names = FALSE))
  unique(sub("^(sao:|ncbi-geneid:)", "", ids[!is.na(ids) & nzchar(ids)]))
})

# conversion des identifiants NCBI Gene si ils sont sous format numérique
locus_ncbi <- character()
if (any(grepl("^[0-9]+$", unlist(ids_par_voie, use.names = FALSE)))) {
  conversion <- KEGGREST::keggConv("ncbi-geneid", "sao")
  locus_ncbi <- setNames(extraire_locus(names(conversion)),
                         sub("^ncbi-geneid:", "", conversion))
}

locus_par_voie <- lapply(ids_par_voie, function(ids) {
  numeriques <- grepl("^[0-9]+$", ids)
  locus <- extraire_locus(ids)
  locus[numeriques] <- locus_ncbi[ids[numeriques]]
  unique(locus[!is.na(locus)])
})

# Ajoute rnc (03008)
ids_traduction <- unique(c(unlist(locus_par_voie, use.names = FALSE), "SAOUHSC_01203"))
ids_aaRS <- grep("^SAOUHSC_[0-9]+$", locus_par_voie$arnt, value = TRUE)
res$aaRS <- res$gene %in% ids_aaRS

# Gènes à étiqueter (cibles)
liste_sao <- readLines("https://rest.kegg.jp/list/sao")
locus_sao <- extraire_locus(sub("\t.*$", "", liste_sao))
description <- sub("^.*\t", "", liste_sao)

cibles <- c("frr", "infA", "infB", "infC", "tsf", "pth")
ids_cibles <- setNames(rep(NA_character_, length(cibles)), cibles)

for (nom in cibles) {
  i <- grepl(paste0("^", nom, "([,;]|$)"), description)
  if (nom == "pth" && !any(i)) {
    i <- grepl("peptidyl-tRNA hydrolase", description, ignore.case = TRUE)
  }
  hits <- unique(locus_sao[i & !is.na(locus_sao)])
  if (length(hits) == 1L) {
    ids_cibles[nom] <- hits
  }
}

ids_cibles <- ids_cibles[!is.na(ids_cibles)]
etiquettes <- subset(res, gene %in% ids_cibles)
etiquettes$nom <- names(ids_cibles)[match(etiquettes$gene, ids_cibles)]
traduction <- subset(res, gene %in% c(ids_traduction, ids_cibles))

# MA-plot de la traduction
couleurs <- c("Non-significatif" = "grey50", "Significatif" = "#E8352B")
position_legende <- if (packageVersion("ggplot2") >= "3.5.0") {
  theme(legend.position = "inside", legend.position.inside = c(0.01, 0.01))
} else {
  theme(legend.position = c(0.01, 0.01))
}

p <- ggplot(traduction) +
  geom_hline(yintercept = 0, linetype = "dashed")

if (nrow(traduction) > 0L) {
  p <- p + geom_point(aes(log2baseMean, log2FoldChange, color = categorie), size = 2)
}

synthetases <- subset(traduction, aaRS)
if (nrow(synthetases) > 0L) {
  p <- p + geom_point(
    data = synthetases, inherit.aes = FALSE,
    aes(log2baseMean, log2FoldChange, shape = "AA-tRNA synthetases"),
    fill = NA, color = "black", size = 3.5, stroke = 1
  )
}

if (nrow(etiquettes) > 0L) {
  p <- p + geom_text_repel(
    data = etiquettes, inherit.aes = FALSE,
    aes(log2baseMean, log2FoldChange, label = nom),
    xlim = c(19, NA), direction = "y", hjust = 0,
    fontface = "italic", size = 5, segment.color = "black", segment.size = 0.5,
    min.segment.length = 0, box.padding = 0.5, seed = 1
  )
}

p <- p +
  scale_color_manual(values = couleurs, name = NULL) +
  scale_shape_manual(values = 21, name = NULL,
                     labels = expression(italic("AA-tRNA synthetases"))) +
  scale_x_continuous(breaks = seq(0, 18, 2)) +
  scale_y_continuous(breaks = -5:4) +
  coord_cartesian(xlim = c(0, 23), ylim = c(-5.5, 4.5)) +
  guides(color = guide_legend(order = 1),
         shape = guide_legend(order = 2, override.aes = list(size = 2.5, stroke = 0.8))) +
  labs(x = expression(Log[2] ~ base ~ Mean), y = expression(Log[2] ~ Fold ~ Change)) +
  theme_classic(base_size = 14) +
  theme(
    legend.justification = c(0, 0), legend.box = "vertical", legend.box.just = "left",
    legend.background = element_blank(), legend.key.size = grid::unit(0.4, "cm"),
    legend.text = element_text(size = 10), legend.margin = margin(0, 0, 0, 0),
    legend.spacing.y = grid::unit(0, "cm")
  ) +
  position_legende

ggsave("ma_plot.png", plot = p, width = 8, height = 5, dpi = 300)

# MA-plot complet. + les triangles indiquent les valeurs hors de [-4, 4]
res$depasse <- abs(res$log2FoldChange) > 4
res$lfc_trace <- pmax(pmin(res$log2FoldChange, 4), -4)
res_tout <- res[order(res$Significatif), ]

p2 <- ggplot(res_tout) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey40")

if (nrow(res_tout) > 0L) {
  p2 <- p2 + geom_point(aes(baseMean, lfc_trace, color = Significatif, shape = depasse),
                        size = 0.8)
}

p2 <- p2 +
  scale_color_manual(values = c("FALSE" = "black", "TRUE" = "#E8352B")) +
  scale_shape_manual(values = c("FALSE" = 16, "TRUE" = 17)) +
  scale_x_log10(breaks = 10^c(0, 2, 4),
                labels = expression(10^0, 10^2, 10^4)) +
  scale_y_continuous(breaks = c(-4, -2, 0, 2, 4)) +
  labs(x = "Mean of normalized counts", y = expression(log[2] ~ fold ~ change)) +
  theme_gray(base_size = 12) +
  theme(legend.position = "none", panel.grid.minor = element_blank())

ggsave("total_plot.png", plot = p2, width = 8, height = 5, dpi = 300)
