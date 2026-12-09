# The working simulation code lives outside R/ (in "shiny app/R" and
# "simulation/"), so it is sourced here instead of loaded from the package.
# Tests that need it call skip_if_no_sim_code() first, so they skip cleanly
# when the folder is not present (for example inside R CMD check).

repo_root <- normalizePath(testthat::test_path("..", ".."), mustWork = FALSE)
shiny_dir <- file.path(repo_root, "shiny app")

sim_env <- new.env()
sim_code_found <- file.exists(file.path(shiny_dir, "R", "generate_data.R")) &&
  file.exists(file.path(shiny_dir, "R", "fit_models.R"))

if (sim_code_found) {
  sys.source(file.path(shiny_dir, "R", "generate_data.R"), envir = sim_env)
  sys.source(file.path(shiny_dir, "R", "fit_models.R"), envir = sim_env)
}

skip_if_no_sim_code <- function() {
  testthat::skip_if_not(sim_code_found, "Simulation source files not found")
}

calibrate_intercept <- function(...) sim_env$calibrate_intercept(...)
generate_data <- function(...) sim_env$generate_data(...)
fit_models <- function(...) sim_env$fit_models(...)

# Marginal P(Y = 1) for logit(P) = intercept + slope * N(0, 1).
marginal_prob <- function(intercept, slope) {
  integrate(function(x) plogis(intercept + slope * x) * dnorm(x),
            lower = -Inf, upper = Inf, rel.tol = 1e-10)$value
}
