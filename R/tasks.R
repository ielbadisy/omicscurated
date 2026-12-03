#' Task registry
#'
#' One row per cohort, task and outcome: which cohort serves classification,
#' regression (age), survival (PFI, OS), clustering or imputation, on how many
#' usable samples, with how many events or classes. Built by `11_tasks.R` of
#' the curating-omics pipeline.
#'
#' @param path `NULL` for the bundled data, or a curating-omics `artifacts`
#'   folder (needs \pkg{arrow}); the folder also holds Pan-cancer and the
#'   standard tier.
#' @param tier `"teaching"` or `"standard"`; used with `path` only.
#' @return A data frame: `cohort`, `slug`, `task`, `outcome`, `n`, `n_events`,
#'   `n_classes`, `min_class_n`, `primary` (the default outcome of its task) and
#'   `feature_names` (`"anonymised"` where the MLOmics names are unreliable).
#' @examples
#' tk <- tasks()
#' tk[tk$task == "survival" & tk$primary, c("cohort", "n", "n_events")]
#' @export
tasks <- function(path = NULL, tier = "teaching") {
  if (is.null(path)) getdata("omicscurated_tasks") else readpq(path, tier, "tasks")
}

#' Load a task-ready view of one cohort
#'
#' Builds the predictor matrix, the outcome and the canonical fold of one
#' registry row of [tasks()], applying the rules the registry counted `n` with:
#' classes smaller than `min_class_n` dropped, survival time > 0, outcome
#' complete (clustering keeps every sample).
#'
#' @param cohort Cohort slug, e.g. `"kirc"` (see [tasks()]).
#' @param task One of `"classification"`, `"regression"`, `"survival"`,
#'   `"clustering"`, `"imputation"`.
#' @param outcome `NULL` for the task's primary outcome (PFI for survival), or
#'   e.g. `"OS"`.
#' @param mods Modalities to bind, in order.
#' @param labels Name the class levels from `omicscurated_labels` where a
#'   verified name exists (codes are kept otherwise).
#' @inheritParams tasks
#' @return A list: `x` (samples x features matrix, columns prefixed by
#'   modality), `y` (factor, numeric, `data.frame(time, status)` or `NULL`),
#'   `fold` (1-5), `id` (sample barcodes), `clinical`, `info` (the registry row).
#' @examples
#' t <- loadtask("kirc", "survival")
#' dim(t$x); head(t$y); table(t$fold)
#' @export
loadtask <- function(cohort, task, outcome = NULL, mods = c("mrna", "mirna", "methy", "cnv"), labels = FALSE,
                     path = NULL, tier = "teaching") {
  r <- tasks(path, tier); r <- r[r$slug == cohort & r$task == task, ]
  r <- if (is.null(outcome)) r[r$primary, ] else r[r$outcome %in% outcome, ]
  if (nrow(r) != 1L)
    stop("no ", task, " task for ", cohort, if (!is.null(outcome)) paste0(" / ", outcome))
  co <- cohortdata(cohort, mods, path, tier)
  ids <- Reduce(intersect, lapply(co$x, rownames))
  pref <- function(m, nm) { m <- m[ids, , drop = FALSE]; colnames(m) <- paste0(nm, "_", colnames(m)); m }
  x <- do.call(cbind, Map(pref, co$x, names(co$x)))
  cli <- co$clinical[match(ids, co$clinical$sample_barcode), ]
  sub <- as.character(cli$subtype)
  surv <- function(e)
    data.frame(time = cli[[paste0(e, ".time")]], status = as.integer(cli[[paste0(e, ".event")]]))
  y <- switch(task,
    classification = { tb <- table(sub); factor(ifelse(sub %in% names(tb)[tb >= r$min_class_n], sub, NA)) },
    regression     = cli$age,
    survival       = surv(r$outcome),
    clustering     = if (r$outcome == "subtype") factor(sub) else surv("PFI"),
    imputation     = NULL)
  keep <- if (is.null(y) || task == "clustering") rep(TRUE, length(ids))
          else if (is.data.frame(y)) stats::complete.cases(y) & y$time > 0 else !is.na(y)
  y <- if (is.data.frame(y)) y[keep, ] else if (is.factor(y)) droplevels(y[keep]) else y[keep]
  if (labels && is.factor(y)) {
    lb <- labelsof(r$cohort, path, tier); nm <- lb$name[match(levels(y), lb$code)]
    levels(y) <- ifelse(is.na(nm), levels(y), nm)
  }
  list(x = x[keep, , drop = FALSE], y = y, id = ids[keep], clinical = cli[keep, ], info = r,
       fold = co$splits$fold[match(ids[keep], co$splits$sample_barcode)])
}

#' One data frame from a task view
#'
#' Outcome columns first (`y`, or `time` and `status`), then `fold`, then the
#' features: the shape formula interfaces expect.
#'
#' @param t A list from [loadtask()].
#' @return A data frame with sample barcodes as row names.
#' @examples
#' df <- taskframe(loadtask("gsbrca", "classification"))
#' df[1:3, 1:4]
#' @export
taskframe <- function(t) {
  y <- if (is.data.frame(t$y)) t$y else if (!is.null(t$y)) data.frame(y = t$y)
  data.frame(c(y, list(fold = t$fold)), t$x, check.names = FALSE, row.names = t$id)
}

#' MCAR mask for the imputation task
#'
#' Each entry is masked independently with probability `rate`; columns are kept
#' with at least two observed values.
#'
#' @param x A numeric matrix.
#' @param rate Missingness probability (MLOmics uses 0.3, 0.5, 0.7).
#' @param seed Random seed.
#' @return A logical matrix the shape of `x`, `TRUE` = masked.
#' @examples
#' x <- loadtask("impbrca", "imputation", mods = "mirna")$x
#' m <- mcarmask(x, 0.3, 1); mean(m)
#' @export
mcarmask <- function(x, rate, seed) {
  set.seed(seed)
  m <- matrix(stats::runif(length(x)) < rate, nrow(x), ncol(x))
  m[, colSums(!m) < 2] <- FALSE
  m
}

getdata <- function(name) {
  e <- new.env()
  suppressWarnings(utils::data(list = name, package = "omicscurated", envir = e))
  if (is.null(e[[name]])) stop(name, " is not bundled; pass `path` to a curating-omics artifacts folder")
  e[[name]]
}

readpq <- function(path, tier, file)
  as.data.frame(arrow::read_parquet(file.path(path, tier, paste0(file, ".parquet"))))

labelsof <- function(cohort, path, tier) {
  lb <- if (is.null(path)) getdata("omicscurated_labels") else readpq(path, tier, "labels")
  lb[lb$cohort == cohort, ]
}

cohortdata <- function(cohort, mods, path, tier) {
  if (is.null(path)) {
    co <- getdata(cohort)
    return(list(x = co[mods], clinical = co$clinical, splits = co$splits))
  }
  x <- lapply(stats::setNames(nm = mods), function(m) {
    d <- readpq(path, tier, paste0(cohort, "_", m)); x <- as.matrix(d[-1]); rownames(x) <- d$sample_barcode; x
  })
  list(x = x, clinical = readpq(path, tier, paste0(cohort, "_clinical")),
       splits = readpq(path, tier, paste0(cohort, "_splits")))
}
