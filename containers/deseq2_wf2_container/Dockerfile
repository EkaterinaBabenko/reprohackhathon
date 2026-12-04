FROM rocker/r-ver:3.4.2
WORKDIR opt/src
RUN sed -i 's|http://deb.debian.org/debian|http://archive.debian.org/debian|g; \
            s|http://security.debian.org/debian-security|http://archive.debian.org/debian-security|g' \
        /etc/apt/sources.list \
 && sed -i '/stretch-updates/d' /etc/apt/sources.list \
 && echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99archive
RUN apt-get update
RUN apt-get install -y libxml2-dev libcurl4-openssl-dev libssl-dev zlib1g-dev libbz2-dev liblzma-dev libpng-dev libjpeg-dev libblas-dev liblapack-dev
RUN echo 'options(repos = c( \
    CRAN     = "https://packagemanager.posit.co/cran/2017-10-10", \
    BioCsoft = "https://bioconductor.org/packages/3.6/bioc", \
    BioCann  = "https://bioconductor.org/packages/3.6/data/annotation", \
    BioCexp  = "https://bioconductor.org/packages/3.6/data/experiment"))' \
    >> /usr/local/lib/R/etc/Rprofile.site

RUN R -e 'install.packages(c("XML", "RCurl", "Hmisc", "locfit", "RSQLite", "ggplot2","VennDiagram"))'

RUN R -e 'install.packages("DESeq2")'

