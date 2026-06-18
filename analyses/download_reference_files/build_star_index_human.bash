#!/usr/bin/env bash
# =============================================================================
# Build a STAR genome index for hg38 for TE-aware RNA-seq alignment.
#
# Requires the genome FASTA and GENCODE v47 GTF already downloaded by
# download_human_references.bash.
#
# Organism: Human (GRCh38/hg38, GRCh38.p14) — SW480 colorectal cancer cells
# Read length: 150 bp → sjdbOverhang 149
#
# Docker image: docker.io/polumechanos/star:2.10.b
# =============================================================================

set -euo pipefail

HG38_DIR="../../annotations/hg38"
HG38_STAR_IDX_DIR="../../annotations/hg38/star_index/star_index_hg38.p14_150bp"

mkdir -p "${HG38_STAR_IDX_DIR}"

# --sjdbOverhang = read length - 1 = 149 for 150 bp reads
STAR \
    --runMode genomeGenerate \
    --runThreadN 16 \
    --genomeDir "${HG38_STAR_IDX_DIR}" \
    --genomeFastaFiles "${HG38_DIR}/hg38.p14.fa.gz" \
    --sjdbGTFfile "${HG38_DIR}/gencode.v47.annotation.gtf.gz" \
    --sjdbOverhang 149
