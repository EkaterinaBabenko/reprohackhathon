FROM rocker/r-ver:3.6.0
WORKDIR opt/src
RUN sed -i 's|http://deb.debian.org/debian|http://archive.debian.org/debian|g; \
            s|http://security.debian.org/debian-security|http://archive.debian.org/debian-security|g' \
        /etc/apt/sources.list \
 && sed -i '/stretch-updates/d' /etc/apt/sources.list \
 && echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99archive
RUN apt-get update
RUN apt-get update
RUN apt-get install -y libxml2-dev libcurl4-openssl-dev libssl-dev zlib1g-dev libbz2-dev liblzma-dev libpng-dev libjpeg-dev libblas-dev liblapack-dev
RUN echo 'options(repos = c(CRAN = "https://packagemanager.posit.co/cran/2019-10-28"))'>>.Rprofile
RUN Rscript -e 'install.packages("ggplot2")'
RUN Rscript -e 'install.packages("ggrepel")'
RUN Rscript -e 'install.packages("BiocManager")'
RUN Rscript -e 'BiocManager::install(version="3.9",ask=FALSE)'
RUN Rscript -e 'BiocManager::install("EnrichmentBrowser",ask=FALSE)'
