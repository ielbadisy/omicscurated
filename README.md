# omicscurated

Machine-learning-ready snapshots of the [MLOmics](https://huggingface.co/datasets/AIBIC/MLOmics)
cancer multi-omics benchmark: **19 TCGA datasets**, **4 omics modalities**
(mRNA, miRNA, methylation, CNV), each harmonised to a common sample space with
subtype labels, TCGA-CDR survival endpoints, and a fixed stratified 5-fold
split. Install it and benchmark; no downloads, no curation.

The bundled data is far over the CRAN size limit, so **install from R-universe**:

```r
install.packages("omicscurated", repos = "https://ielbadisy.r-universe.dev")

library(omicscurated)
data(gsbrca)

dim(gsbrca$mrna)                 # samples x 2000 features (z-scored)
table(gsbrca$clinical$subtype)   # classification target
gsbrca$clinical[, c("OS.time", "OS.event")]   # survival target
gsbrca$splits                    # sample_barcode, fold (1-5)
```

## The datasets

| Task | Objects | Target |
|---|---|---|
| subtype classification | `gsbrca`, `gscoad`, `gsgbm`, `gslgg`, `gsov` | `clinical$subtype` |
| subtype clustering | `acc`, `kirp`, `kirc`, `lihc`, `luad`, `lusc`, `prad`, `thca`, `thym` | unsupervised; `clinical$OS.*` to validate |
| omics imputation | `impbrca`, `impcoad`, `impgbm`, `implgg`, `impov` | `$missingness` mask + union matrices |

The 32-class pan-cancer dataset (7,963 samples) is too large to bundle; it is in
the `curating-omics` `standard` tier and the Zenodo deposit. `omicscurated_manifest`
lists it.

Each object has the same shape: `$mrna`, `$mirna`, `$methy`, `$cnv` (numeric
matrices, samples x features, `NULL` if absent upstream), `$clinical`,
`$splits`. See `system.file("dict/data-dictionary.md", package = "omicscurated")`.

## Feature tier

The bundled tier keeps the top 2000 features per modality by median absolute
deviation, so the whole package loads in seconds. The full tier (MLOmics `Top`
scale, 5000 per modality) is archived on Zenodo (DOI in `NEWS.md` once
deposited) and can be built locally with `OMICSCURATED_TIER=standard`.

## Provenance

This package contains **no curation code**. Every object is produced by the
companion [`curating-omics`](../project-curating-omics) pipeline from MLOmics
(pinned commit `4bfee25b...`, CC-BY-4.0) and TCGA-CDR (Liu et al. 2018), then
packed by `data-raw/build.R`. If a filter, transform, or split changes, it
changes there and a new version is cut here. `omicscurated_manifest` ties each
release to an exact upstream snapshot with per-file SHA-256.

## Citation

`citation("omicscurated")`. Cite MLOmics, TCGA-CDR, and TCGA as well; all
redistributed data is under CC-BY-4.0.

## Licence

Code MIT, bundled data CC-BY-4.0. See `LICENSE.md`.
