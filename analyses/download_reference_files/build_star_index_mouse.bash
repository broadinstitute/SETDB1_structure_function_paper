#!/usr/bin/env bash
# =============================================================================
# Build a STAR genome index for mm10 for TE-aware RNA-seq alignment.
#
# Requires the genome FASTA and GENCODE M25 GTF already downloaded by
# download_mouse_references.bash.
#
# Organism: Mouse (GRCm38/mm10, GRCm38.p6) — B16 melanoma cells
# Read length: 50 bp → sjdbOverhang 49
#
# Docker image: docker.io/polumechanos/star:2.10.b
# =============================================================================

set -euo pipefail

MM10_DIR="../../annotations/mm10"
MM10_STAR_IDX_DIR="../../annotations/mm10/star_index/star_index_mm10.p6_50bp"

mkdir -p "${MM10_STAR_IDX_DIR}"

# --sjdbOverhang = read length - 1 = 49 for 50 bp reads
STAR \
    --runMode genomeGenerate \
    --runThreadN 16 \
    --genomeDir "${MM10_STAR_IDX_DIR}" \
    --genomeFastaFiles "${MM10_DIR}/mm10.p6.fa.gz" \
    --sjdbGTFfile "${MM10_DIR}/gencode.vM25.annotation.gtf.gz" \
    --sjdbOverhang 49
