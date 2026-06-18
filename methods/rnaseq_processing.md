# TE-aware RNA-seq processing

## Reference genomes and annotations

| | Mouse (B16) | Human (SW480) |
|---|---|---|
| Assembly | GRCm38/mm10 (GRCm38.p6) | GRCh38/hg38 (GRCh38.p14) |
| Gene annotation | GENCODE M25 | GENCODE v47 |
| TE annotation | mm10_rmsk_TE.gtf | hg38_rmsk_TE.gtf |
| Read length | 50 bp | 150 bp |

RepeatMasker-based TE annotations were obtained from the TEtranscripts team. Download scripts: [`download_mouse_references.bash`](../analyses/download_reference_files/download_mouse_references.bash) and [`download_human_references.bash`](../analyses/download_reference_files/download_human_references.bash). STAR index-building scripts: [`build_star_index_mouse.bash`](../analyses/download_reference_files/build_star_index_mouse.bash) and [`build_star_index_human.bash`](../analyses/download_reference_files/build_star_index_human.bash).

## Alignment

Reads were aligned using **STAR (v2.10.b)** with parameters optimized for TE analysis, following the recommendations of TEtranscripts and TElocal:

- **Two-pass mode** (`--twopassMode Basic`) for improved splice junction detection
- **Multi-mapping** allowed up to 100 loci (`--outFilterMultimapNmax 100`, `--winAnchorMultimapNmax 100`) to retain reads derived from repetitive elements
- **Relaxed alignment thresholds** (`--outFilterScoreMinOverLread 0.4`, `--outFilterMatchNminOverLread 0.4`) relative to STAR defaults
- **End-to-end alignment** enforced (`--alignEndsType EndToEnd`) to avoid soft-clipping artifacts at TE boundaries
- `--sjdbOverhang` set to read length − 1 (49 for B16; 149 for SW480)

Output BAMs were coordinate-sorted and written to `results/align_rnaseq/`. Alignment scripts: [`align_rnaseq_mouse.bash`](../analyses/align_rnaseq/align_rnaseq_mouse.bash) and [`align_rnaseq_human.bash`](../analyses/align_rnaseq/align_rnaseq_human.bash).

## Quantification

Gene and TE expression were quantified using two complementary tools from the TEtranscripts toolkit, each run in two modes:

| Mode | Reads included | Use |
|---|---|---|
| `--mode uniq` | Uniquely mapping reads only | Conservative estimate |
| `--mode multi` | Unique + multi-mapping reads | TE-aware estimate; multi-mappers apportioned proportionally |

**TEcount** was used for **family-level** quantification (e.g., LINE-1, IAP).

**TElocal** was used for **locus-level** quantification of individual TE insertions.

All libraries were reverse-stranded (`--stranded reverse`). Quantification scripts: [`quantify_te_mouse.bash`](../analyses/quantify_transposable_elements/quantify_te_mouse.bash) and [`quantify_te_human.bash`](../analyses/quantify_transposable_elements/quantify_te_human.bash). Count tables are written to `results/quantify_transposable_elements/`. The full alignment pipeline is publicly available on Dockstore:
https://dockstore.org/workflows/github.com/broadinstitute/broad-epi-repeats-analysis/Align-quantify-repeats:main

## References

1. Dobin A, et al. (2013) STAR: ultrafast universal RNA-seq aligner. *Bioinformatics* 29(1):15–21. DOI: 10.1093/bioinformatics/bts635
2. Jin Y, Tam OH, Paniagua E, Hammell M. (2015) TEtranscripts: a package for including transposable elements in differential expression analysis of RNA-seq datasets. *Bioinformatics* 31(22):3593–9. DOI: 10.1093/bioinformatics/btv422
