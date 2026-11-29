\name{contaminate_data}
\alias{contaminate_data}
\title{Contaminate predictor columns of a data frame}
\usage{
contaminate_data(
  data,
  columns,
  method = c("gaussian", "uniform", "bias"),
  proportion = 0.1,
  magnitude = 1,
  seed = NULL
)
}
\arguments{
\item{data}{A data frame.}

\item{columns}{Character vector of names of numeric predictor columns in \code{data} to contaminate.}

\item{method}{Contamination method: one of \code{"gaussian"}, \code{"uniform"}, or \code{"bias"}. Defaults to \code{"gaussian"}.}

\item{proportion}{Proportion of rows to contaminate, a number in \eqn{[0, 1]}. Default \code{0.1}.}

\item{magnitude}{Size of the contamination, in the original data units; its meaning depends on \code{method} (see Details). Default \code{1}.}

\item{seed}{Optional integer seed. If \code{NULL} (default), the caller's normal random-number stream is used.}
}
\value{
A data frame with the same shape (rows, columns, column order) as \code{data}, in which only the selected values of \code{columns} differ.
}
\description{
Copies \code{data} and perturbs selected numeric predictor columns in a random subset of rows, leaving every other value untouched. Used by \code{\link{run_sensitivity}} to build each contamination scenario.
}
\details{
\code{floor(nrow(data) * proportion)} rows are selected without replacement. The same selected rows are contaminated in every column listed in \code{columns}. All perturbations are in the original units of the predictors. The \code{magnitude} argument is interpreted by \code{method}:
\describe{
  \item{\code{"gaussian"}}{Gaussian noise; \code{magnitude} is the standard deviation.}
  \item{\code{"uniform"}}{Uniform noise; \code{magnitude} is the half-width of the noise interval.}
  \item{\code{"bias"}}{A fixed positive shift of size \code{magnitude}.}
}
Inputs are validated with \code{check_number()}. Results are reproducible when \code{seed} is supplied, and the caller's random-number stream is left unchanged (see \code{with_seed()}).
}
\section{Status}{
Not yet implemented; the function currently returns \code{NULL}.
}
\examples{
\dontrun{
d <- simulate_glm_data(n = 100, seed = 1)
# Add N(0, 0.5^2) noise to x1 and x2 in a tenth of the rows
dc <- contaminate_data(d, columns = c("x1", "x2"), method = "gaussian",
                       proportion = 0.1, magnitude = 0.5, seed = 42)
# Shift x1 upward by 2 units in a quarter of the rows
contaminate_data(d, "x1", method = "bias", proportion = 0.25, magnitude = 2)
}
}
\seealso{
\code{\link{run_sensitivity}}, \code{\link{simulate_glm_data}}
}
