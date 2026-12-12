# Pull only the helper definitions out of app.R (sourcing the whole file would
# launch the app) and evaluate them with shiny/ggplot2 available.
load_app_helpers <- function() {
  exprs <- parse(file.path(shiny_dir, "app.R"), keep.source = FALSE)
  wanted <- c("methods", "short_labels", "method_cols",
              "plot_theme", "render_figure", "figure_slot")
  env <- new.env(parent = globalenv())
  for (e in exprs) {
    if (is.call(e) && identical(e[[1]], as.name("<-")) &&
        as.character(e[[2]]) %in% wanted) {
      eval(e, env)
    }
  }
  env
}

test_that("method constants are consistent with fit_models output", {
  skip_if_no_sim_code()
  skip_if_not_installed("shiny")
  h <- load_app_helpers()
  expect_equal(h$methods, c("naive", "approxdist", "nonlogistic", "obsloglik"))
  expect_setequal(names(h$method_cols), h$methods)
  expect_setequal(names(h$short_labels), h$methods)
})

test_that("plot_theme returns a ggplot2 theme", {
  skip_if_no_sim_code()
  skip_if_not_installed("ggplot2")
  library(ggplot2)
  h <- load_app_helpers()
  expect_s3_class(h$plot_theme(), "theme")
})

test_that("render_figure shows an image when the file exists, else a placeholder", {
  skip_if_no_sim_code()
  skip_if_not_installed("shiny")
  skip_if_not_installed("withr")
  library(shiny)
  h <- load_app_helpers()
  withr::local_dir(shiny_dir)

  img <- h$render_figure("coverage_pr.png", "Coverage")
  expect_equal(img$name, "img")
  expect_equal(img$attribs$src, "figures/coverage_pr.png")
  expect_equal(img$attribs$alt, "Coverage")

  missing <- h$render_figure("does_not_exist.png", "Missing")
  html <- as.character(missing)
  expect_match(html, "figure-placeholder")
  expect_match(html, "does_not_exist.png")
})

test_that("figures referenced in app.R exist in www/figures", {
  skip_if_no_sim_code()
  src <- paste(readLines(file.path(shiny_dir, "app.R"), warn = FALSE), collapse = "\n")
  refs <- unique(regmatches(src, gregexpr("[A-Za-z0-9_]+[.]png", src))[[1]])
  expect_gt(length(refs), 0)
  missing <- refs[!file.exists(file.path(shiny_dir, "www", "figures", refs))]
  expect_length(missing, 0)
})

test_that("figure_slot builds tabs for named file vectors", {
  skip_if_no_sim_code()
  skip_if_not_installed("shiny")
  skip_if_not_installed("withr")
  library(shiny)
  h <- load_app_helpers()
  withr::local_dir(shiny_dir)

  single <- as.character(h$figure_slot("coverage_pr.png", "Coverage", "desc"))
  expect_match(single, "Coverage")
  expect_no_match(single, "nav-tabs")

  tabbed <- as.character(h$figure_slot(
    c(Linear = "rmse_by_n.png", Log = "coverage_sample_size_log.png"),
    "RMSE", "desc"))
  expect_match(tabbed, "nav-tabs")
  expect_match(tabbed, "Linear")
  expect_match(tabbed, "Log")
})
