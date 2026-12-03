
<!-- README.md is generated from README.Rmd. Please edit that file -->

# omicscurated

Machine-learning-ready snapshots of the
[MLOmics](https://huggingface.co/datasets/AIBIC/MLOmics) cancer
multi-omics benchmark: **19 TCGA cohorts**, **4 omics modalities**
(mRNA, miRNA, methylation, CNV), each harmonised to a common sample
space with subtype labels, TCGA-CDR survival endpoints and a fixed
stratified 5-fold split, plus a **task registry and loader** that return
ready-to-fit views for classification, regression, survival, clustering
and imputation.

The bundled data is far over the CRAN size limit, so install from
R-universe:

``` r
install.packages("omicscurated", repos = "https://ielbadisy.r-universe.dev")
```

## Tasks

``` r
library(omicscurated)
tk <- tasks()
table(tk$task)
#> 
#> classification     clustering     imputation     regression       survival 
#>              5             14              5             14             27
```

`loadtask()` returns the predictors, the outcome and the canonical fold
of one registry row; `taskframe()` turns it into one data frame for
formula interfaces.

``` r
t <- loadtask("kirc", "survival")            # primary endpoint: PFI; outcome = "OS" for OS
dim(t$x); head(t$y, 3); table(t$fold)
#> [1]  311 6200
#>   time status
#> 1  385      0
#> 2  362      0
#> 3 2688      0
#> 
#>  1  2  3  4  5 
#> 63 64 62 61 61
df <- taskframe(loadtask("gsbrca", "classification", labels = TRUE))
table(df$y)
#> 
#>   LumA   Her2   LumB Normal  Basal 
#>    353     42    132     31    113
```

| Task           | Cohorts                                           | Outcome                                                      |
|----------------|---------------------------------------------------|--------------------------------------------------------------|
| classification | `gsbrca`, `gscoad`, `gsgbm`, `gslgg`, `gsov`      | molecular subtype; classes under 10 samples dropped          |
| regression     | the 14 non-imputation cohorts                     | age at diagnosis                                             |
| survival       | the 14 non-imputation cohorts                     | PFI (primary; TCGA-CDR prefers it given short follow-up), OS |
| clustering     | the 14 non-imputation cohorts                     | reference: subtype where labelled, PFI otherwise             |
| imputation     | `impbrca`, `impcoad`, `impgbm`, `implgg`, `impov` | complete matrices; mask with `mcarmask()`                    |

The raw cohort objects stay available: `data(gsbrca)` gives `$mrna`,
`$mirna`, `$methy`, `$cnv` (samples x features), `$clinical` and
`$splits`.

## Anonymised features

In `gsgbm`, `gslgg`, `gsov` and their `imp*` twins the MLOmics feature
names do not belong to their values, in every modality: known
co-expression modules and miRNA clusters are uncorrelated, genomic
neighbours share no copy-number or methylation signal, and sex is
separated perfectly by autosomal-named genes while XIST is not. Values
and sample alignment are intact, so these cohorts serve every prediction
task, but their features are named `f00001`, … Do not interpret them
gene by gene; the MLOmics names are kept in `omicscurated_featuremap`
for traceability only.

Label names are in `omicscurated_labels` with a `verified` flag; the
GS-LGG names from MLOmics contradict survival and are withheld.

## Feature tier and Pan-cancer

The bundled tier keeps the top 2000 features per modality by median
absolute deviation. The standard tier (MLOmics `Top` scale, up to 5000
per modality) and the 31-class Pan-cancer cohort (7,963 samples) are too
large to bundle; they live in the `curating-omics` artifacts (and the
Zenodo deposit), which the same functions read with `path =`:

``` r
loadtask("pancancer", "classification", path = "curating-omics/artifacts", tier = "standard")
```

## Provenance

This package contains no curation code. Every object is produced by the
companion `curating-omics` pipeline from MLOmics (pinned commit
`4bfee25b...`, CC-BY-4.0) and TCGA-CDR, then packed by
`data-raw/build.R`. `omicscurated_manifest` ties each release to an
exact upstream snapshot with per-file SHA-256.

## Citation

`citation("omicscurated")`. Cite MLOmics, TCGA-CDR and TCGA as well; all
redistributed data is under CC-BY-4.0.
