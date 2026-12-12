# The Shiny app and the simulation scripts each keep a copy of the same helpers.
# If the copies drift apart, the app would no longer show the simulated results.
test_that("Shiny app helpers match the simulation scripts", {
  skip_if_no_sim_code()
  pairs <- list(
    c("shiny app/R/generate_data.R", "simulation/generation/generate_data.R"),
    c("shiny app/R/fit_models.R", "simulation/models/fit_models.R"),
    c("shiny app/R/sim_grid.R", "simulation/implementation/sim_grid.R")
  )
  for (p in pairs) {
    a <- file.path(repo_root, p[1]); b <- file.path(repo_root, p[2])
    skip_if_not(file.exists(b), paste("missing", p[2]))
    expect_identical(readLines(a, warn = FALSE), readLines(b, warn = FALSE),
                     label = p[1], expected.label = p[2])
  }
})

test_that("simulation grid is the full 3^5 factorial design", {
  skip_if_no_sim_code()
  env <- new.env()
  capture.output(sys.source(file.path(shiny_dir, "R", "sim_grid.R"), envir = env))
  g <- env$sim_grid
  expect_equal(nrow(g), 243)
  expect_named(g, c("scenario", "n", "p_m", "p_r", "theta_z", "beta_x"))
  expect_equal(g$scenario, seq_len(243))
  expect_equal(nrow(unique(g[, -1])), 243)
  expect_equal(sort(unique(g$n)), c(500, 1000, 5000))
  expect_true(all(g$p_m > 0 & g$p_m < 1 & g$p_r > 0 & g$p_r < 1))
})
