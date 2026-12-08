library(rjsf)

stopifnot(
    identical(simulate_birth_death(0, 0)$population, c(20, 20)),
    identical(simulate_birth_death(1, 1, initial = 0)$population, c(0, 0)),
    identical(simulate_birth_death(1, 1, end_time = 0)$time, 0)
)

set.seed(42)
births <- simulate_birth_death(0.4, 0)
deaths <- simulate_birth_death(0, 0.4)
stopifnot(
    all(diff(births$population) %in% c(0, 1)),
    all(diff(deaths$population) %in% c(-1, 0)),
    all(deaths$population >= 0),
    tail(births$time, 1) == 3,
    tail(deaths$time, 1) == 3
)
