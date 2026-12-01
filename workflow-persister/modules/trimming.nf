// modules/trimming.nf
// Nettoyage des lectures avec cutadapt (1.11 dans le papier).
// Options (-q, -m, -a) et conteneur dans nextflow.config (params.cutadapt_*).

process TRIMMING {
    tag "${sample}"
    label 'process_medium'

    container "${params.containers.cutadapt}"

    input:
    tuple val(sample), val(condition), path(reads)

    output:
    tuple val(sample), val(condition), path("*.trimmed.fastq.gz"), emit: reads

    script:
    def adapter = params.cutadapt_adapter ? "-a ${params.cutadapt_adapter}" : ''
    """
    cutadapt -q ${params.cutadapt_quality} -m ${params.cutadapt_minlen} ${adapter} \
        -o ${sample}.trimmed.fastq.gz ${reads}
    """
}
