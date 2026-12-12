library(tidyverse)

# Data
d <- read_csv("SAMBA_all_results.csv", show_col_types = FALSE) %>%
  mutate(
    method = factor(method, levels = c("naive", "approxdist",
                                       "nonlogistic", "obsloglik")))

# Scenario summaries (valid replications only)
# >>> CHANGED: added `Coverage (%)` (and CI width, used only in the tables below)
s <- d %>%
  group_by(n, p_m, p_r, theta_z, beta_x, method) %>%
  summarise(
    RMSE = sqrt(mean((estimate[valid] - theta_z)^2)),
    `Relative bias (%)` = 100 * mean((estimate[valid] - theta_z) / theta_z),
    `Coverage (%)` = 100 * mean(coverage_95[valid]),
    .groups = "drop"
  ) %>%
  pivot_longer(c(RMSE, `Relative bias (%)`, `Coverage (%)`),
               names_to = "metric", values_to = "value") %>%
  mutate(metric = factor(metric,
                         levels = c("RMSE", "Relative bias (%)", "Coverage (%)")))

# 1. FULL FACETED BAR CHARTS
bar_full <- function(m) {
  s %>%
    filter(metric == m) %>%
    ggplot(aes(method, value, fill = method)) +
    geom_col() +
    facet_grid(n + p_m ~ p_r + theta_z, labeller = label_both) +
    labs(title = m, x = NULL, y = m) +
    theme_bw(base_size = 9) +
    theme(legend.position = "none",
          axis.text.x = element_text(angle = 55, hjust = 1))
}

# 2. COMPACT FACETED BAR CHARTS
bar_avg <- function(m, by = "n") {
  s %>%
    filter(metric == m) %>%
    group_by(method, across(all_of(by))) %>%
    summarise(value = mean(value, na.rm = TRUE), .groups = "drop") %>%
    ggplot(aes(method, value, fill = method)) +
    geom_col() +
    facet_wrap(vars(!!sym(by)), labeller = label_both) +
    labs(title = paste(m, "by", by), x = NULL, y = m) +
    theme_bw(base_size = 11) +
    theme(legend.position = "none",
          axis.text.x = element_text(angle = 45, hjust = 1))
}

# 3. LINE GRAPHS: SAMPLE SIZE
line_n <- function(m) {
  s %>%
    filter(metric == m) %>%
    group_by(n, p_m, p_r, method) %>%
    summarise(value = mean(value, na.rm = TRUE), .groups = "drop") %>%
    ggplot(aes(n, value, color = method, group = method)) +
    geom_line(linewidth = 0.8) +
    geom_point(size = 2) +
    facet_grid(p_m ~ p_r, labeller = label_both) +
    scale_x_log10(breaks = c(500, 1000, 5000)) +   # >>> CHANGED: log scale so 500/1000 aren't bunched
    labs(title = m, x = "Sample size", y = m) +
    theme_bw() +
    theme(axis.text.x = element_text(angle = 45, hjust = 1))
}

# 4. LINE GRAPHS: OTHER SIMULATION FACTORS
line_factor <- function(m, x = "p_m", facet = "p_r") {
  s %>%
    filter(metric == m) %>%
    group_by(method, across(all_of(c(x, facet)))) %>%
    summarise(value = mean(value, na.rm = TRUE), .groups = "drop") %>%
    ggplot(aes(.data[[x]], value, color = method, group = method)) +
    geom_line(linewidth = 0.8) +
    geom_point(size = 2) +
    facet_wrap(vars(!!sym(facet)), labeller = label_both) +
    labs(title = m, x = x, y = m) +
    theme_bw()
}

# Reference lines for coverage and bias
# >>> CHANGED: coverage now gets a dashed line at the nominal 95%
reference <- function(p, m) {
  if (m == "Relative bias (%)")
    p <- p + geom_hline(yintercept = 0, linetype = "dashed")
  if (m == "Coverage (%)")
    p <- p + geom_hline(yintercept = 95, linetype = "dashed")
  p
}

