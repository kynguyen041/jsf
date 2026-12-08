\name{simulate_birth_death}
\alias{simulate_birth_death}
\title{Simulate a linear birth and death process}
\usage{
simulate_birth_death(birth_rate, death_rate, initial = 20L, end_time = 3)
}
\arguments{
  \item{birth_rate}{Birth rate per individual per unit time.}
  \item{death_rate}{Death rate per individual per unit time.}
  \item{initial}{Initial population as a non-negative whole number.}
  \item{end_time}{Time at which to stop the simulation.}
}
\description{
Uses Gillespie's direct method. The total event rate is the population
times the sum of the per-individual rates. At each event the population
changes by one. Zero is an absorbing state.
}
\value{
A data frame with columns \code{time} and \code{population}. It includes
time zero, each event through \code{end_time}, and the final population at
\code{end_time}. Use \code{set.seed()} to reproduce a run.
}
\examples{
set.seed(42)
path <- simulate_birth_death(0.4, 0.25)
plot(population ~ time, data = path, type = "s")
}
