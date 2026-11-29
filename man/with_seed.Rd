\name{with_seed}
\alias{with_seed}
\title{Evaluate code with an optional seed}
\usage{
with_seed(seed, code)
}
\arguments{
\item{seed}{\code{NULL} or a single integer seed.}

\item{code}{Expression to evaluate (evaluated lazily).}
}
\value{
The value of \code{code}.
}
\description{
Internal helper. Evaluates \code{code}, optionally under a fixed random seed, so that seeded random operations do not change the caller's RNG state.
}
\details{
With a non-\code{NULL} \code{seed}, the caller's RNG state is restored when evaluation finishes, even if an error occurs. With \code{seed = NULL}, the caller's normal random-number stream is used.
}
\section{Status}{
Not yet implemented; currently returns \code{NULL}.
}
\keyword{internal}
