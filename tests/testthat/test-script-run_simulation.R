# End-to-end: run simulation/implementation/run_simulation.R as a script,
# in a separate R process from the repo root, on a small slice of the grid.

result_cols <- c("method", "estimate", "se", "status", "message", "scenario",
                 "replication", "seed", "n", "p_m", "p_r", "theta_z", "beta_x")
methods <- c("naive", "approxdist", "nonlogistic", "obsloglik")

run_script <- function(script, env = character()) {
  rscript <- file.path(R.home("bin"), "Rscript")
  withr::with_dir(repo_root, {
    out <- withr::with_envvar(env, system2(rscript, shQuote(script),
                                           stdout = TRUE, stderr = TRUE))
  })
  list(output = out, status = attr(out, "status") %||% 0L)
}

# Run once and share between tests: two scenarios, two replications each.
sim_run <- local({
  cache <- NULL
  function() {
    if (is.null(cache)) {
      out_dir <- file.path(tempdir(), "sim_run_test")
      unlink(out_dir, recursive = TRUE)
      run <- run_script("simulation/implementation/run_simulation.R",
                        c(SIM_SCENARIOS = "1,2", SIM_REPS = "2",
                          SIM_OUTPUT_DIR = out_dir))
      cache <<- c(run, out_dir = out_dir)
    }
    cache
  }
})

skip_if_cannot_run <- function() {
  skip_if_no_sim_code()
  skip_if_not_installed("SAMBA")
  skip_if_not_installed("withr")
}

test_that("run_simulation.R runs to completion", {
  skip_if_cannot_run()
  run <- sim_run()
  expect_equal(run$status, 0L, info = paste(run$output, collapse = "\n"))
  expect_true(any(grepl("Saved scenario_001.csv", run$output)))
  expect_true(any(grepl("Saved scenario_002.csv", run$output)))
})

test_that("it writes one CSV per scenario in the expected format", {
  skip_if_cannot_run()
  run <- sim_run()
  files <- sort(list.files(run$out_dir, pattern = "^scenario_[0-9]{3}[.]csv$"))
  expect_equal(files, c("scenario_001.csv", "scenario_002.csv"))

  res <- read.csv(file.path(run$out_dir, "scenario_001.csv"))
  expect_named(res, result_cols)
  expect_equal(nrow(res), 2 * length(methods))       # 2 reps x 4 methods
  expect_equal(unique(res$method), methods)
  expect_equal(sort(unique(res$replication)), 1:2)
  expect_true(all(res$status %in% c("ok", "error", "invalid")))
  ok <- res[res$status == "ok", ]
  expect_true(all(is.finite(ok$estimate) & ok$se > 0))
})

test_that("scenario settings in the output match the simulation grid", {
  skip_if_cannot_run()
  run <- sim_run()
  env <- new.env()
  capture.output(sys.source(file.path(repo_root, "simulation/implementation/sim_grid.R"),
                            envir = env))
  for (s in 1:2) {
    res <- read.csv(file.path(run$out_dir, sprintf("scenario_%03d.csv", s)))
    g <- env$sim_grid[env$sim_grid$scenario == s, ]
    for (col in c("n", "p_m", "p_r", "theta_z", "beta_x")) {
      expect_true(all(res[[col]] == g[[col]]), info = paste(col, "scenario", s))
    }
    expect_equal(unique(res$seed), 777 + (s - 1) * env$n_reps + 1:2)
  }
})

test_that("a rerun reproduces the committed results in simulation/results", {
  skip_if_cannot_run()
  run <- sim_run()
  committed_file <- file.path(repo_root, "simulation/results/scenario_001.csv")
  skip_if_not(file.exists(committed_file), "No committed results")
  new <- read.csv(file.path(run$out_dir, "scenario_001.csv"))
  old <- read.csv(committed_file)
  old <- old[old$replication %in% 1:2, names(new)]
  rownames(old) <- NULL
  expect_equal(new[, c("method", "replication", "seed", "status")],
               old[, c("method", "replication", "seed", "status")])
  expect_equal(new$estimate, old$estimate, tolerance = 1e-6)
  expect_equal(new$se, old$se, tolerance = 1e-6)
})
