# GSoC test solutions for Jump-Switch-Flow

## Easy — Quarto example

[example.qmd](../example.qmd) runs a predator–prey simulation in Python and
plots both populations with the switching threshold.

From the repository root, with Quarto installed:

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -e . jupyter matplotlib
QUARTO_PYTHON="$PWD/.venv/bin/python" quarto render example.qmd
```

## Medium — Python JSF from R

[rjsf](R/simulate_predator_prey.R) runs the same model through `reticulate`.
The initial populations and rates come from R, and the trajectory comes back
as a data frame.

Install `reticulate` from an R session:

```r
install.packages("reticulate", repos = "https://cloud.r-project.org")
```

Then run these commands from the repository root:

```sh
export RETICULATE_PYTHON="$PWD/.venv/bin/python"
R CMD INSTALL rjsf
Rscript -e 'head(rjsf::simulate_predator_prey())'
```

## Hard — Birth–death comparison

[The R simulator](R/simulate_birth_death.R) uses Gillespie's direct method.
I compared it with Python JSF using 300 runs per method for each of 25 rate
pairs. Each run starts with 20 individuals and is evaluated at time 3.

![Mean population difference between Python JSF and R](inst/examples/birth-death-comparison.png)

Each cell is the JSF mean minus the R mean. Positive values mean JSF ended
with more individuals on average. The comparison script also reports Monte
Carlo standard errors.

From the same terminal, regenerate the plot and run the tests:

```sh
Rscript rjsf/inst/examples/compare_birth_death.R birth-death-comparison.png
Rscript rjsf/tests/round-trip.R
Rscript rjsf/tests/birth-death.R
```
