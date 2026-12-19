# The index for another run rule or weighting

Recomputes the shares from the stored residuals of an
[`ismi`](https://myaseen208.com/ismi/reference/ismi.md) fit, for another
run rule (a look-back up to the stored `K`) and an optional weighting
scheme of
[`ismi_weight_factor`](https://myaseen208.com/ismi/reference/ismi_weight_factor.md);
no refitting.

## Usage

``` r
ismi_variant(
  x,
  k = x$settings$k,
  scheme = NULL,
  rule = x$settings$rule,
  m = if (rule == "k_of_m") x$settings$m else k,
  min_size = x$settings$min_size
)
```

## Arguments

- x:

  an `"ismi"` object.

- k, rule, m, min_size:

  the run rule (see
  [`ismi_momentum`](https://myaseen208.com/ismi/reference/ismi_momentum.md));
  by default those of `x`.

- scheme:

  `NULL` (the weights of `x`) or a scheme of
  [`ismi_weight_factor`](https://myaseen208.com/ismi/reference/ismi_weight_factor.md).

## Value

A `data.table`: `date`, `S_pos`, `S_neg`, `ISMI`.

## Examples

``` r
sim <- ismi_simulate(n_months = 300, n_categories = 20, seed = 1)
x <- ismi(sim$prices, sim$dates, sim$expenditures, threads = 1)
v <-
  ismi_variant(
      x        = x
    , k        = 2
    , scheme   = c("shock_size", "rho", "alpha")[1]
    , rule     = "consecutive"
    , m        = 2
    , min_size = 0
    )
stats::cor(v$ISMI, x$data$ISMI, use = "complete.obs")
#> [1] 0.7456855
```
