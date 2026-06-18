#!/usr/bin/env bash
# =============================================================================
# Process CUT&RUN data: trim → align → deduplicate → QC filter → generate tracks
#
# Organism: Mouse (GRCm38/mm10, GRCm38.p6) — B16 melanoma cells
#
# Pipeline steps:
#   1. Adapter trimming        Trimmomatic (4DN CUT&RUN pipeline scripts)
#   2. Alignment               bowtie2 --very-sensitive --dovetail --no-mixed
#                                       --no-discordant -k 4
#   3. Deduplication           Picard MarkDuplicates
#   4. QC filtering            major contigs only; fragment size >= 120 bp;
#                              two output BAMs: unique (MAPQ>=30) and unique+multi
#   5. Track generation        bedtools genomecov + CPM normalization
#
# This script documents the key commands; the full pipeline is run via WDL on Terra:
#   https://dockstore.org/workflows/github.com/broadinstitute/broad-epi-cut-n-run/Cut-and-Run:v2
#
# Docker images:
#   Trimming / dedup / QC: 4dndcic/cut-and-run-pipeline:v1
#   Alignment:             us.gcr.io/buenrostro-share-seq/share_task_bowtie2
#   Track generation:      us.gcr.io/buenrostro-share-seq/task_make_track:dev
#   QC plots:              polumechanos/cutnrun_qc:v2
#
# Usage: bash align_cutnrun_mouse.bash <R1.fastq.gz> <R2.fastq.gz> <sample_name>
# =============================================================================

set -euo pipefail

MM10_BOWTIE2_IDX="../../annotations/mm10/bowtie2_index/mm10.p6"
MM10_CHROM_SIZES="../../annotations/mm10/mm10.p6.chrom.sizes"
RESULTS_DIR="../../results/align_cutnrun"
FRAGMENT_SIZE_CUTOFF=120

mkdir -p "${RESULTS_DIR}"

FASTQ_R1="$1"
FASTQ_R2="$2"
PREFIX="${RESULTS_DIR}/$3"
CPUS=16

# =============================================================================
# Step 1: Adapter trimming (Trimmomatic via 4DN run-trim.sh)
# =============================================================================

bash run-trim.sh "${FASTQ_R1}" "${FASTQ_R2}" "${CPUS}" "$3" "${RESULTS_DIR}"

TRIMMED_R1="${RESULTS_DIR}/$3_1P.fastq.gz"
TRIMMED_R2="${RESULTS_DIR}/$3_2P.fastq.gz"

# =============================================================================
# Step 2: Alignment with bowtie2
#
# Key parameters:
#   --very-sensitive     maximum sensitivity preset
#   --dovetail           allow mate pairs to overlap (important for short CUT&RUN fragments)
#   --no-mixed           suppress unpaired alignments for pairs
#   --no-discordant      suppress discordant alignments
#   -k 4                 retain up to 4 alignments per read pair
# =============================================================================

bowtie2 \
    --phred33 \
    --very-sensitive \
    --dovetail \
    --no-mixed \
    --no-discordant \
    -k 4 \
    -p "${CPUS}" \
    -x "${MM10_BOWTIE2_IDX}" \
    -1 "${TRIMMED_R1}" \
    -2 "${TRIMMED_R2}" \
    2> "${PREFIX}.align.log" | \
    samtools view -bS -@ "${CPUS}" - -o "${PREFIX}.bam"

samtools sort -@ "${CPUS}" -m 2G "${PREFIX}.bam" > "${PREFIX}.sorted.bam"
samtools index -@ "${CPUS}" "${PREFIX}.sorted.bam"

# =============================================================================
# Step 3: Deduplication with Picard MarkDuplicates
# =============================================================================

java -Xmx2G -jar /usr/local/bin/picard.jar MarkDuplicates \
    INPUT="${PREFIX}.sorted.bam" \
    OUTPUT="${PREFIX}.markdup.bam" \
    METRICS_FILE="${PREFIX}.dup.qc.txt" \
    VALIDATION_STRINGENCY=LENIENT

# Remove duplicates; keep only properly paired reads
samtools view -F 1024 -f 2 -b "${PREFIX}.markdup.bam" > "${PREFIX}.dedup.sorted.bam"
samtools index "${PREFIX}.dedup.sorted.bam"

# =============================================================================
# Step 4: QC filtering
#
# - Keep only major contigs (exclude chrM, random, chrUn, alt, fix)
# - Remove: unmapped, mate unmapped, failing QC, non-primary, duplicates (-F 1804 -f 2)
# - Fragment size cutoff: >= 120 bp (removes sub-nucleosomal fragments)
# - Unique mappers BAM:       MAPQ >= 30, no supplementary alignments (-q 30 -F 2048)
# - Unique+multi mappers BAM: all reads passing the above filters
# =============================================================================

grep -v random "${MM10_CHROM_SIZES}" | grep -v chrUn | grep -v chrM | grep -v alt \
    | grep -v fix | grep -v chrMT | cut -f1 > major_contigs.txt
MAJOR_CONTIGS=$(tr '\n' ' ' < major_contigs.txt)

samtools view -h -F 1804 -f 2 -b "${PREFIX}.dedup.sorted.bam" ${MAJOR_CONTIGS} \
    > "${PREFIX}.filtered.bam"
samtools index "${PREFIX}.filtered.bam"

# Unique + multi-mappers, fragment size >= 120 bp
samtools view -h -f 2 "${PREFIX}.filtered.bam" | \
    awk -v cutoff="${FRAGMENT_SIZE_CUTOFF}" \
        'substr($0,1,1)=="@" || ($9 >= cutoff) || ($9 <= (-1 * cutoff))' | \
    samtools view -b - > "${PREFIX}.no_nfr.unique_and_multi.bam"

# Unique mappers only (MAPQ >= 30), fragment size >= 120 bp
samtools view -h -q 30 -F 2048 -f 2 "${PREFIX}.filtered.bam" | \
    awk -v cutoff="${FRAGMENT_SIZE_CUTOFF}" \
        'substr($0,1,1)=="@" || ($9 >= cutoff) || ($9 <= (-1 * cutoff))' | \
    samtools view -b - > "${PREFIX}.no_nfr.unique.bam"

# =============================================================================
# Step 5: Track generation (raw and CPM-normalized bigwig)
# =============================================================================

LIBRARY_SIZE=$(samtools view -f 64 -c "${PREFIX}.filtered.bam")
SCALE_FACTOR=$(echo "scale=6; 1000000 / ${LIBRARY_SIZE}" | bc)

bedtools genomecov -ibam "${PREFIX}.no_nfr.unique_and_multi.bam" -bg -pc \
    > "${PREFIX}.bedgraph"
bedtools genomecov -ibam "${PREFIX}.no_nfr.unique_and_multi.bam" -bg -pc \
    -scale "${SCALE_FACTOR}" > "${PREFIX}_CPM.bedgraph"

bedGraphToBigWig "${PREFIX}.bedgraph"     "${MM10_CHROM_SIZES}" "${PREFIX}.bw"
bedGraphToBigWig "${PREFIX}_CPM.bedgraph" "${MM10_CHROM_SIZES}" "${PREFIX}_CPM.bw"
