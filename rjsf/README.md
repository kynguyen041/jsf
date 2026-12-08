# rjsf

My Medium test for the Jump-Switch-Flow R project. I reused the predator–prey
model from the [Quarto example](../example.qmd). The reaction rates are written
in R, JSF runs them in Python through `reticulate`, and the result comes back
as an R data frame.

## Install

With R installed, open it and install `reticulate` once:

```r
install.packages("reticulate", repos = "https://cloud.r-project.org")
```

Then run these commands from the repository root. They install the local copy
of JSF into the same `.venv` used by the Quarto example and tell R which Python
to use.

```sh
.venv/bin/python -m pip install -e .
export RETICULATE_PYTHON="$PWD/.venv/bin/python"
R CMD INSTALL rjsf
```

If Homebrew R hits a macOS linker error while installing `reticulate`, start R
with `SDKROOT=/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk R` and retry
`install.packages()`.

## Try it

Start R from the same terminal. The default run starts with 50 prey and
10 predators. The dashed line in the plot marks the switching threshold.

```r
library(rjsf)

trajectory <- simulate_predator_prey()
head(trajectory)

plot(prey ~ time, data = trajectory, type = "l",
     ylim = range(trajectory$prey, trajectory$predators),
     ylab = "Population")
lines(predators ~ time, data = trajectory, col = "darkorange")
abline(h = 30, lty = 2)
legend("topright", c("Prey", "Predators", "Switching threshold"),
       col = c("black", "darkorange", "black"), lty = c(1, 1, 2))
```

Run the round-trip test from the terminal with
`Rscript rjsf/tests/round-trip.R`.

## Hard test · Birth and death

Each individual gives birth at rate `birth_rate` and dies at rate
`death_rate`. The R simulation uses Gillespie's direct method. It draws a
waiting time for the next event and changes the population by one. Use
`set.seed()` to repeat a run.

```r
set.seed(42)
path <- simulate_birth_death(birth_rate = 0.40, death_rate = 0.25)
plot(population ~ time, data = path, type = "s")
```

I compared 300 independent runs from each simulator for every birth and death
rate pair in the plot. All runs start at 20 individuals and are compared at
time 3. Python JSF uses operator splitting with a step size of 1/64 and a
switching threshold of 30. For JSF I take the last recorded population at or
before time 3, since its final step can run past that time.

![Heatmap of the difference in mean final population](inst/examples/birth-death-comparison.png)

Each cell shows the Python JSF mean minus the exact R mean. Red means JSF
ended with a larger population on average. The differences include Monte
Carlo variation. The script also prints the two means and the Monte Carlo
standard error of their difference for each pair.

To regenerate the plot, install the package as above and run this from the
repository root in the same terminal:

```sh
Rscript rjsf/inst/examples/compare_birth_death.R birth-death-comparison.png
```
