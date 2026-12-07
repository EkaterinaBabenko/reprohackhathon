# Workflow Persister (Projet 1)

Reproduction partielle de l'analyse RNA-Seq de **Peyrusson et al., *Nature
Communications* 2020** (doi:10.1038/s41467-020-15966-7) : bactéries *S. aureus*
persisters intracellulaires vs contrôles. Données : GEO GSE139659 (SRA, 6 échantillons,
3 persisters / 3 contrôles, `data/samples.csv`). Référence : génome *S. aureus* NCTC 8325
(NCBI CP000253.1) + annotation GFF3.

**Résultats à reproduire** : Fig. 3c (MA-plot des gènes de traduction, via KEGG) et
Supp. Fig. 3 (MA-plot du jeu complet) — le papier rapporte 1 477 gènes DE
(710 sur-exprimés, 767 sous-exprimés, padj < 0.05).

## Workflow

```
SRA (fasterq-dump + gzip) → cutadapt (trimming) → génome réf (NCBI) → index Bowtie 1
→ mapping Bowtie 0.12.7 + samtools → featureCounts (Subread) → DESeq2 → MA-plots (R)
```

- `modules/` : un fichier `.nf` par étape (DOWNLOAD_SRA, DOWNLOAD_REF, TRIMMING,
  BOWTIE_INDEX, BOWTIE_MAP, FEATURECOUNTS, DESEQ2, MA_PLOT)
- `bin/` : scripts R (`deseq2_analysis.R`, `ma_plots.R`)
- `data/samples.csv` : échantillons ; `data/kegg_translation.txt` : liste KEGG "Translation"
- `nextflow.config` : tous les paramètres (seuils, URLs, conteneurs, ressources par process)

## Prérequis

- Nextflow ≥ 23.04 + Java
- **Docker** activé par défaut (`docker.enabled = true` en haut du `nextflow.config`)
- Images des conteneurs : celles du namespace `jaton1/*` listées dans
  `params.containers` (déjà buildées/pushées), sinon les builder depuis `containers/`
  (ex. `docker build -t <nom> containers/bowtie_map_container/`)

## Lancer le workflow

```bash
cd workflow-persister
nextflow run main.nf                 # run complet (docker)
nextflow run main.nf -resume         # reprendre un run interrompu
```


Paramètres surchargeables en CLI, ex. :
```bash
nextflow run main.nf --cutadapt_quality 30 --deseq2_padj 0.01 --outdir results_test
```
(voir `params` dans `nextflow.config` : samplesheet, URLs NCBI, options cutadapt /
featureCounts / DESeq2, conteneurs, `kegg_translation`).

## Résultats

Dans `results/` : `01_download/` (fastq + référence), `02_trimming/`, `03_mapping/`
(index + BAM), `04_counts/` (`counts.txt` featureCounts), `05_deseq2/`
(`deseq2_results.csv`, `normalized_counts.csv`, `sessionInfo.txt`),
`06_ma_plot/` (`ma_plot.png` Fig. 3c, `total_plot.png` Supp. Fig. 3).
