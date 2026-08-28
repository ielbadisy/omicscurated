# How the bundled data is produced

`omicscurated` ships no curation code. Every object in `data/` is built by
`data-raw/build.R` from Parquet artifacts written by the **curating-omics**
pipeline.

## Provenance chain

```
MLOmics (HF AIBIC/MLOmics @ 4bfee25b...)  +  TCGA-CDR (Liu et al. 2018)
        |
        v
curating-omics: Rscript run_all.R            <- the only place curation happens
        |  artifacts/teaching/*.parquet + manifest.parquet + checksums_output.csv
        v
omicscurated: Rscript data-raw/build.R       <- pack Parquet -> lazy .rda
        |  data/*.rda
        v
benchmarking: library(omicscurated); data(gsbrca)
```

## Rebuild

```sh
# 1. produce the artifacts (in the curating-omics checkout)
cd ../project-curating-omics && Rscript run_all.R

# 2. pack them (here)
cd ../project-omicscurated/omicscurated
CURATING_OMICS=../../project-curating-omics Rscript data-raw/build.R
Rscript -e 'devtools::document(); devtools::check()'
```

Set `OMICSCURATED_TIER=standard` to pack the full feature tier instead of the
bundled `teaching` tier (produces an install too large to distribute on CRAN;
intended for a private or R-universe build).

## Integrity

`tests/testthat/test-integrity.R` checks the packed objects against
`inst/dict/` invariants and against the SHA-256 column of
`omicscurated_manifest`. Run the pipeline and this build from the pinned commit
and the checksums must match; a mismatch means the upstream data moved.

## Versioning

Bump `Version` in `DESCRIPTION` whenever the curation logic changes (a new
filter, a different split seed, an added cohort). Record the change and the
`curating-omics` commit in `NEWS.md`. The `mlomics_commit` column in the
manifest ties each release to an exact upstream snapshot.
