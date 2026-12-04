// Production des MA-plots (figure c de l'article) à partir de la sortie de DESeq2.
// Entrées : deseq2_results.csv
// Sorties : ma_plot.png (gènes KEGG Translation) et total_plot.png (tous les gènes)
// Les gènes KEGG sont téléchargés par le script R avec le package EnrichmentBrowser
// (organisme "sao"), comme dans l'article : le container a donc besoin d'un accès internet.

// Appel du script R : ma_plots.R

process MA_PLOT {
    tag "ma_plot"
    label 'process_low'
    container "${params.containers.ma_plot}"

    input:
    path results

    output:
    path "ma_plot.png",    emit: ma_plot
    path "total_plot.png", emit: total_plot

    script:
    def padj = params.deseq2_padj ?: 0.05
    """
    Rscript ../../../bin/ma_plots.R ${results} ${padj}
    """

    stub:
    """
    touch ma_plot.png
    touch total_plot.png
    """
}
