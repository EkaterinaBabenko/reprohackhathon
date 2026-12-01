// modules/download_ref.nf
// Téléchargement du génome de référence (S. aureus NCTC 8325, CP000253.1) et de son
// annotation GFF3 via les URLs de params.genome_url / params.gff_url (nextflow.config).

process DOWNLOAD_REF {
    label 'process_low'

    container "${params.containers.sratoolkit}"   // contient wget

    output:
    path "reference.fasta", emit: fasta
    path "reference.gff",   emit: gff

    script:
    """
    wget -q -O reference.fasta "${params.genome_url}"
    wget -q -O reference.gff   "${params.gff_url}"
    """
}
