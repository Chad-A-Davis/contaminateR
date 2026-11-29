\name{plot.contaminateR_result}
\alias{plot.contaminateR_result}
\title{Plot coefficient changes across contamination scenarios}
\usage{
\method{plot}{contaminateR_result}(x, term = NULL, ...)
}
\arguments{
\item{x}{An object of class \code{contaminateR_result}, from \code{\link{run_sensitivity}}.}

\item{term}{Character string naming the coefficient term to plot. Defaults to the first term (\code{NULL}).}

\item{...}{Further arguments passed to the underlying plotting function.}
}
\value{
\code{x}, invisibly, after drawing the plot.
}
\description{
Visualizes the absolute change in a coefficient across the contamination scenarios of a sensitivity study, for one term.
}
\details{
Scenarios are labelled clearly by contamination method, proportion, and magnitude. How missing metrics and failed refits are displayed is still to be decided.
}
\section{Status}{
Not yet implemented; currently returns \code{NULL}.
}
\examples{
\dontrun{
res <- run_sensitivity(y ~ x1 + x2, data = simulate_glm_data(seed = 1),
                       columns = "x1", seed = 1)
plot(res)                # first term
plot(res, term = "x2")
}
}
\seealso{
\code{\link{run_sensitivity}}
}