# DISPLAY

for (m in levels(s$metric)) {

  # >>> CHANGED: bar charts start at 0, which makes 87% vs 95% coverage look
  # tiny, so coverage is shown with line graphs only.
  if (m != "Coverage (%)") {
    # Full bar charts
    print(reference(bar_full(m), m))

    # Compact bar charts
    for (v in c("n", "p_m", "p_r", "theta_z", "beta_x"))
      print(reference(bar_avg(m, v), m))
  }

  # Sample size trends
  print(reference(line_n(m), m))

  # Miss rate and prevalence trends
  print(reference(line_factor(m, "p_m", "p_r"), m))

  # Disease slope and sensitivity slope trends
  print(reference(line_factor(m, "theta_z", "beta_x"), m))
}


# NEW: coverage by n within theta_z x p_r (the most informative view)

print(
  s %>%
    filter(metric == "Coverage (%)") %>%
    group_by(n, p_r, theta_z, method) %>%
    summarise(value = mean(value), .groups = "drop") %>%
    ggplot(aes(n, value, color = method, group = method)) +
    geom_hline(yintercept = 95, linetype = "dashed") +
    geom_line(linewidth = 0.8) +
    geom_point(size = 2) +
    facet_grid(theta_z ~ p_r, labeller = label_both) +
    scale_x_log10(breaks = c(500, 1000, 5000)) +   # log scale: even spacing
    labs(title = "Coverage (%) by sample size", x = "Sample size (log scale)",
         y = "Coverage (%)") +
    theme_bw() +
    theme(axis.text.x = element_text(angle = 45, hjust = 1),
          panel.spacing = unit(0.8, "lines"))
)


# NEW: failure rates (a replication fails when valid == FALSE)
# "warnings" = replication is valid but the optimizer printed a message

fail_method <- d %>%
  group_by(method) %>%
  summarise(
    replications = n(),
    failures = sum(!valid),
    `Failure rate (%)` = 100 * mean(!valid),
    warnings = sum(!is.na(message) & valid),
    `Warning rate (%)` = 100 * mean(!is.na(message) & valid),
    .groups = "drop"
  )
print(fail_method)

# Where the failures / warnings happen
fail_cond <- d %>%
  group_by(n, p_m, p_r, method) %>%
  summarise(failures = sum(!valid),
            warnings = sum(!is.na(message) & valid),
            replications = n(), .groups = "drop") %>%
  filter(failures > 0 | warnings > 0)
print(fail_cond, n = Inf)


# NEW: master summary table (one row per method, all scenarios pooled)

master <- d %>%
  filter(valid) %>%
  group_by(method) %>%
  summarise(
    `Mean rel. bias (%)` = 100 * mean((estimate - theta_z) / theta_z),
    RMSE = sqrt(mean((estimate - theta_z)^2)),
    `Coverage (%)` = 100 * mean(coverage_95),
    `Mean CI width` = mean(ci_upper - ci_lower),
    .groups = "drop"
  ) %>%
  left_join(select(fail_method, method, `Failure rate (%)`), by = "method") %>%
  mutate(across(where(is.numeric), ~ round(.x, 3)))
print(master)

# Same table split by one simulation factor: change `f` to n, p_m, p_r, theta_z, beta_x
by_factor <- function(f) {
  d %>%
    filter(valid) %>%
    group_by(across(all_of(f)), method) %>%
    summarise(
      `Rel. bias (%)` = 100 * mean((estimate - theta_z) / theta_z),
      RMSE = sqrt(mean((estimate - theta_z)^2)),
      `Coverage (%)` = 100 * mean(coverage_95),
      .groups = "drop"
    ) %>%
    mutate(across(where(is.numeric), ~ round(.x, 2)))
}
print(by_factor("p_r"), n = Inf)
print(by_factor("theta_z"), n = Inf)
