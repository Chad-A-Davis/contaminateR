\name{stability_metrics}
\alias{stability_metrics}
\title{Coefficient stability metrics relative to a reference fit}
\usage{
stability_metrics(reference, fitted, alpha = 0.05)
}
\arguments{
\item{reference}{The clean reference GLM fit.}

\item{fitted}{A GLM refit (for example, under contamination) to compare with \code{reference}.}

\item{alpha}{Significance level for significance flips. Default \code{0.05}.}
}
\value{
A data frame with one row per coefficient term of \code{reference}.
}
\description{
Aligns the coefficient terms of a refitted model with those of a reference model and quantifies how much each coefficient changed.
}
\details{
Terms are aligned using the \emph{reference} model's coefficient names. For each term the following are computed:
\itemize{
  \item the signed and absolute change in the estimate;
  \item the signed and absolute change divided by the reference standard error;
  \item the ratio of the refit standard error to the reference standard error;
  \item whether statistical significance at level \code{alpha} flipped between the reference and refit.
}
}
\section{Open decisions}{
To be defined before implementation: values returned for aliased terms (and for terms absent from \code{fitted}), and for ratios with a zero reference standard error.
}
\section{Status}{
Not yet implemented; currently returns \code{NULL}.
}
\examples{
\dontrun{
d  <- simulate_glm_data(seed = 1)
dc <- contaminate_data(d, "x1", "gaussian", proportion = 0.2, seed = 2)
stability_metrics(stats::glm(y ~ x1 + x2, data = d),
                  stats::glm(y ~ x1 + x2, data = dc))
}
}
\seealso{
\code{\link{coefficient_table}}, \code{\link{run_sensitivity}}
}
