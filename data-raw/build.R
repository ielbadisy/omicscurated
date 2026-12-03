## data-raw/build.R --------------------------------------------------------
## Assemble the bundled datasets from the curating-omics pipeline output.
## This script does NOT curate. It reads the Parquet artifacts written by
## `Rscript run_all.R` in the curating-omics repo and packs them into lazy-data
## objects. If a filter or transform needs to change, change it there.
##
## Usage:
##   CURATING_OMICS=/path/to/project-curating-omics Rscript data-raw/build.R
## Defaults to the sibling checkout ../project-curating-omics.

curating_omics <- Sys.getenv(
  "CURATING_OMICS",
  unset = normalizePath(file.path("..", "..", "project-curating-omics"), mustWork = FALSE)
)
tier    <- Sys.getenv("OMICSCURATED_TIER", unset = "teaching")
art_dir <- file.path(curating_omics, "artifacts", tier)

stopifnot(
  "run the curating-omics pipeline first" = dir.exists(art_dir),
  "arrow is needed to read the artifacts" = requireNamespace("arrow", quietly = TRUE)
)

data_dir <- "data"
dir.create(data_dir, showWarnings = FALSE)

## write one lazy-data object to data/<name>.rda (what usethis::use_data does,
## without needing bare symbols)
save_one <- function(name, obj) {
  e <- new.env(parent = emptyenv())
  assign(name, obj, envir = e)
  save(list = name, file = file.path(data_dir, paste0(name, ".rda")),
       envir = e, compress = "xz", version = 3)
}

MODALITIES <- c("mrna", "mirna", "methy", "cnv")

## slug -> object name in the package (identical; listed so the build fails
## loudly on an unexpected cohort)
SLUGS <- c("pancancer", "gsbrca", "gscoad", "gsgbm", "gslgg", "gsov",
           "acc", "kirp", "kirc", "lihc", "luad", "lusc", "prad", "thca", "thym",
           "impbrca", "impcoad", "impgbm", "implgg", "impov")

## Pan-cancer (7,963 samples) packs to a ~200 MB .rda, past GitHub's 100 MB
## per-file limit, and it is a different task (32-class tumour of origin) from
## the subtype/survival/clustering cohorts the tutorials use. It is NOT bundled;
## it stays in the curating-omics `standard` tier and the Zenodo deposit.
## Set OMICSCURATED_KEEP_PANCANCER=1 to include it in a private local build.
if (!nzchar(Sys.getenv("OMICSCURATED_KEEP_PANCANCER"))) {
  SLUGS <- setdiff(SLUGS, "pancancer")
}

pq <- function(...) {
  p <- file.path(art_dir, paste0(..., ".parquet"))
  if (!file.exists(p)) return(NULL)
  as.data.frame(arrow::read_parquet(p))
}

## a matrix artifact carries a `sample_barcode` key column; restore rownames
as_matrix <- function(df) {
  if (is.null(df)) return(NULL)
  rn <- df$sample_barcode
  m  <- as.matrix(df[, setdiff(names(df), "sample_barcode"), drop = FALSE])
  rownames(m) <- rn
  m
}

assemble <- function(slug) {
  mods <- lapply(MODALITIES, function(m) as_matrix(pq(slug, "_", m)))
  names(mods) <- MODALITIES
  if (all(vapply(mods, is.null, logical(1)))) return(NULL)
  out <- c(
    mods,
    list(
      clinical = pq(slug, "_clinical"),
      splits   = pq(slug, "_splits")
    )
  )
  miss <- pq(slug, "_missingness")
  if (!is.null(miss)) out$missingness <- miss
  out
}

built <- character(0)
for (slug in SLUGS) {
  obj <- assemble(slug)
  if (is.null(obj)) { message("skip (no artifacts): ", slug); next }
  save_one(slug, obj)
  built <- c(built, slug)
}

manifest_path <- file.path(art_dir, "manifest.parquet")
if (file.exists(manifest_path)) {
  save_one("omicscurated_manifest", as.data.frame(arrow::read_parquet(manifest_path)))
}

## task registry (bundled cohorts only), label names, MLOmics names of anonymised features
tb <- c(omicscurated_tasks = "tasks", omicscurated_labels = "labels", omicscurated_featuremap = "feature_map")
for (k in names(tb)) {
  d <- pq(tb[[k]])
  if (k == "omicscurated_tasks") d <- d[d$slug %in% built, ]
  if (k != "omicscurated_tasks") d <- d[tolower(gsub("[^A-Za-z0-9]", "", d$cohort)) %in% built, ]
  save_one(k, d)
}

message("\nbuilt ", length(built), " datasets: ", paste(built, collapse = ", "))
message("tier: ", tier, "   source: ", art_dir)
