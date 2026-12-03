test_that("every bundled registry row loads with the registered n", {
  r <- tasks()
  for (i in seq_len(nrow(r))) {
    t <- loadtask(r$slug[i], r$task[i], if (is.na(r$outcome[i])) NULL else r$outcome[i])
    expect_equal(nrow(t$x), length(t$fold), info = r$slug[i])
    expect_true(all(t$fold %in% 1:5), info = r$slug[i])
    expect_false(anyNA(t$x), info = r$slug[i])
    if (r$task[i] != "clustering") expect_equal(nrow(t$x), r$n[i], info = paste(r$slug[i], r$task[i]))
  }
})

test_that("outcomes have the documented type", {
  expect_s3_class(loadtask("gsbrca", "classification")$y, "factor")
  expect_type(loadtask("kirc", "regression")$y, "double")
  s <- loadtask("kirc", "survival")$y
  expect_named(s, c("time", "status")); expect_true(all(s$time > 0))
  expect_null(loadtask("impov", "imputation")$y)
  expect_equal(loadtask("kirc", "survival")$info$outcome, "PFI")
  expect_equal(loadtask("kirc", "survival", "OS")$info$outcome, "OS")
})

test_that("small classes are dropped and labels apply only where verified", {
  expect_false("subtype_3" %in% levels(loadtask("gscoad", "classification")$y))
  expect_setequal(levels(loadtask("gsbrca", "classification", labels = TRUE)$y),
                  c("LumA", "Her2", "LumB", "Normal", "Basal"))
  expect_true(all(grepl("^subtype_", levels(loadtask("gslgg", "classification", labels = TRUE)$y))))
})

test_that("anonymised cohorts carry neutral feature ids", {
  for (s in c("impgbm", "implgg", "impov"))
    expect_true(all(grepl("_f[0-9]{5}$", colnames(loadtask(s, "imputation", mods = "mrna")$x))), info = s)
  expect_true(all(grepl("_f[0-9]{5}$", colnames(loadtask("gsgbm", "clustering")$x))))
  expect_false(any(grepl("_f[0-9]{5}$", colnames(loadtask("kirc", "clustering")$x))))
})

test_that("taskframe puts outcome and fold first; mcarmask keeps two observed per column", {
  df <- taskframe(loadtask("kirc", "survival", mods = "mirna"))
  expect_identical(names(df)[1:3], c("time", "status", "fold"))
  x <- loadtask("impbrca", "imputation", mods = "mirna")$x; m <- mcarmask(x, 0.7, 1)
  expect_true(all(colSums(!m) >= 2)); expect_equal(mean(m), 0.7, tolerance = 0.02)
  expect_error(loadtask("pancancer", "classification"), "not bundled|no classification")
})
