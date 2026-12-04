#!/usr/bin/env Rscript
# Expression différentielle persisters vs contrôles avec DESeq2

# Pour utilsier ce script R : deseq2_analysis.R <counts.txt> <samples.csv> [padj]
# counts.txt  : sortie de featureCounts
# data/samples.csv : colonnes sample, condition, SRA_id
# padj : seuil de p-value ajustée (on la met par défaut 0.05, qui est la valeur du papier)

# Sorties (dossier courant) :
# deseq2_results.csv : avec notamment les colonnes log2FoldChange (> 0 si plus exprimé chez persisters), significant (TRUE si padj < seuil)
# normalized_counts.csv : comptages normalisés (on divise les comptages bruts par la taille de l'échantillon)
# sessionInfo.txt : versions de R et des packages

suppressPackageStartupMessages(library(DESeq2))

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2) {
  stop("Usage : deseq2_analysis.R <counts.txt> <samples.csv> [padj]") #[padj] entre crochets parce que son indication est facultative
}
counts_file <- args[1]
samples_file <- args[2]
padj_cutoff <- if (length(args) >= 3) as.numeric(args[3]) else 0.05 # si padj n'est pas numérique, ce sera un NA, d'où la ligne suivante
if (is.na(padj_cutoff)) stop("Le seuil padj doit être un nombre : ", args[3])

ref_condition <- "control"

# ================================= Lecture des comptages =========================================
raw <- read.delim(counts_file, skip = 1,, check.names = FALSE,
                  stringsAsFactors = FALSE) # on saute une ligne parce que featureCounts ajoute une ligne de commentaire en tête de fichier

annot_cols <- c("Geneid", "Name", "Chr", "Start", "End", "Strand", "Length")
sample_cols <- setdiff(colnames(raw), annot_cols) # on sépare les colonnes d'annotation des colonnes de comptage

counts <- as.matrix(raw[, sample_cols, drop = FALSE]) # drop = FALSE en prévention des cas où il n'y aurait qu'un seul échantillon
rownames(counts) <- raw$Geneid
colnames(counts) <- sub("\\.(bam|sam)$", "", basename(colnames(counts))) #sub permet de retirer l'extension .bam ou .sam et basename retire les dossiers du chemin d'accès

gene_names <- if ("Name" %in% colnames(raw)) raw$Name else rep(NA_character_, nrow(raw)) # au cas où Name n'aurait pas été indiqué

# =========================================== Plan d'expérience ====================================================
samples <- read.csv(samples_file, stringsAsFactors = FALSE)
stopifnot(all(c("sample", "condition") %in% colnames(samples)))

missing <- setdiff(colnames(counts), samples$sample) # échantillons qui sont dans les comptages mais pas dans le fichier .csv
if (length(missing) > 0) {
  stop("Échantillons des comptages absents de ", samples_file, " : ",
       paste(missing, collapse = ", "))
}

samples <- samples[match(colnames(counts), samples$sample), ] # faire en sorte que les colonnes soient dans le même ordre
if (!(ref_condition %in% samples$condition)) {
  stop("Condition de référence '", ref_condition, "' absente des échantillons de ", counts_file, "(d'après ", samples_file, ")")
}
col_data <- data.frame(condition = factor(samples$condition),
                       row.names = samples$sample)
col_data$condition <- relevel(col_data$condition, ref = ref_condition) # on met la condition en premier parce que DESeq2 prend le premier argument comme référence

message("Échantillons : ", paste(rownames(col_data), col_data$condition, sep = "=",
                                 collapse = ", ")) #affichage qui permet de vérifier qu'il n'y a pas eu d'erreur entre temps
message("Gènes : ", nrow(counts), " | seuil padj : ", padj_cutoff)

# ============================================== DESeq2 ==========================================================
dds <- DESeqDataSetFromMatrix(countData = counts, colData = col_data,
                              design = ~ condition) # assemblage des données dans le format attendu par DESeq2
dds <- DESeq(dds)

res <- results(dds, alpha = padj_cutoff)
res_df <- as.data.frame(res)
res_df$significant <- !is.na(res_df$padj) & res_df$padj < padj_cutoff

out <- data.frame(Geneid = rownames(res_df), Name = gene_names, res_df,
                  row.names = NULL, check.names = FALSE)
out <- out[order(out$padj, na.last = TRUE), ]
write.csv(out, "deseq2_results.csv", row.names = FALSE)

norm <- data.frame(Geneid = rownames(counts), Name = gene_names,
                   counts(dds, normalized = TRUE), row.names = NULL, check.names = FALSE)
write.csv(norm, "normalized_counts.csv", row.names = FALSE)

# Paramètres par défaut (test de Wald, filtrage indépendant, ajustement de
# Benjamini-Hochberg), comme dans le papier ; alpha = seuil de padj pour le filtrage.

# ---- Résumé ----------------------------------------------------------------------------
n_sig <- sum(out$significant)
n_up <- sum(out$significant & out$log2FoldChange > 0, na.rm = TRUE)
n_down <- sum(out$significant & out$log2FoldChange < 0, na.rm = TRUE)
message(sprintf("Gènes différentiellement exprimés (padj < %g) : %d (%d sur-exprimés, %d sous-exprimés chez les persisters)",
                padj_cutoff, n_sig, n_up, n_down))
message("Papier : 1477 gènes (710 sur-exprimés, 767 sous-exprimés)")

writeLines(capture.output(sessionInfo()), "sessionInfo.txt")
