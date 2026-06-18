# ChIP-seq data processing

ChIP-seq data were processed using the ENCODE ChIP-seq pipeline v2 (histone mode), available on Dockstore:
https://dockstore.org/workflows/github.com/sidwekhande/chip-seq-pipeline2/CHIP-seq:master

Paired-end reads were aligned to GRCm38/mm10 using **bowtie2**, allowing up to 5 multimappers (`--multimapping 5`). The pipeline performed adapter trimming, duplicate removal, and signal track generation. Peaks were called using **MACS2** in broad mode, as appropriate for histone modifications. The ENCODE mm10 genome annotation (v4) was used throughout (`mm10.terra.tsv`).

## References

1. Landt SG, et al. (2012) ChIP-seq guidelines and practices of the ENCODE and modENCODE consortia. *Genome Research* 22(9):1813–31. DOI: 10.1101/gr.136184.111
2. Zhang Y, et al. (2008) Model-based analysis of ChIP-seq (MACS). *Genome Biology* 9(9):R137. DOI: 10.1186/gb-2008-9-9-r137
