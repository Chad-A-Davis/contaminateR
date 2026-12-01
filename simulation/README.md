# SAMBA Misclassification Simulation Study

## Overview

This simulation study evaluates the performance of statistical methods for correcting outcome misclassification in logistic regression. Specifically, we investigate how sample size, disease prevalence, false-negative rate, disease association strength, and covariate effects on sensitivity influence estimation and inference for the true disease-model regression coefficient.

Three misclassification correction methods implemented in the SAMBA R package are compared against a naive logistic regression model that ignores outcome misclassification.

The study assumes no selection bias and perfect specificity. Consequently, outcome misclassification occurs exclusively through false negatives.

## Data-generating process

Each simulated dataset contains:

- `D`: True binary disease status.
- `Dstar`: Observed binary disease status.
- `Z`: Covariate associated with true disease status.
- `X`: Covariate associated with disease detection sensitivity.
- `c_X`: Individual-level sensitivity.

The covariates X and Z are independently generated from standard normal distributions. True disease status follows a logistic regression model conditional on Z. Among truly diseased individuals, detection sensitivity follows a logistic regression model conditional on X.

The disease-model and sensitivity-model intercepts are calibrated to achieve the specified marginal disease prevalence and false-negative rate.

The primary parameter of interest is the disease-model slope, theta_z, representing the log odds ratio associated with a one-unit increase in Z.

See [simulation_design.pdf](simulation_design.pdf) for the complete mathematical specification.

## Simulation design

The study uses a full factorial design with five manipulated factors.

| Factor | Parameter | Levels |
|---|---|---|
| Sample size | n | 500, 1000, 5000 |
| Marginal false-negative rate | p_m | 0.15, 0.30, 0.60 |
| True disease prevalence | p_r | 0.05, 0.10, 0.30 |
| Disease-model slope | theta_z | 0.1, 0.5, 1 |
| Sensitivity-model slope | beta_x | 0.1, 0.5, 1 |

The complete design consists of:

- 243 simulation conditions.
- 200 replications per condition.
- 48,600 independently simulated datasets.
- Four estimation methods per dataset.
- 194,400 planned method-level result records, including unsuccessful fits.

## Estimation methods

Four methods are fitted to each simulated dataset:

| Method | Description | Sensitivity information |
|---|---|---|
| Naive logistic regression | Standard logistic regression of observed disease status on Z | None |
| `SAMBA::approxdist()` | Approximate-distribution correction method | True marginal sensitivity |
| `SAMBA::nonlogistic()` | Nonlogistic correction method | True individual-level sensitivity |
| `SAMBA::obsloglik()` | Observed-data likelihood method | True sensitivity-model intercept |

All four methods target the same disease-model slope.

The corrected methods receive different forms of true sensitivity information. Accordingly, their performance should be interpreted in light of these information assumptions rather than as a comparison of fully uninformed estimation procedures.

## Performance measures

Estimation and inference performance are evaluated using:

- Relative bias (%).
- Root mean squared error (RMSE).
- Empirical coverage of nominal 95% Wald confidence intervals.
- Model-fitting failures and invalid estimates.

Each method-level result contains an estimated coefficient, standard error, fit status, and diagnostic message where available.

Fit statuses include:

- `ok`: A finite estimate and finite, positive standard error were obtained.
- `error`: Model fitting produced an error.
- `invalid`: Parameter extraction failed or produced an inadmissible result.

An `ok` status does not necessarily guarantee optimizer convergence. Diagnostic warnings should also be considered when interpreting results.

## Dependencies

The simulation is written in R and requires the SAMBA package for the misclassification correction methods.

Install the dependency before running the simulation:

```r
install.packages("SAMBA")
```

The simulation runner, grid construction, and visible model-fitting code otherwise use base R functions.

For reproducibility, record the R version and installed package versions when executing the study:

```r
sessionInfo()
packageVersion("SAMBA")
```

## Running the simulation

Set the working directory to the repository root.

Execute the simulation from R:

```r
source("simulation/implementation/run_simulation.R")
```

Alternatively, run the following command from the repository root:

```bash
Rscript simulation/implementation/run_simulation.R
```

The current simulation runner selects all 243 conditions and 200 replications per condition.

For preliminary testing, temporarily restrict the scenario and replication indices before executing the full simulation.

## Reproducibility

Each dataset is generated using a deterministic random seed:

```r
seed <- 777 + (condition$scenario - 1) * n_reps + rep
```

The seed, scenario identifier, replication identifier, and manipulated factor values are stored with each method-level result.

Results are written separately for each simulation condition using filenames such as:

- `scenario_001.csv`
- `scenario_002.csv`
- `scenario_243.csv`

The current runner writes these files to `simulation/results/`.

## Directory structure

- `generation/`: Data-generating functions and intercept calibration.
- `implementation/`: Simulation grid and execution scripts.
- `models/`: Model-fitting and parameter extraction functions.
- `plots/`: Simulation performance visualizations.
- `results/`: Previously generated simulation results.
- `simulation_design.pdf`: Detailed methodological specification.

## Interactive research companion

The repository also includes a Shiny application for exploring the simulation design, study results, and interactive model fitting.

See the [Shiny application README](../shiny%20app/README.md) for installation and usage instructions.
