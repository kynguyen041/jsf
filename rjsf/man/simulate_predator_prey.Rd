\name{simulate_predator_prey}
\alias{simulate_predator_prey}
\title{Simulate prey and predator populations with Python JSF}
\usage{
simulate_predator_prey(prey = 50L, predators = 10L, seed = 42L)
}
\arguments{
  \item{prey}{Initial prey population as a non-negative integer.}
  \item{predators}{Initial predator population as a non-negative integer.}
  \item{seed}{A non-negative integer seed for Python's random number generator.}
}
\description{
Passes initial populations, reaction rates, and stoichiometry from R to
the Python Jump-Switch-Flow simulator using reticulate. Both populations
can switch modes at a threshold of 30. The simulation runs for 10 time
units using operator splitting with a time step of 0.01.
}
\value{
A data frame with numeric columns \code{time}, \code{prey},
and \code{predators}, one row per time point returned by JSF.
}
\examples{
\dontrun{
trajectory <- simulate_predator_prey()
head(trajectory)
plot(prey ~ time, data = trajectory, type = "l")
}
}
