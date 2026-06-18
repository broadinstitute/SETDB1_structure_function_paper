#!/usr/bin/env bash
# =============================================================================
# Quantify gene and transposable element (TE) expression from aligned RNA-seq
# BAMs using TEcount (family-level) and TElocal (locus-level).
#
# Organism: Human (GRCh38/hg38) — SW480 colorectal cancer cells
#
# Each sample produces four count tables:
#   1. Family-level, unique mappers only    (TEcount --mode uniq)
#   2. Family-level, unique + multi-mappers (TEcount --mode multi)
#   3. Locus-level,  unique mappers only    (TElocal --mode uniq)
#   4. Locus-level,  unique + multi-mappers (TElocal --mode multi)
#
# Input BAMs are produced by the WDL alignment pipeline:
#   https://dockstore.org/workflows/github.com/broadinstitute/broad-epi-repeats-analysis/Align-quantify-repeats:main
#
# Docker image: docker.io/polumechanos/telocal-count:latest
# =============================================================================

set -euo pipefail

HG38_DIR="../../annotations/hg38"
RESULTS_DIR="../../results/quantify_transposable_elements"

mkdir -p "${RESULTS_DIR}"

# Set per-sample inputs
BAM="$1"                        # path to coordinate-sorted BAM
PREFIX="${RESULTS_DIR}/$2"      # output prefix (sample name)

# --- Family-level quantification (TEcount) ---

TEcount \
    -b "${BAM}" --sortByPos --stranded reverse --mode multi \
    --TE "${HG38_DIR}/hg38_rmsk_TE.gtf.gz" \
    --GTF "${HG38_DIR}/gencode.v47.annotation.gtf.gz" \
    --project "${PREFIX}.family_level.uniq_multi" --format BAM

TEcount \
    -b "${BAM}" --sortByPos --stranded reverse --mode uniq \
    --TE "${HG38_DIR}/hg38_rmsk_TE.gtf.gz" \
    --GTF "${HG38_DIR}/gencode.v47.annotation.gtf.gz" \
    --project "${PREFIX}.family_level.uniq_only" --format BAM

# --- Locus-level quantification (TElocal) ---

TElocal \
    -b "${BAM}" --sortByPos --stranded reverse --mode multi \
    --TE "${HG38_DIR}/hg38_rmsk_TE.gtf.locInd.gz" \
    --GTF "${HG38_DIR}/gencode.v47.annotation.gtf.gz" \
    --project "${PREFIX}.loci_level.uniq_multi"

TElocal \
    -b "${BAM}" --sortByPos --stranded reverse --mode uniq \
    --TE "${HG38_DIR}/hg38_rmsk_TE.gtf.locInd.gz" \
    --GTF "${HG38_DIR}/gencode.v47.annotation.gtf.gz" \
    --project "${PREFIX}.loci_level.uniq_only"
