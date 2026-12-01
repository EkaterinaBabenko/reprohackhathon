// modules/download_sra.nf
// Téléchargement des lectures brutes SRA avec fasterq-dump (SRA Toolkit), puis gzip.
// Paramètres (threads, conteneur) dans nextflow.config.

process DOWNLOAD_SRA {
    tag "${sample}"
    label 'process_medium'

    container "${params.containers.sratoolkit}"

    input:
    tuple val(sample), val(condition), val(SRA_id)

    output:
    tuple val(sample), val(condition), path("*.fastq.gz"), emit: reads

    script:
    """
    fasterq-dump --threads ${task.cpus} --progress ${SRA_id}
    gzip *.fastq
    """
}
