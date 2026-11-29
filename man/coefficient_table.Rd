\name{coefficient_table}
\alias{coefficient_table}
\title{Extract a coefficient table from a GLM}
\usage{
coefficient_table(model)
}
\arguments{
\item{model}{A fitted model of class \code{glm}.}
}
\value{
A data frame with one row per coefficient term and columns for the term name, estimate, standard error, and p-value. (Exact column names are to be fixed at implementation.)
}
\description{
Returns the term name, estimate, standard error, and p-value for each coefficient of a fitted GLM.
}
\details{
Handling of aliased (\code{NA}) coefficients is still to be defined before implementation; see the \emph{Open decisions} section.
}
\section{Open decisions}{
Missing-value behavior for aliased terms.
}
\section{Status}{
Not yet implemented; currently returns \code{NULL}.
}
\examples{
\dontrun{
d <- simulate_glm_data(seed = 1)
coefficient_table(stats::glm(y ~ x1 + x2, data = d))
}
}
\seealso{
\code{\link{stability_metrics}}
}
