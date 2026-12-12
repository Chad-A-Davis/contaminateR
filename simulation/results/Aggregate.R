################################################################################
# Aggregate SAMBA Simulation Results
################################################################################

library(dplyr)
library(readr)
library(purrr)

# Directories
input_dir <- "Chad-A-Davis contaminateR main simulation-results"
output_file <- "results/SAMBA_all_results.csv"

# Expected files
expected_files <- file.path(
  input_dir,
  sprintf("scenario_%03d.csv", 1:243)
)

existing_files <- expected_files[file.exists(expected_files)]
missing_files <- setdiff(expected_files, existing_files)

cat("Files found:", length(existing_files), "/ 243\n")

if (length(missing_files) > 0) {
  warning("Missing files: ",
          paste(basename(missing_files), collapse = ", "))
}

if (length(existing_files) == 0) {
  stop("No scenario files found.")
}

################################################################################
# Combine all scenario files
################################################################################

all_results <- map_dfr(
  existing_files,
  ~ read_csv(.x, show_col_types = FALSE)
)

################################################################################
# Calculate replication-level evaluation quantities
################################################################################

all_results <- all_results %>%
  mutate(
    # True parameter
    true_theta = theta_z,
    
    # Successful estimation
    valid = status == "ok" &
      is.finite(estimate) &
      is.finite(se) &
      se > 0,
    
    # Estimation error
    error = if_else(
      valid,
      estimate - true_theta,
      NA_real_
    ),
    
    # Relative estimation error (%)
    relative_error = if_else(
      valid,
      100 * (estimate - true_theta) / true_theta,
      NA_real_
    ),
    
    # Squared error (used for RMSE)
    squared_error = if_else(
      valid,
      (estimate - true_theta)^2,
      NA_real_
    ),
    
    # 95% confidence interval
    ci_lower = if_else(
      valid,
      estimate - 1.96 * se,
      NA_real_
    ),
    
    ci_upper = if_else(
      valid,
      estimate + 1.96 * se,
      NA_real_
    ),
    
    # 95% CI coverage indicator
    coverage_95 = if_else(
      valid,
      as.integer(ci_lower <= true_theta &
                   ci_upper >= true_theta),
      NA_integer_
    )
  ) %>%
  arrange(scenario, replication, method) %>%
  select(
    scenario, replication, seed,
    n, p_m, p_r, theta_z, beta_x,
    method, status, message,
    estimate, se, true_theta,
    valid, error, relative_error,
    squared_error, ci_lower, ci_upper,
    coverage_95
  )

################################################################################
# Validate
################################################################################

cat("\n========== VALIDATION ==========\n")

cat("Total rows:", nrow(all_results), "/ 194400\n")
cat("Unique scenarios:", n_distinct(all_results$scenario), "/ 243\n")
cat("Unique methods:", n_distinct(all_results$method), "/ 4\n")

cat("\nStatus counts:\n")
print(table(all_results$method, all_results$status, useNA = "ifany"))

# Check duplicates
duplicates <- all_results %>%
  count(scenario, replication, method) %>%
  filter(n > 1)

cat("\nDuplicate scenario-replication-method keys:",
    nrow(duplicates), "\n")

# Check missing combinations
expected_keys <- tidyr::expand_grid(
  scenario = 1:243,
  replication = 1:200,
  method = c("naive", "approxdist", "nonlogistic", "obsloglik")
)

missing_keys <- expected_keys %>%
  anti_join(
    all_results,
    by = c("scenario", "replication", "method")
  )

cat("Missing combinations:", nrow(missing_keys), "\n")

################################################################################
# Save ONE combined file
################################################################################

write_csv(all_results, output_file)

cat("\nSaved:", output_file, "\n")