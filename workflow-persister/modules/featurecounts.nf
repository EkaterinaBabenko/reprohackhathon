// modules/featurecounts.nf
// Comptage des reads par gène avec featureCounts (Subread).
// Options et conteneur dans nextflow.config (params.fc_*).

process FEATURECOUNTS {
    label 'process_medium'

    container "${params.containers.subread}"

    input:
    path bams
    path gff

    output:
    path 'counts.txt',        emit: counts
    path 'counts.txt.summary', emit: summary

    script:
    """
    featureCounts --extraAttributes ${params.fc_extra} -t ${params.fc_feature} -g ${params.fc_attribute} \
        -s ${params.fc_strand} -F ${params.fc_format} -T ${task.cpus} -a ${gff} -o counts.txt ${bams}
    """
}
