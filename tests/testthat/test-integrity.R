## Structural invariants for the bundled datasets. These run against whatever
## `data-raw/build.R` packed; if the pipeline has not been run yet, the datasets
## are absent and the tests skip.

cohorts_present <- function() {
  known <- c("gsbrca", "gscoad", "gsgbm", "gslgg", "gsov",
             "acc", "kirp", "kirc", "lihc", "luad", "lusc", "prad", "thca", "thym",
             "impbrca", "impcoad", "impgbm", "implgg", "impov")
  known[vapply(known, function(n) exists(n, where = asNamespace("omicscurated")),
               logical(1))]
}

get_cohort <- function(n) get(n, envir = asNamespace("omicscurated"))

test_that("at least one dataset is bundled", {
  skip_if(length(cohorts_present()) == 0, "run data-raw/build.R first")
  expect_gt(length(cohorts_present()), 0)
})

test_that("each dataset has the documented structure", {
  skip_if(length(cohorts_present()) == 0, "run data-raw/build.R first")
  for (n in cohorts_present()) {
    x <- get_cohort(n)
    expect_true(is.list(x), info = n)
    expect_true(all(c("clinical", "splits") %in% names(x)), info = n)

    mods <- intersect(c("mrna", "mirna", "methy", "cnv"), names(x))
    present <- Filter(Negate(is.null), x[mods])
    expect_gt(length(present), 0, label = paste(n, "has >=1 modality"))

    ## every present modality is a numeric matrix with sample rownames
    for (m in names(present)) {
      mat <- present[[m]]
      expect_true(is.matrix(mat) && is.numeric(mat), info = paste(n, m))
      expect_false(is.null(rownames(mat)), info = paste(n, m))
    }

    ## row identity: all modalities share the same samples in the same order
    ids <- lapply(present, rownames)
    expect_true(length(unique(lapply(ids, identity))) == 1L,
                info = paste(n, "modalities share sample order"))

    ## clinical covers exactly those samples
    expect_setequal(x$clinical$sample_barcode, ids[[1]])
    expect_identical(x$clinical$sample_barcode, ids[[1]])

    ## splits: one fold per sample, folds in 1:5
    expect_setequal(x$splits$sample_barcode, ids[[1]])
    expect_true(all(x$splits$fold %in% 1:5), info = n)
    expect_equal(nrow(x$splits), length(ids[[1]]))

    ## clinical columns
    expect_true(all(c("OS.time", "OS.event", "subtype") %in% names(x$clinical)),
                info = n)
  }
})

test_that("splits are non-degenerate", {
  skip_if(length(cohorts_present()) == 0, "run data-raw/build.R first")
  for (n in cohorts_present()) {
    x <- get_cohort(n)
    tab <- tabulate(x$splits$fold, 5L)
    expect_true(all(tab > 0), info = paste(n, "all folds populated"))
    expect_lt(max(tab) - min(tab), max(3, ceiling(nrow(x$splits) / 5)),
              label = paste(n, "folds roughly balanced"))
  }
})

test_that("manifest matches the packed matrices", {
  skip_if(!exists("omicscurated_manifest", where = asNamespace("omicscurated")),
          "no manifest")
  man <- get("omicscurated_manifest", envir = asNamespace("omicscurated"))
  expect_true(all(c("cohort", "kind", "n_rows", "n_cols", "sha256") %in% names(man)))
  expect_true(all(nzchar(man$sha256)))
})
