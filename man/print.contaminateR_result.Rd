\name{print.contaminateR_result}
\alias{print.contaminateR_result}
\title{Print a contaminateR result}
\usage{
\method{print}{contaminateR_result}(x, ...)
}
\arguments{
\item{x}{An object of class \code{contaminateR_result}, from \code{\link{run_sensitivity}}.}

\item{...}{Further arguments passed to or from other methods (currently unused).}
}
\value{
\code{x}, invisibly (standard print-method convention).
}
\description{
Prints a short summary of a sensitivity study, including the number of refits attempted and the number that produced warnings or errors.
}
\section{Status}{
Not yet implemented; currently returns \code{NULL}.
}
\seealso{
\code{\link{run_sensitivity}}
}
