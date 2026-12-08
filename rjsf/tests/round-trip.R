library(rjsf)

trajectory <- simulate_predator_prey()
stopifnot(
    is.data.frame(trajectory),
    identical(names(trajectory), c("time", "prey", "predators")),
    all(vapply(trajectory, is.numeric, logical(1))),
    trajectory$time[1L] == 0,
    trajectory$prey[1L] == 50,
    trajectory$predators[1L] == 10,
    tail(trajectory$time, 1L) >= 9.99,
    all(diff(trajectory$time) >= 0),
    identical(trajectory, simulate_predator_prey())
)
