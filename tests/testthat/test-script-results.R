# Checks on the committed full-run output in simulation/results, which the
# summary plots and the Shiny report are built from.

results_dir <- file.path(repo_root, "simulation", "results")

load_all_results <- function() {
  files <- list.files(results_dir, pattern = "^scenario_[0-9]{3}[.]csv$", full.names = TRUE)
  do.call(rbind, lapply(files, read.csv))
}

test_that("there is one results file for every scenario in the grid", {
  skip_if_no_sim_code()
  skip_if_not(dir.exists(results_dir))
  files <- list.files(results_dir, pattern = "^scenario_[0-9]{3}[.]csv$")
  expect_equal(files, sprintf("scenario_%03d.csv", 1:243))
})

test_that("every scenario has 200 replications of all four methods", {
  skip_if_no_sim_code()
  skip_if_not(dir.exists(results_dir))
  res <- load_all_results()
  counts <- table(res$scenario, res$method)
  expect_equal(dim(counts), c(243L, 4L))
  expect_true(all(counts == 200))
  expect_equal(anyDuplicated(res[, c("scenario", "replication", "method")]), 0)
})

test_that("results are well formed", {
  skip_if_no_sim_code()
  skip_if_not(dir.exists(results_dir))
  res <- load_all_results()
  expect_true(all(res$status %in% c("ok", "error", "invalid")))
  ok <- res[res$status == "ok", ]
  expect_true(all(is.finite(ok$estimate) & is.finite(ok$se) & ok$se > 0))
  # Report failure rates so a reviewer can see them in the test output.
  fail <- tapply(res$status != "ok", res$method, mean)
  message("Failure rate by method: ",
          paste(sprintf("%s %.1f%%", names(fail), 100 * fail), collapse = ", "))
  expect_true(all(fail < 0.5))
})

test_that("summary metrics behave as the analysis expects", {
  skip_if_no_sim_code()
  skip_if_not(dir.exists(results_dir))
  res <- load_all_results()
  ok <- res[res$status == "ok", ]
  ok$err <- ok$estimate - ok$theta_z
  ok$covered <- abs(ok$err) <= qnorm(0.975) * ok$se
  rmse <- tapply(ok$err, ok$method, function(e) sqrt(mean(e^2)))
  coverage <- tapply(ok$covered, ok$method, mean)
  bias <- tapply(ok$err / ok$theta_z, ok$method, mean)

  # The naive fit ignores misclassification, so it should be the most biased.
  expect_equal(names(which.max(abs(bias))), "naive")
  # The oracle-sensitivity corrections should be near nominal 95% coverage overall.
  expect_gt(coverage[["nonlogistic"]], 0.85)
  expect_gt(coverage[["approxdist"]], 0.85)
  expect_true(all(is.finite(rmse)))
})
