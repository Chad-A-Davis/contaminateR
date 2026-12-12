\name{check_number}
\alias{check_number}
\title{Validate a numeric scalar}
\usage{
check_number(x, name, lower = -Inf, upper = Inf, integer = FALSE)
}
\arguments{
\item{x}{Value to check.}

\item{name}{Character string naming the argument, used in error messages.}

\item{lower, upper}{Inclusive lower and upper bounds. Defaults \code{-Inf} and \code{Inf}.}

\item{integer}{Logical; if \code{TRUE}, \code{x} must be a whole number.}
}
\value{
Called for validation; on success it is intended to return \code{x} invisibly (to be confirmed at implementation).
}
\description{
Internal helper. Checks that \code{x} is a single finite number within inclusive bounds, optionally requiring it to be an integer value, and signals an informative error otherwise.
}
\section{Status}{
Not yet implemented; currently returns \code{NULL}.
}
\keyword{internal}
