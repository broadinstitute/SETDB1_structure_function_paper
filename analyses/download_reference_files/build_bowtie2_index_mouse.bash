#!/usr/bin/env bash
# =============================================================================
# Build a bowtie2 genome index for mm10 for CUT&RUN alignment.
#
# Requires the genome FASTA already downloaded by download_mouse_references.bash.
# Organism: Mouse (GRCm38/mm10, GRCm38.p6) — B16 melanoma cells
#
# Docker image for alignment: us.gcr.io/buenrostro-share-seq/share_task_bowtie2
# =============================================================================

set -euo pipefail

MM10_DIR="../../annotations/mm10"
MM10_BOWTIE2_IDX_DIR="../../annotations/mm10/bowtie2_index"

mkdir -p "${MM10_BOWTIE2_IDX_DIR}"

# Decompress genome if needed (bowtie2-build requires uncompressed FASTA)
if [[ ! -f "${MM10_DIR}/mm10.p6.fa" ]]; then
    gzip -dk "${MM10_DIR}/mm10.p6.fa.gz"
fi

bowtie2-build \
    --threads 16 \
    "${MM10_DIR}/mm10.p6.fa" \
    "${MM10_BOWTIE2_IDX_DIR}/mm10.p6"

# Package index as a tar.gz for use with the WDL pipeline
tar -czf "${MM10_BOWTIE2_IDX_DIR}/mm10.p6.bowtie2_index.tar.gz" \
    -C "${MM10_BOWTIE2_IDX_DIR}" \
    $(ls "${MM10_BOWTIE2_IDX_DIR}"/mm10.p6.*.bt2)
