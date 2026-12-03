#' Curated multi-omics datasets
#'
#' One object per MLOmics dataset. Each is a named list with the same structure,
#' so the same modelling code runs across all of them.
#'
#' @format A list with elements:
#' \describe{
#'   \item{`mrna`, `mirna`, `methy`, `cnv`}{numeric matrices, samples in rows,
#'     features in columns, row names are 15-character TCGA sample barcodes.
#'     Values are per-feature z-scores (from MLOmics). A modality absent upstream
#'     is `NULL`. Columns are the top features by median absolute deviation
#'     (2000 per modality in the bundled tier; fewer for miRNA).}
#'   \item{`clinical`}{data frame keyed by `sample_barcode`, with
#'     `patient_barcode`, `cohort`, `subtype` (integer-coded molecular subtype,
#'     `subtype_0`, ..., or `NA`; names in [omicscurated_labels]), `OS.time`/`OS.event`
#'     and `PFI.time`/`PFI.event` from
#'     TCGA-CDR, `age`, `sex`, `stage`, `grade`.}
#'   \item{`splits`}{data frame `sample_barcode`, `fold` (1-5). One canonical
#'     stratified split, stratified on `subtype` where available, otherwise on
#'     `OS.event`. `attr(x$splits, "stratified_on")` records which.}
#' }
#' Rows of every element are in the same order and cover the complete-case
#' sample set (present in every fetched modality).
#'
#' @source
#' MLOmics (Hugging Face `AIBIC/MLOmics`, CC-BY-4.0), pinned commit
#' `4bfee25b63781c5cce1acaf64f8cbf3d51f02b12`; Yang et al., Scientific Data,
#' 2025. Survival from TCGA-CDR: Liu et al., Cell 173(2):400-416, 2018.
#' Underlying data: The Cancer Genome Atlas (NCI, NHGRI). Built by the
#' `curating-omics` pipeline; see `vignette` and `data-dictionary.md`.
#'
#' @details
#' Datasets by task:
#' * subtype classification: `gsbrca`, `gscoad`, `gsgbm`, `gslgg`, `gsov`
#' * subtype clustering (survival endpoints, no subtype label): `acc`, `kirp`,
#'   `kirc`, `lihc`, `luad`, `lusc`, `prad`, `thca`, `thym`
#' * omics imputation (complete matrices; mask them with [mcarmask()]):
#'   `impbrca`, `impcoad`, `impgbm`, `implgg`, `impov`. They repeat the samples of
#'   their GS-* twin.
#'
#' Task-ready views (outcome, usable samples, canonical fold) come from [tasks()]
#' and [loadtask()].
#'
#' **Anonymised features.** In `gsgbm`, `gslgg`, `gsov` and their `imp*` twins the
#' MLOmics feature names do not belong to their values in any modality (an audit
#' of co-expression modules, miRNA clusters, genomic adjacency and sex-linked
#' expression; see the data descriptor). Values and sample alignment are intact,
#' so these cohorts serve every prediction task, but their features are named
#' `f00001`, ... Do not interpret them gene by gene; the MLOmics names are in
#' [omicscurated_featuremap] for traceability only.
#'
#' The 32-class pan-cancer dataset (7,963 samples) is not bundled here because
#' its object exceeds hosting file-size limits; it is available in the
#' `curating-omics` `standard` tier and the Zenodo deposit. `omicscurated_manifest`
#' still lists it.
#'
#' `subtype` levels are integer-coded (`subtype_0`, `subtype_1`, ...); their names
#' (PAM50, glioma subtypes, ...) are in [omicscurated_labels], and
#' `loadtask(labels = TRUE)` applies them.
#'
#' @examples
#' data(gsbrca)
#' dim(gsbrca$mrna)
#' table(gsbrca$clinical$subtype)
#' # merge modalities into one wide matrix with modality-prefixed columns:
#' pref <- function(m, tag) { colnames(m) <- paste0(tag, "_", colnames(m)); m }
#' X <- cbind(pref(gsbrca$mrna, "mrna"), pref(gsbrca$methy, "methy"),
#'            pref(gsbrca$cnv, "cnv"))
#' # hold out fold 1:
#' test <- gsbrca$splits$sample_barcode[gsbrca$splits$fold == 1]
#'
#' @name omicscurated-datasets
#' @keywords datasets
NULL

