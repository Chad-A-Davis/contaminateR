# contaminateR <img src="man/figures/Icon.png" align="right" height="139" alt="contaminateR hex sticker" />

## Overview

Missed diagnoses can affect the estimated association between a predictor and disease. We use simulated data to compare three correction methods from the R package SAMBA with a standard logistic regression fitted to recorded disease status. Because we know the true association in each simulation, we can measure how well each method recovers it.

Use the Shiny app to browse study figures or run a small simulation with your own settings. The simulation directory contains the design and scripts used in the study. The original package skeleton in `R/` outlines how to study the effect of contamination in numeric predictors on generalized linear models. [Shiny app](shiny%20app/) · [Simulation directory](simulation/) · [Package skeleton](R/)

## Installation

Clone the repository and open its root directory.

```bash
git clone https://github.com/Chad-A-Davis/contaminateR.git
cd contaminateR
```

To rerun the simulations, install SAMBA from CRAN. [SAMBA on CRAN](https://cran.r-project.org/web/packages/SAMBA/index.html)

```r
install.packages("SAMBA", repos = "https://cloud.r-project.org")
```

## Minimal example

Start with the saved model fits from scenario 122. The example runs in base R. From the repository root, retrieve the CSV from Git history.

```bash
git show 2b6d574df12ba62c56db4f3e39d787e8739b5fa0:simulation/results/scenario_122.csv > scenario_122.csv
```

Read the CSV in R and keep the valid fits.

```r
results <- read.csv("scenario_122.csv")
valid <- subset(
  results,
  status == "ok" & is.finite(estimate) & is.finite(se) & se > 0
)
```

The `theta_z` column gives the true disease-model slope. Use it to calculate the root mean squared error (RMSE) for each method.

```r
aggregate(
  list(RMSE = (valid$estimate - valid$theta_z)^2),
  list(method = valid$method),
  function(squared_error) sqrt(mean(squared_error))
)
```

| Method | RMSE |
| --- | ---: |
| `approxdist` | 0.1398 |
| `naive` | 0.1386 |
| `nonlogistic` | 0.1429 |
| `obsloglik` | 0.1425 |

Smaller RMSE means the estimates tend to be closer to the true slope. Here each method has 200 valid fits. Each dataset has 1,000 observations, with a target disease prevalence of 10%, a marginal false-negative rate of 30%, and both model slopes set to 0.5.

## Simulation Design and Methods

All four methods target the same coefficient, `theta_z`. It describes how the log odds of true disease change when the predictor `Z` increases by one unit.

We use one logistic model to generate true disease status from `Z` and another to model detection among true cases using `X`. The study assumes no selection bias and perfect specificity, so the only errors are missed diagnoses. We set the model intercepts to give the target prevalence and false-negative rate.

We vary sample size, true disease prevalence, the marginal false-negative rate, and the slopes of the disease and sensitivity models. We combine three levels of each factor to make **243 scenarios**, generate **200 independent datasets per scenario**, and fit all four methods to each dataset.

| Method | How it handles misclassification | Sensitivity information supplied |
| --- | --- | --- |
| Naive logistic regression | Regresses recorded disease status on `Z` | None |
| `SAMBA::approxdist()` | Uses an approximate distribution for recorded disease status | True marginal sensitivity, `1 - p_m` |
| `SAMBA::nonlogistic()` | Uses a nonlogistic link that accounts for detection | True individual-level sensitivity |
| `SAMBA::obsloglik()` | Maximizes the observed-data likelihood | True sensitivity-model intercept, held fixed |

For each scenario and method, we report relative bias, RMSE, and 95% Wald interval coverage. Coverage is the proportion of intervals that contain the true slope. We calculate these measures using valid fits and count failed or invalid fits separately.

See the [full simulation design](simulation/simulation_design.pdf) for the factor levels and model equations and the [simulation guide](simulation/README.md#running-the-simulation) for the batch reproduction steps.

## Results

**Relative bias.** In the summary by marginal false-negative rate, naive logistic regression underestimated the disease-model slope. Its relative bias was about −4%, −6%, and −12% at false-negative rates of 15%, 30%, and 60%, respectively. The three SAMBA methods had smaller absolute relative bias in these summaries. [Relative bias by false-negative rate](simulation/plots/relative_bias_by_p_m.png)

**RMSE.** RMSE decreased with sample size for all four methods. At `n = 500`, naive regression and `approxdist()` had similar overall RMSE, and `nonlogistic()` and `obsloglik()` had slightly higher RMSE. At `n = 5,000`, all three SAMBA methods had lower overall RMSE than naive regression. [RMSE by sample size](simulation/plots/rmse_by_n.png)

**Coverage.** At 5% disease prevalence, the four methods generally had close to 95% coverage. At 30% prevalence and a 60% false-negative rate, the contrast was much larger. For `n = 5,000`, coverage was about 40% for naive regression and 80% for `approxdist()`. Coverage for `nonlogistic()` and `obsloglik()` remained close to 95% in that setting. [Coverage by sample size, prevalence, and false-negative rate](simulation/plots/coverage_sample_size.png)

![Coverage of nominal 95% Wald intervals by sample size, disease prevalence, false-negative rate, and method](simulation/plots/coverage_sample_size.png)

## Discussion and Practical Recommendations

| Study conditions | What to consider |
| --- | --- |
| Low disease prevalence and a small sample | Report naive logistic regression as an uncorrected baseline and compare it with a misclassification-corrected fit when sensitivity information is available. At 5% prevalence and `n = 500`, the corrections offered little RMSE improvement in our simulations. [RMSE by sample size and scenario](simulation/plots/rmse_linear_p_r_vs_p_m.png) |
| Substantial underdiagnosis with higher disease prevalence | Consider `nonlogistic()` if you can estimate how detection varies with covariates, or the fixed-intercept version of `obsloglik()` if you can justify a sensitivity-model intercept. These two approaches gave the best coverage in the high-prevalence, high-misclassification settings. |
| A marginal sensitivity estimate is the only validation information available | Consider `approxdist()` as a sensitivity analysis alongside the naive fit. Vary the supplied sensitivity over a plausible range. In our most challenging settings, `approxdist()` improved coverage relative to the naive fit, with coverage still below 95%. |

More observations can narrow intervals around a biased estimate. That helps explain why naive coverage worsened with sample size in several scenarios despite falling RMSE. The simulations supplied the correction methods with true sensitivity information or the true sensitivity-model intercept. In applied work, that information may come from a validation sample or external data, so assess how conclusions change when those inputs are uncertain. These results apply to the simulated setting of perfect specificity and no selection bias.

## Resources and References

- [Simulation design](simulation/simulation_design.pdf) and [reproduction guide](simulation/README.md#running-the-simulation)
- [Full results report](simulation/plots/5430%20Plots%20Compilation%20With%20Refined%20Summary.pdf) and [all simulation figures](simulation/plots/)
- [Shiny app setup and usage](shiny%20app/README.md)
- [SAMBA package documentation](https://cran.r-project.org/package=SAMBA)
- Beesley, L. J., and Mukherjee, B. (2022). Statistical inference for association studies using electronic health records: handling both selection bias and outcome misclassification. *Biometrics*, 78(1), 214–226. [https://doi.org/10.1111/biom.13400](https://doi.org/10.1111/biom.13400)

