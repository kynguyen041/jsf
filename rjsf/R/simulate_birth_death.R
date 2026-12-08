simulate_birth_death <- function(birth_rate, death_rate, initial = 20L, end_time = 3) {
    inputs <- list(birth_rate = birth_rate, death_rate = death_rate,
                   initial = initial, end_time = end_time)
    for (name in names(inputs)) {
        value <- inputs[[name]]
        if (!is.numeric(value) || length(value) != 1L ||
            !is.finite(value) || value < 0) {
            stop(name, " must be a finite, non-negative number.", call. = FALSE)
        }
    }
    if (initial != floor(initial)) {
        stop("initial must be a whole number.", call. = FALSE)
    }

    time <- 0
    population <- as.double(initial)
    times <- time
    counts <- population
    total_rate <- birth_rate + death_rate

    while (time < end_time && population > 0 && total_rate > 0) {
        event_rate <- population * total_rate
        if (!is.finite(event_rate)) {
            stop("The total event rate is too large.", call. = FALSE)
        }

        next_time <- time + stats::rexp(1, rate = event_rate)
        if (next_time > end_time) {
            break
        }
        if (next_time <= time) {
            stop("The waiting time is below numerical precision.", call. = FALSE)
        }

        if (stats::runif(1) < birth_rate / total_rate) {
            population <- population + 1
        } else {
            population <- population - 1
        }
        time <- next_time
        times <- c(times, time)
        counts <- c(counts, population)
    }

    if (time < end_time) {
        times <- c(times, end_time)
        counts <- c(counts, population)
    }

    data.frame(time = times, population = counts)
}
