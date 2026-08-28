# Data dictionary

Every dataset object (`gsbrca`, `kirc`, ...) is a list with the elements below.
Row order is identical across elements and covers the complete-case sample set.

## Omics matrices: `mrna`, `mirna`, `methy`, `cnv`

| Property | Value |
|---|---|
| class | numeric matrix, or `NULL` if the modality is absent upstream |
| rows | samples; `rownames` are 15-character TCGA sample barcodes (`TCGA-XX-XXXX-01`) |
| columns | features; `mrna`/`cnv` gene symbols, `methy` probe or gene, `mirna` miRNA id |
| values | per-feature z-scores (MLOmics upstream normalisation) |
| selection | top features by median absolute deviation: 2000 per modality in the bundled tier, `min(2000, p)` for miRNA |

## `clinical`

| Column | Type | Notes |
|---|---|---|
| `sample_barcode` | chr | key, matches omics rownames |
| `patient_barcode` | chr | 12-char TCGA patient id |
| `cohort` | chr | MLOmics dataset name (`GS-BRCA`, `KIRC`, ...) |
| `subtype` | chr/factor | integer-coded molecular subtype (`subtype_0`, ...), or `NA` for clustering cohorts. Names need MLOmics `GS-Subtype labels.xlsx` |
| `OS.time` | num | overall survival time, days (TCGA-CDR; MLOmics keyed survival fills gaps) |
| `OS.event` | int | 1 = death, 0 = censored |
| `PFI.time` | num | progression-free interval time, days (TCGA-CDR) |
| `PFI.event` | int | 1 = event, 0 = censored |
| `age` | num | age at initial pathologic diagnosis, years |
| `sex` | chr | `male` / `female` |
| `stage` | chr | AJCC pathologic tumour stage, verbatim from TCGA-CDR |
| `grade` | chr | histological grade, verbatim from TCGA-CDR |

## `splits`

| Column | Type | Notes |
|---|---|---|
| `sample_barcode` | chr | key |
| `fold` | int | 1-5, one canonical stratified assignment |

`attr(x$splits, "stratified_on")` is `"subtype"`, `"OS.event"`, or `"none"`.
Use fold `k` as the test set and folds `!= k` as training; the split is fixed so
every tutorial and model reports on the same partition.

## `missingness` (present only where the union exceeds the complete-case set)

| Column | Type | Notes |
|---|---|---|
| `sample_barcode` | chr | union of samples across modalities |
| `mrna`, `mirna`, `methy`, `cnv` | lgl | `TRUE` if that modality has this sample |

## `omicscurated_manifest`

One row per bundled artifact: `tier`, `cohort`, `kind`, `file`, `n_rows`,
`n_cols`, `sha256`, `mlomics_commit`.

## Merging modalities

Not shipped as a stored matrix, to keep the install small. Reconstruct:

```r
pref <- function(m, tag) { colnames(m) <- paste0(tag, "_", colnames(m)); m }
mods <- Filter(Negate(is.null),
               list(mrna = x$mrna, mirna = x$mirna, methy = x$methy, cnv = x$cnv))
ids  <- Reduce(intersect, lapply(mods, rownames))
X    <- do.call(cbind, Map(function(m, tag) pref(m[ids, ], tag), mods, names(mods)))
```
