library(rjsf)

compare_birth_death <- function(output) {
    examples <- system.file("examples", package = "rjsf")
    python <- new.env()
    reticulate::source_python(file.path(examples, "birth_death_jsf.py"), envir = python)

    rates <- c(0.10, 0.25, 0.40, 0.55, 0.70)
    comparison <- expand.grid(birth_rate = rates, death_rate = rates)
    initial <- 20L
    end_time <- 3
    runs <- 300L

    set.seed(42)
    for (i in seq_len(nrow(comparison))) {
        birth <- comparison$birth_rate[i]
        death <- comparison$death_rate[i]
        exact <- replicate(runs, {
            path <- simulate_birth_death(birth, death, initial, end_time)
            tail(path$population, 1)
        })
        hybrid <- unlist(python$final_populations(
            birth, death, initial, end_time, runs, seed = 1000L + i
        ))

        comparison$r_mean[i] <- mean(exact)
        comparison$jsf_mean[i] <- mean(hybrid)
        comparison$mc_se[i] <- sqrt((var(exact) + var(hybrid)) / runs)
    }
    comparison$difference <- comparison$jsf_mean - comparison$r_mean

    differences <- matrix(comparison$difference, nrow = length(rates))
    limit <- max(1, abs(differences))
    palette <- colorRampPalette(c("#325e91", "#ffffff", "#a94836"))(101)

    png(output, width = 960, height = 880, res = 120)
    on.exit(dev.off(), add = TRUE)
    par(mar = c(5.5, 5, 5, 2))
    image(rates, rates, differences, col = palette, zlim = c(-limit, limit),
          xlab = "Birth rate", ylab = "Death rate",
          axes = FALSE)
    axis(1, at = rates, labels = sprintf("%.2f", rates))
    axis(2, at = rates, labels = sprintf("%.2f", rates), las = 1)
    box()
    title(main = "Birth–death at time 3")
    mtext("Mean population difference (JSF − R)", side = 3, line = 0.5)
    labels <- sprintf("%+.2f", comparison$difference)
    label_colors <- ifelse(abs(comparison$difference) > 0.7 * limit, "white", "black")
    text(comparison$birth_rate, comparison$death_rate, labels, col = label_colors)
    comparison
}

args <- commandArgs(trailingOnly = TRUE)
output <- if (length(args)) args[1] else "birth-death-comparison.png"
print(compare_birth_death(output), row.names = FALSE, digits = 3)