#' @rdname omicscurated-datasets
#' @format NULL
"gsbrca"

#' @rdname omicscurated-datasets
#' @format NULL
"gscoad"

#' @rdname omicscurated-datasets
#' @format NULL
"gsgbm"

#' @rdname omicscurated-datasets
#' @format NULL
"gslgg"

#' @rdname omicscurated-datasets
#' @format NULL
"gsov"

#' @rdname omicscurated-datasets
#' @format NULL
"acc"

#' @rdname omicscurated-datasets
#' @format NULL
"kirp"

#' @rdname omicscurated-datasets
#' @format NULL
"kirc"

#' @rdname omicscurated-datasets
#' @format NULL
"lihc"

#' @rdname omicscurated-datasets
#' @format NULL
"luad"

#' @rdname omicscurated-datasets
#' @format NULL
"lusc"

#' @rdname omicscurated-datasets
#' @format NULL
"prad"

#' @rdname omicscurated-datasets
#' @format NULL
"thca"

#' @rdname omicscurated-datasets
#' @format NULL
"thym"

#' @rdname omicscurated-datasets
#' @format NULL
"impbrca"

#' @rdname omicscurated-datasets
#' @format NULL
"impcoad"

#' @rdname omicscurated-datasets
#' @format NULL
"impgbm"

#' @rdname omicscurated-datasets
#' @format NULL
"implgg"

#' @rdname omicscurated-datasets
#' @format NULL
"impov"

#' Build manifest
#'
#' One row per bundled artifact: `cohort`, `kind` (modality or table), `n_rows`,
#' `n_cols`, `sha256`, and `mlomics_commit`. Lets a benchmark record exactly
#' which curated snapshot it ran on.
#'
#' @format A data frame.
#' @source Written by `09_write.R` in the `curating-omics` pipeline.
#' @name omicscurated_manifest
#' @keywords datasets
"omicscurated_manifest"

#' Task registry
#'
#' The bundled-cohort rows of the curating-omics task registry; see [tasks()].
#'
#' @format A data frame, one row per cohort x task x outcome.
#' @source Written by `11_tasks.R` in the `curating-omics` pipeline.
#' @name omicscurated_tasks
#' @keywords datasets
"omicscurated_tasks"

#' Label names
#'
#' Names of the integer-coded labels: GS-* subtypes from the MLOmics
#' `GS-Subtype labels.xlsx`, Pan-cancer types from TCGA-CDR. `verified` is `TRUE`
#' where the names were checked against biology (BRCA: ESR1 expression; GBM:
#' G-CIMP survival; Pan-cancer: 1:1 with TCGA-CDR types), `NA` where unchecked,
#' and `FALSE` for GS-LGG, whose sheet names contradict survival; those names are
#' withheld (`NA`).
#'
#' @format A data frame: `cohort`, `code`, `name`, `n`, `verified`, `source`.
#' @source Written by `12_labels.R` in the `curating-omics` pipeline.
#' @name omicscurated_labels
#' @keywords datasets
"omicscurated_labels"

#' MLOmics names of anonymised features
#'
#' For the cohorts whose MLOmics feature names are unreliable (see
#' [omicscurated-datasets]): `cohort`, `modality`, `feature` (the neutral id used
#' in the data) and `mlomics_name`. For traceability only: the names do not
#' describe the values.
#'
#' @format A data frame.
#' @source Written by `10_anonymise.R` in the `curating-omics` pipeline.
#' @name omicscurated_featuremap
#' @keywords datasets
"omicscurated_featuremap"
