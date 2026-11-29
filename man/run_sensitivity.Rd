\name{run_sensitivity}
\alias{run_sensitivity}
\title{Run a contamination sensitivity study}
\usage{
run_sensitivity(
  formula,
  data,
  columns,
  family = stats::gaussian(),
  methods = c("gaussian", "uniform", "bias"),
  proportions = c(0, 0.1, 0.25),
  magnitudes = c(0.5, 1),
  repetitions = 10,
  alpha = 0.05,
  seed = NULL,
  truth = NULL
)
}
\arguments{
\item{formula}{A model formula.}

\item{data}{A data frame containing the variables in \code{formula}.}

\item{columns}{Character vector of numeric predictor columns to contaminate.}

\item{family}{A GLM family object, as for \code{\link[stats]{glm}}. Default \code{stats::gaussian()}.}

\item{methods}{Contamination methods; any of \code{"gaussian"}, \code{"uniform"}, \code{"bias"}.}

\item{proportions}{Numeric vector of row proportions to contaminate, each in \eqn{[0, 1]}. Default \code{c(0, 0.1, 0.25)}.}

\item{magnitudes}{Numeric vector of contamination magnitudes in original data units. Default \code{c(0.5, 1)}.}

\item{repetitions}{Number of contaminate-and-refit repetitions per scenario. Default \code{10}.}

\item{alpha}{Significance level used for significance-flip metrics. Default \code{0.05}.}

\item{seed}{Optional integer seed for reproducibility.}

\item{truth}{Optional named numeric vector of true coefficients (names matching fitted terms, e.g. \code{(Intercept)}, \code{x1}), retained in \code{settings} for simulation evaluation. Default \code{NULL}.}
}
\value{
An object of class \code{contaminateR_result}, a list with components:
\describe{
  \item{\code{reference}}{The clean reference GLM fit.}
  \item{\code{scenarios}}{The contamination scenario grid and the record of refits, including any warnings or errors.}
  \item{\code{metrics}}{Stability metrics for each refit.}
  \item{\code{settings}}{The study configuration (family, formula, columns, alpha, seed, \code{truth}, ...).}
}
}
\description{
Fits a reference GLM to the clean data, builds a grid of contamination scenarios, refits the model repeatedly under each scenario, and collects coefficient-stability metrics relative to the clean reference fit.
}
\details{
Each scenario is a combination of contamination \code{methods}, \code{proportions}, and \code{magnitudes}; each is applied with \code{\link{contaminate_data}} and refit \code{repetitions} times. Warnings and errors raised by individual refits are recorded rather than propagated, so one failed refit does not discard the whole study.

This function studies \strong{one} dataset. Repeated contaminations of a single dataset measure conditional sensitivity; they are not independent simulation replicates and must not be used to assess coverage. Independent clean datasets belong in an outer simulation study, whose fits can be summarized with \code{\link{known_truth_metrics}}.

Stability metrics (see \code{\link{stability_metrics}}) are always computed against the clean reference fit, whether \code{data} is real or simulated. If \code{truth} is supplied it is only stored in the \code{settings} component for later evaluation; truth is never estimated from real data.
}
\section{Status}{
Not yet implemented; currently returns \code{NULL}.
}
\examples{
\dontrun{
d <- simulate_glm_data(n = 200, family = "binomial", seed = 1)
res <- run_sensitivity(y ~ x1 + x2, data = d, columns = c("x1", "x2"),
                       family = stats::binomial(), repetitions = 20,
                       seed = 123, truth = c("(Intercept)" = 0, x1 = 1, x2 = -1))
res
plot(res, term = "x1")
}
}
\seealso{
\code{\link{contaminate_data}}, \code{\link{stability_metrics}}, \code{\link{known_truth_metrics}}, \code{\link{plot.contaminateR_result}}
}
