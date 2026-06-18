#!/usr/bin/env bash
# =============================================================================
# Align RNA-seq reads to the human genome using STAR with parameters optimized
# for transposable element quantification with TEcount and TElocal.
#
# Organism: Human (GRCh38/hg38, GRCh38.p14) — SW480 colorectal cancer cells
# Read length: 150 bp → sjdbOverhang 149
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
# Usage: bash align_rnaseq_human.bash <R1.fastq.gz> <R2.fastq.gz> <sample_name>
# =============================================================================

set -euo pipefail

HG38_DIR="../../annotations/hg38"
HG38_STAR_IDX_DIR="../../annotations/hg38/star_index/star_index_hg38.p14_150bp"
RESULTS_DIR="../../results/align_rnaseq"

mkdir -p "${RESULTS_DIR}"

FASTQ_R1="$1"
FASTQ_R2="$2"
PREFIX="${RESULTS_DIR}/$3."

STAR \
    --readFilesIn "${FASTQ_R1}" "${FASTQ_R2}" \
    --outFileNamePrefix "${PREFIX}" \
    --genomeDir "${HG38_STAR_IDX_DIR}" \
    --outSAMtype BAM SortedByCoordinate \
    --outBAMcompression 1 \
    --readFilesCommand zcat \
    --outFilterScoreMinOverLread 0.4 \
    --outFilterMatchNminOverLread 0.4 \
    --outSAMunmapped Within KeepPairs \
    --runThreadN 4 \
    --twopassMode Basic \
    --sjdbGTFfile "${HG38_DIR}/gencode.v47.annotation.gtf.gz" \
    --sjdbOverhang 149 \
    --chimSegmentMin 0 \
    --outFilterMultimapNmax 100 \
    --winAnchorMultimapNmax 100 \
    --alignEndsType EndToEnd \
    --alignEndsProtrude 100 DiscordantPair \
    --outSAMattributes All \
    --outSAMattrIHstart 0
