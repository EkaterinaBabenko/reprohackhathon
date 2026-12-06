# Workflow Toxoplasma (Projet 2)

Reproduction de la **Fig. 2B** de Hu et al., *Frontiers in Microbiology* 2020
(doi:10.3389/fmicb.2020.570903) : Venn à 4 ensembles des transcrits différentiellement
exprimés (DETs up/down) à d11 (aigu) et d33 (chronique), cerveau de souris infectées
par *Toxoplasma gondii* vs contrôles (SRA PRJNA483261, 12 échantillons).

## Workflow

```
SRA (fasterq-dump --split-files + pigz) → Trimmomatic 0.39 (PE) → génome GRCm38 Ensembl 100
→ transcriptome (gffread) → index Salmon 1.2.0 → salmon quant → DESeq2 (In vs WT par timepoint) → Venn (Fig. 2B)
```

Modules dans `modules/` (un fichier `.nf` par étape), scripts R dans `bin/`,
données dans `data/samples.csv`, configuration dans `nextflow.config`.

## Prérequis

- Nextflow ≥ 23.04, Java
- **Apptainer** installé (`which apptainer`) — activé par défaut dans `nextflow.config`
  (`apptainer.enabled = true`, en haut du fichier, sans profils) ; pour utiliser Docker
  à la place, remplacer par `docker.enabled = true`
- Espace disque conséquent : avec `fasterq-dump`, chaque échantillon occupe le `.fastq`
  décompressé (~7 Go) **puis** le `.gz` (~2,35 Go) — prévoir **> 150 Go** libres + génome ~2,7 Go

## Lancer le workflow

```bash
cd workflow-toxoplasma
./run.sh                 # télécharge les images Trimmomatic et Salmon (Zenodo) si besoin, puis lance
./run.sh -resume         # pour reprendre un run interrompu (cache Nextflow)
```

`run.sh` fait : téléchargement des images Apptainer si absentes
(`containers/salmon_1.2.0.img`, Zenodo 22144681 ; `containers/trimmomatic_0.39.0.img`,
Zenodo 22145522), puis `nextflow run main.nf` (moteur Apptainer réglé dans `nextflow.config`).

Équivalent manuel :
```bash
nextflow run main.nf            # run complet
nextflow run main.nf -resume    # reprendre
```

## Résultats

Dans `results/` : `01_download/` (fastq + référence), `02_trimming/`, `03_reference/`
(transcriptome + index Salmon), `04_quant/` (`<sample>/quant.sf`), `05_deseq2/`
(`det_d11.csv`, `det_d33.csv`, `deseq2_results_*.csv`, `sessionInfo.txt`),
`06_venn/` (`venn_diagram.png`, `venn_counts.csv`).

Cibles de la Fig. 2B (article) : 936 DETs à d11 (789 up / 147 down), 2 081 à d33
(1 908 up / 173 down), 618 up et 6 down partagés.

## Paramètres modifiables

Surchargeables en CLI, ex. : `./run.sh --deseq2_pvalue 0.01 --deseq2_log2fc 2`
(voir `params` dans `nextflow.config` : samplesheet, URLs de la référence, seuils DESeq2,
conteneurs, ressources par process).
