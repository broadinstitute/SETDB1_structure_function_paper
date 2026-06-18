#!/usr/bin/env bash
# =============================================================================
# Download reference genome, gene annotations, and TE annotations for hg38.
#
# Organism: Human (GRCh38/hg38, GRCh38.p14) — SW480 colorectal cancer cells
#
# TE annotations sourced from the TEtranscripts team:
#   https://www.dropbox.com/sh/jdpgn6fl8ngd3th3zebap
#
# After downloading, build genome indices with:
#   build_star_index_human.bash    (RNA-seq, STAR)
# =============================================================================

set -euo pipefail

HG38_DIR="../../annotations/hg38"

mkdir -p "${HG38_DIR}"

# Genome assembly (GRCh38.p14)
wget -O "${HG38_DIR}/hg38.p14.fa.gz" \
    "https://hgdownload.soe.ucsc.edu/goldenPath/hg38/bigZips/p14/hg38.p14.fa.gz"

# Chromosome sizes
wget -O "${HG38_DIR}/hg38.p14.chrom.sizes" \
    "https://hgdownload.soe.ucsc.edu/goldenPath/hg38/bigZips/p14/hg38.p14.chrom.sizes"

# Gene annotation — GENCODE v47 (Ensembl 113)
wget -O "${HG38_DIR}/gencode.v47.annotation.gtf.gz" \
    "https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_human/release_47/gencode.v47.chr_patch_hapl_scaff.annotation.gtf.gz"

# TE annotation (RepeatMasker-based GTF) for TEcount / TEtranscripts (family-level)
wget -O "${HG38_DIR}/hg38_rmsk_TE.gtf.gz" \
    "https://www.dropbox.com/scl/fo/jdpgn6fl8ngd3th3zebap/AOXb_dZ8CO_s0wz2hoqApAE/TEtranscripts/TE_GTF/hg38_rmsk_TE.gtf.gz?rlkey=41oz6ppggy82uha5i3yo1rnlx&st=utstt5ku&dl=1"

# TE locus index for TElocal (individual insertion-level)
wget -O "${HG38_DIR}/hg38_rmsk_TE.gtf.locInd.gz" \
    "https://www.dropbox.com/scl/fo/jdpgn6fl8ngd3th3zebap/ACEY0YQSkBKogCSAhsh82ik/TElocal/prebuilt_indices/hg38_rmsk_TE.gtf.locInd.gz?rlkey=41oz6ppggy82uha5i3yo1rnlx&st=8gxl9jcy&dl=1"

