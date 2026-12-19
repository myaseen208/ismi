# Simulated category panels

A panel of category prices with the structure of the paper's data, for
examples, tests and the vignettes. Category inflation follows equations
1-2 of the paper with a common persistent force \\g_t\\: \$\$\pi\_{i,t}
= \mu_i(1 - \rho_i) + \rho_i\pi\_{i,t-1} + \lambda_i g_t +
\varepsilon\_{i,t}, \qquad \varepsilon\_{i,t} =
\alpha_i\varepsilon\_{i,t-1} + u\_{i,t}, \qquad g_t = \phi g\_{t-1} +
\eta_t,\$\$ so a run of positive \\g_t\\ gives runs of positive
benchmark residuals in many categories at once, the situation the index
is built to detect. Expenditures follow random walks with drift (or,
with `basket = TRUE`, fixed basket weights and indices equal to 100 on
average in `base_period`). The aggregate is the expenditure-weighted
mean of category inflation, with controls in the shape of the paper's
(unemployment, oil, an equity index, a term spread, inflation
expectations, a recession indicator).

## Usage

``` r
ismi_simulate(
  n_months = 600L,
  n_categories = 60L,
  start = "1959-01-01",
  phi = 0.985,
  sd_g = 0.25,
  basket = FALSE,
  base_period = NULL,
  seed = 1L
)
```

## Arguments

- n_months, n_categories:

  the size of the panel.

- start:

  the first month.

- phi, sd_g:

  persistence and innovation s.d. of the common force.

- basket:

  `TRUE` for fixed basket weights (a Laspeyres CPI, as in Pakistan).

- base_period:

  two months: the base period of the indices when `basket = TRUE`.

- seed:

  random seed.

## Value

A list: `dates`, `prices` (\\T \times N\\), `expenditures` (\\T \times
N\\) or `weights` (length \\N\\, for `basket = TRUE`), `groups`,
`params` (per category: `mu`, `rho`, `alpha`, `lambda`), `common`
(\\g_t\\), and `macro` (a `data.table` with the price level `p`,
inflation `pi1`, `pi3`, `pi12` and the controls).

## Examples

``` r
sim <-
  ismi_simulate(
      n_months     = 240
    , n_categories = 10
    , start        = "2000-01-01"
    , phi          = 0.985
    , sd_g         = 0.25
    , basket       = FALSE
    , base_period  = NULL
    , seed         = 1
    )
dim(sim$prices)
#> [1] 240  10
```
