#!/usr/bin/env bash
# =============================================================================
# Download reference genome, gene annotations, and TE annotations for mm10.
#
# Organism: Mouse (GRCm38/mm10, GRCm38.p6) — B16 melanoma cells
#
# TE annotations sourced from the TEtranscripts team:
#   https://www.dropbox.com/sh/jdpgn6fl8ngd3th3zebap
#
# After downloading, build genome indices with:
#   build_star_index_mouse.bash    (RNA-seq, STAR)
#   build_bowtie2_index_mouse.bash (CUT&RUN, bowtie2)
# =============================================================================

set -euo pipefail

MM10_DIR="../../annotations/mm10"

mkdir -p "${MM10_DIR}"

# Genome assembly (GRCm38.p6)
wget -O "${MM10_DIR}/mm10.p6.fa.gz" \
    "https://hgdownload.soe.ucsc.edu/goldenPath/mm10/bigZips/p6/mm10.p6.fa.gz"

# Chromosome sizes
wget -O "${MM10_DIR}/mm10.p6.chrom.sizes" \
    "https://hgdownload.soe.ucsc.edu/goldenPath/mm10/bigZips/p6/mm10.p6.chrom.sizes"

# Gene annotation — GENCODE M25 (Ensembl 102)
wget -O "${MM10_DIR}/gencode.vM25.annotation.gtf.gz" \
    "https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_mouse/release_M25/gencode.vM25.annotation.gtf.gz"

# TE annotation (RepeatMasker-based GTF) for TEcount / TEtranscripts (family-level)
wget -O "${MM10_DIR}/mm10_rmsk_TE.gtf.gz" \
    "https://www.dropbox.com/scl/fo/jdpgn6fl8ngd3th3zebap/AGQk0SlCYGRTmvSfaGVTsis/TEtranscripts/TE_GTF/mm10_rmsk_TE.gtf.gz?rlkey=41oz6ppggy82uha5i3yo1rnlx&st=8okq63an&dl=1"

# TE locus index for TElocal (individual insertion-level)
wget -O "${MM10_DIR}/mm10_rmsk_TE.gtf.locInd.gz" \
    "https://www.dropbox.com/scl/fo/jdpgn6fl8ngd3th3zebap/AOuHKMGYJ9mutGptT0r2IIk/TElocal/prebuilt_indices/mm10_rmsk_TE.gtf.locInd.gz?rlkey=41oz6ppggy82uha5i3yo1rnlx&st=1phgorty&dl=1"

