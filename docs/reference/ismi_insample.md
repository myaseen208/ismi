# In-sample forecast regressions (Table 1)

For each specification \\X\\, regresses the target \\h\\ months ahead on
current predictors, \$\$\pi\_{t+h} = c + \beta^\top X_t + e\_{t+h},\$\$
with Newey-West standard errors using \\h - 1\\ lags (the overlap of
\\h\\-month changes). All specifications share one sample: the months
where the target and every variable in `sample_vars` are observed, so
the fit comparisons use identical observations.

## Usage

``` r
ismi_insample(
  data,
  h,
  specs,
  target = "pi12",
  sample_vars = unique(unlist(specs)),
  start = NULL,
  end = NULL
)
```

## Arguments

- data:

  a monthly data frame with a `date` column.

- h:

  the horizon in months.

- specs:

  a list of character vectors of regressors (one per column of the
  table).

- target:

  the variable forecast (12-month inflation, `"pi12"`, in the paper).

- sample_vars:

  the variables that define the common sample.

- start, end:

  the first and last predictor months.

## Value

A list of
[`ismi_ols`](https://myaseen208.com/ismi/reference/ismi_ols.md) results,
one per specification.

## Examples

``` r
sim <- ismi_simulate(n_months = 360, n_categories = 20, seed = 1)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
D <- merge(sim$macro, x$data, by = "date")
res <-
  ismi_insample(
      data        = D
    , h           = 12
    , specs       = list("pi12", c("pi12", "ISMI"))
    , target      = "pi12"
    , sample_vars = c("pi12", "ISMI")
    , start       = NULL
    , end         = NULL
    )
res[[2]]
#> Least squares, n = 228, R2 = 0.297, adjusted R2 = 0.291, NW standard errors (11 lags)
#>           term estimate     se     z         p
#>         <char>    <num>  <num> <num>     <num>
#> 1: (Intercept)   2.0904 0.3989 5.240 1.602e-07
#> 2:        pi12   0.2486 0.1328 1.872 6.124e-02
#> 3:        ISMI   2.7829 1.0055 2.768 5.644e-03
```
