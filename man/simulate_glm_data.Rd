\name{simulate_glm_data}
\alias{simulate_glm_data}
\title{Simulate data from a generalized linear model}
\usage{
simulate_glm_data(
  n = 200,
  family = c("gaussian", "binomial", "poisson"),
  beta = c(0, 1, -1),
  seed = NULL
)
}
\arguments{
\item{n}{Number of observations (positive integer). Default \code{200}.}

\item{family}{Response distribution: one of \code{"gaussian"}, \code{"binomial"}, or \code{"poisson"}.}

\item{beta}{Numeric vector of true coefficients: intercept first, then one slope per predictor. Default \code{c(0, 1, -1)} (two predictors).}

\item{seed}{Optional integer seed. If \code{NULL} (default), the caller's normal random-number stream is used.}
}
\value{
A data frame suitable for fitting a GLM, with \code{n} rows, response column \code{y}, and predictor columns \code{x1}, \code{x2}, \dots.
}
\description{
Generates a clean dataset with response \code{y} and predictors \code{x1}, \code{x2}, \dots from a GLM with known coefficients. Independent datasets from this function are used to evaluate bias, RMSE, and coverage with \code{\link{known_truth_metrics}}.
}
\details{
\code{beta} supplies the intercept followed by the slopes, so the number of predictors is \code{length(beta) - 1}. Gaussian, binomial, and Poisson responses are generated through their GLM links (identity, logit, and log, respectively). Inputs are validated and results are reproducible when \code{seed} is supplied.

Name truth coefficients to match fitted terms (\code{(Intercept)}, \code{x1}, \code{x2}, \dots) and keep the generating \code{beta} and family in the study configuration.
}
\section{Open decisions}{
The distribution of the predictors (and the Gaussian error variance) is not specified in the contract and should be documented once chosen.
}
\section{Status}{
Not yet implemented; currently returns \code{NULL}.
}
\examples{
\dontrun{
d <- simulate_glm_data(n = 500, family = "poisson", beta = c(0.5, 0.3, -0.2),
                       seed = 1)
stats::glm(y ~ x1 + x2, family = stats::poisson(), data = d)
}
}
\seealso{
\code{\link{run_sensitivity}}, \code{\link{known_truth_metrics}}
}
