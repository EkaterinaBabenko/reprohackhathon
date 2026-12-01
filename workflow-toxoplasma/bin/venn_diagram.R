# Diagramme de Venn à 4 ensembles (Fig. 2B de Hu et al. 2020) avec le package VennDiagram.
#
# Ensembles (ordre gauche -> droite dans la figure) :
#   1. acute_upregulated     (d11, up)     -- bleu
#   2. acute_downregulated   (d11, down)   -- jaune
#   3. chronic_upregulated   (d33, up)     -- rouge
#   4. chronic_downregulated (d33, down)   -- vert
#
# Usage : venn_diagram.R <det_d11.csv> <det_d33.csv>
#   det_*.csv : sorties de DESEQ2 (colonnes transcript, log2FoldChange, pvalue, padj, direction)
#
# Sorties (dossier courant) :
#   venn_counts.csv : effectifs des 15 régions du Venn à 4 ensembles
#   venn_diagram.png / venn_diagram.pdf : figure VennDiagram (4 ellipses, labels extérieurs,
#                                         effectifs dans toutes les régions y compris les 0)
#
# Dépendance : package VennDiagram dans l'image R (ajouté dans deseq2/Dockerfile).

suppressPackageStartupMessages(library(VennDiagram))

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2) {
  stop("Usage : venn_diagram.R <det_d11.csv> <det_d33.csv>")
}
det_d11 <- read.csv(args[1], stringsAsFactors = FALSE)
det_d33 <- read.csv(args[2], stringsAsFactors = FALSE)

# ---- 4 ensembles : (timepoint, direction) ----
sets <- list(
  acute_up     = det_d11$transcript[det_d11$direction == "up"],
  acute_down   = det_d11$transcript[det_d11$direction == "down"],
  chronic_up   = det_d33$transcript[det_d33$direction == "up"],
  chronic_down = det_d33$transcript[det_d33$direction == "down"]
)

# ---- effectifs des 15 régions (pour venn_counts.csv) ----
all_tx <- unique(unlist(sets))
member <- sapply(names(sets), function(s) all_tx %in% sets[[s]])
colnames(member) <- names(sets)
region <- apply(member, 1, function(r) paste(names(sets)[r], collapse = "+"))
region[region == ""] <- "aucun"
counts <- as.data.frame(table(region), stringsAsFactors = FALSE)
colnames(counts) <- c("region", "n_transcripts")
write.csv(counts, "venn_counts.csv", row.names = FALSE)

n <- sapply(sets, length)
message(sprintf("acute_up=%d acute_down=%d chronic_up=%d chronic_down=%d",
                n["acute_up"], n["acute_down"], n["chronic_up"], n["chronic_down"]))

# ---- Figure : VennDiagram quad, style proche de la Fig. 2B de l'article ----
# Ellipses semi-transparentes, contour noir, labels à l'extérieur, effectifs partout (dont 0).
inter <- function(...) length(Reduce(intersect, list(...)))

draw_it <- function(file) {
  if (grepl("\\.pdf$", file)) pdf(file, width = 8, height = 8) else png(file, width = 1000, height = 1000)
  grid.draw(draw.quad.venn(
    area1 = n["acute_up"],   area2 = n["acute_down"],
    area3 = n["chronic_up"], area4 = n["chronic_down"],
    n12 = inter(sets$acute_up, sets$acute_down),
    n13 = inter(sets$acute_up, sets$chronic_up),      # partagés up (618 dans l'article)
    n14 = inter(sets$acute_up, sets$chronic_down),
    n23 = inter(sets$acute_down, sets$chronic_up),
    n24 = inter(sets$acute_down, sets$chronic_down),  # partagés down (6 dans l'article)
    n34 = inter(sets$chronic_up, sets$chronic_down),
    n123 = inter(sets$acute_up, sets$acute_down, sets$chronic_up),
    n124 = inter(sets$acute_up, sets$acute_down, sets$chronic_down),
    n134 = inter(sets$acute_up, sets$chronic_up, sets$chronic_down),
    n234 = inter(sets$acute_down, sets$chronic_up, sets$chronic_down),
    n1234 = inter(sets$acute_up, sets$acute_down, sets$chronic_up, sets$chronic_down),
    category = c("acute_upregulated", "acute_downregulated",
                 "chronic_upregulated", "chronic_downregulated"),
    fill = c("#1f77b4", "#e6c200", "#d62728", "#2ca02c"),  # bleu, jaune, rouge, vert
    col  = "black",     # contour noir
    alpha = 0.35,       # remplissage léger transparent (les chevauchements se mélangent)
    lwd  = 1,
    cex  = 1.5,         # effectifs en noir dans chaque région (0 affichés aussi)
    cat.cex = 1.2,
    cat.col = "black",
    cat.dist = 0.22,    # labels poussés à l'extérieur des formes
    margin = 0.08,
    ind = TRUE
  ))
  dev.off()
}
draw_it("venn_diagram.png")
draw_it("venn_diagram.pdf")
