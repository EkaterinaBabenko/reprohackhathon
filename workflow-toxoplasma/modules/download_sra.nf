// modules/download_sra.nf
// Téléchargement des lectures brutes SRA avec fasterq-dump (SRA Toolkit), puis compression
// parallélisée avec pigz (-p = tous les cpus alloués au process).

// Entrée  : tuple (sample, condition, timepoint, SRA_id)   <- lecture du samples.csv
// Sortie  : tuple (sample, condition, timepoint, *.fastq.gz), emit: reads -> TRIMMING

process DOWNLOAD_SRA {
    tag "${sample}"
    label 'process_medium'

    container "${params.containers.download}"   // défini dans nextflow.config

    input:
    tuple val(sample), val(condition), val(timepoint), val(SRR)

    output:
    tuple val(sample), val(condition), val(timepoint), path("*.fastq.gz"), emit: reads

    script:
    """
    # Paired-end : 2 fichiers par run, URLs fournies dans le samples.csv, déjà en .gz
    fasterq-dump --split-files --threads ${task.cpus} --progress ${SRR}
    pigz -p ${task.cpus} *.fastq
    """
}