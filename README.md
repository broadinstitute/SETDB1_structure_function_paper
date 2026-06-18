# SETDB1 structure-function paper

This repository contains the code to reproduce the RNA-seq, ChIP-seq, and CUT&RUN analyses for the paper:

> **Structural determinants of chromatin silencing and immune evasion by SETDB1**
> Vivian Lu, Aya Halawi, Yoochan Myung, and colleagues.

---

## Repository structure

```
analyses/               Analysis scripts, one subfolder per step
  download_reference_files/   Download genome assemblies, annotations, and build indices
  align_rnaseq/               TE-aware RNA-seq alignment (STAR)
  align_cutnrun/              CUT&RUN alignment and processing (bowtie2)
  quantify_transposable_elements/   TE quantification (TEcount, TElocal)

config/                 Terra/WDL pipeline input JSON files
  RNA-seq-pipeline-inputs.json          mm10 / B16 cells
  RNA-seq-pipeline-SW480-inputs.json    hg38 / SW480 cells
  Cut-n-Run-pipeline-inputs.json        mm10 / B16 cells
  ChIP-pipeline-inputs.json             mm10 / B16 cells

methods/                Paper-style methods descriptions
  rnaseq_processing.md        RNA-seq and TE quantification
  cutnrun_processing.md       CUT&RUN
  chipseq_processing.md       ChIP-seq
```

---

## Analyses

### RNA-seq

TE-aware RNA-seq processing for B16 mouse melanoma cells (mm10) and SW480 human colorectal cancer cells (hg38). Reads are aligned with STAR using multimapper-permissive parameters, and gene/TE expression is quantified at the family level (TEcount) and locus level (TElocal).

See [methods/rnaseq_processing.md](methods/rnaseq_processing.md) for details.

Pipeline: https://dockstore.org/workflows/github.com/broadinstitute/broad-epi-repeats-analysis/Align-quantify-repeats:main

### CUT&RUN

CUT&RUN processing for B16 mouse melanoma cells (mm10). Reads are trimmed (Trimmomatic), aligned with bowtie2, deduplicated (Picard), and filtered by fragment size and mapping quality. CPM-normalized bigwig tracks are generated.

See [methods/cutnrun_processing.md](methods/cutnrun_processing.md) for details.

Pipeline: https://dockstore.org/workflows/github.com/broadinstitute/broad-epi-cut-n-run/Cut-and-Run:v2

### ChIP-seq

ChIP-seq processing for B16 mouse melanoma cells (mm10) using the ENCODE ChIP-seq pipeline v2 in histone mode (bowtie2 alignment, MACS2 broad peak calling).

See [methods/chipseq_processing.md](methods/chipseq_processing.md) for details.

Pipeline: https://dockstore.org/workflows/github.com/sidwekhande/chip-seq-pipeline2/CHIP-seq:master
