simulate_predator_prey <- function(prey = 50L, predators = 10L, seed = 42L) {
    inputs <- list(prey = prey, predators = predators, seed = seed)
    for (name in names(inputs)) {
        value <- inputs[[name]]
        if (!is.numeric(value) || length(value) != 1L || !is.finite(value) ||
            value < 0 || value > .Machine$integer.max || value != trunc(value)) {
            stop(name, " must be a non-negative integer.", call. = FALSE)
        }
    }

    jsf <- reticulate::import("jsf")
    random <- reticulate::import("random", convert = FALSE)

    rates <- function(population, time) {
        prey <- population[[1L]]
        predators <- population[[2L]]
        c(2 * prey, 1.5 * predators, 0.05 * prey * predators)
    }

    # One row per reaction: prey birth, predator death, and predation.
    stoichiometry <- list(
        nu = list(list(1L, 0L), list(0L, -1L), list(-1L, 1L)),
        nuReactant = list(list(1L, 0L), list(0L, 1L), list(1L, 1L)),
        nuProduct = list(list(2L, 0L), list(0L, 0L), list(0L, 2L)),
        DoDisc = list(1L, 1L)
    )
    config <- list(
        dt = 0.01,
        EnforceDo = list(0L, 0L),
        SwitchingThreshold = list(30L, 30L)
    )

    # Keep this run from changing the random state of other Python code.
    saved_state <- random$getstate()
    on.exit(random$setstate(saved_state), add = TRUE)
    random$seed(as.integer(seed))
    initial_population <- list(as.integer(prey), as.integer(predators))
    result <- jsf$jsf(
        initial_population, rates, stoichiometry, 10,
        config = config, method = "operator-splitting"
    )

    populations <- result[[1L]]
    times <- result[[2L]]
    data.frame(
        time = as.numeric(unlist(times)),
        prey = as.numeric(unlist(populations[[1L]])),
        predators = as.numeric(unlist(populations[[2L]]))
    )
}
