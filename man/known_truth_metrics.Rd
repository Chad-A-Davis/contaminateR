\name{known_truth_metrics}
\alias{known_truth_metrics}
\title{Known-truth performance metrics across simulated datasets}
\usage{
known_truth_metrics(fits, truth, conf_level = 0.95)
}
\arguments{
\item{fits}{A list of GLM fits, one per independent simulated dataset, all under the same scenario.}

\item{truth}{Named numeric vector of true coefficients; names must match the fit terms (e.g. \code{(Intercept)}, \code{x1}).}

\item{conf_level}{Confidence level for coverage. Default \code{0.95}.}
}
\value{
A data frame with one summary row per term, including bias, RMSE, coverage, and the number of usable replicates.
}
\description{
Summarizes per-term bias, root mean squared error (RMSE), and confidence-interval coverage for GLM fits to independent simulated datasets generated under one scenario, given the true coefficients.
}
\details{
\code{fits} must come from \strong{independent} simulated datasets (see \code{\link{simulate_glm_data}}). Repeated contaminations of a single dataset measure conditional sensitivity and must not be presented as independent replicates for coverage.

Confidence intervals follow a family-appropriate inference convention, to be documented at implementation. Treatment of failed fits, aliased terms, and unavailable confidence intervals is likewise still to be defined; the number of usable replicates is reported for each term.
}
\section{Status}{
Not yet implemented; currently returns \code{NULL}.
}
\examples{
\dontrun{
truth <- c("(Intercept)" = 0, x1 = 1, x2 = -1)
fits <- lapply(1:200, function(i) {
  stats::glm(y ~ x1 + x2, data = simulate_glm_data(seed = i))
})
known_truth_metrics(fits, truth, conf_level = 0.95)
}
}
\seealso{
\code{\link{simulate_glm_data}}, \code{\link{run_sensitivity}}
}
