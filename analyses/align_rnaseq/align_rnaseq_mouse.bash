#!/usr/bin/env bash
# =============================================================================
# Align RNA-seq reads to the mouse genome using STAR with parameters optimized
# for transposable element quantification with TEcount and TElocal.
#
# Organism: Mouse (GRCm38/mm10, GRCm38.p6) — B16 melanoma cells
# Read length: 50 bp → sjdbOverhang 49
#
# Key TE-optimized parameters:
#   --outFilterMultimapNmax 100       reads aligning to up to 100 loci are retained
#   --winAnchorMultimapNmax 100       consistent anchor limit for multi-mappers
#   --outFilterScoreMinOverLread 0.4  relaxed threshold to retain TE-derived reads
#   --outFilterMatchNminOverLread 0.4
#   --alignEndsType EndToEnd          no soft-clipping; avoids spurious TE alignments
#   --twopassMode Basic               two-pass mode for improved splice junction detection
#
# Docker image: docker.io/polumechanos/star:2.10.b
#
# Usage: bash align_rnaseq_mouse.bash <R1.fastq.gz> <R2.fastq.gz> <sample_name>
# =============================================================================

set -euo pipefail

MM10_DIR="../../annotations/mm10"
MM10_STAR_IDX_DIR="../../annotations/mm10/star_index/star_index_mm10.p6_50bp"
RESULTS_DIR="../../results/align_rnaseq"

mkdir -p "${RESULTS_DIR}"

FASTQ_R1="$1"
FASTQ_R2="$2"
PREFIX="${RESULTS_DIR}/$3."

STAR \
    --readFilesIn "${FASTQ_R1}" "${FASTQ_R2}" \
    --outFileNamePrefix "${PREFIX}" \
    --genomeDir "${MM10_STAR_IDX_DIR}" \
    --outSAMtype BAM SortedByCoordinate \
    --outBAMcompression 1 \
    --readFilesCommand zcat \
    --outFilterScoreMinOverLread 0.4 \
    --outFilterMatchNminOverLread 0.4 \
    --outSAMunmapped Within KeepPairs \
    --runThreadN 4 \
    --twopassMode Basic \
    --sjdbGTFfile "${MM10_DIR}/gencode.vM25.annotation.gtf.gz" \
    --sjdbOverhang 49 \
    --chimSegmentMin 0 \
    --outFilterMultimapNmax 100 \
    --winAnchorMultimapNmax 100 \
    --alignEndsType EndToEnd \
    --alignEndsProtrude 100 DiscordantPair \
    --outSAMattributes All \
    --outSAMattrIHstart 0
