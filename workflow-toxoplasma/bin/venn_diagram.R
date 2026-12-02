
args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2) {
  stop("Usage : Rscript venn_diagram.R <det_d11.csv> <det_d33.csv>")
}

suppressPackageStartupMessages(library(VennDiagram))

# ---- 1. Lecture des résultats DESeq2 ----
det_d11 <- read.csv(args[1], stringsAsFactors = FALSE)
det_d33 <- read.csv(args[2], stringsAsFactors = FALSE)

# ---- 2. Les 4 ensembles ----
A <- unique(det_d11$transcript[det_d11$direction == "up"])    # acute_up
B <- unique(det_d11$transcript[det_d11$direction == "down"])  # acute_down
C <- unique(det_d33$transcript[det_d33$direction == "down"])  # chronic_down
D <- unique(det_d33$transcript[det_d33$direction == "up"])    # chronic_up

# Ordre : set1 = gauche, set2 = droite, set3 = haut-gauche, set4 = haut-droite
sets <- list(A, C, B, D)
names(sets) <- c("Acute_upregulated", "Chronic_downregulated",
                 "Acute_downregulated", "Chronic_upregulated")

# ---- 3. Export PNG : device ouvert AVANT venn.diagram(filename = NULL) ----
venn_args <- list(
  x = sets,
  filename = NULL,              # dessine sur le device png courant, renvoie le gList
  disable.logging = TRUE,
  category.names = names(sets),
  fill = c("skyblue", "lightgreen", "lightyellow", "salmon"),
  col = "black", lwd = 1.2, alpha = 0.55,
  cex = 1.1, fontfamily = "sans",
  cat.cex = 1.1, cat.fontface = "bold", cat.fontfamily = "sans",
  cat.pos  = c(-30, 30, -25, 25),
  cat.dist = c(0.25, 0.25, 0.11, 0.11),
  margin = 0.18
)

# ---- 3. Export PNG (version B : device ouvert, filename = NULL, grid.draw explicite) ----
g <- do.call(venn.diagram, venn_args)   # renvoie le gList (ne dessine pas tout seul)
png("venn_diagram.png", width = 2400, height = 2000, units = "px", res = 300)
grid.draw(g)
dev.off()

# ---- 4. Export PDF (vectoriel) ----
pdf("venn_diagram.pdf", width = 8, height = 2000 / 300)
grid.draw(g)
dev.off()

cat("Figures ecrites : venn_diagram.png et venn_diagram.pdf\n")
