# Inflation shock momentum indicators (equations 4-5, and generalizations)

Marks the categories whose recent benchmark residuals from the window
ending in \\t\\ point the same way.

- `rule = "consecutive"` (the paper, \\k = 3\\): the last \\k\\
  residuals all exceed the threshold, \$\$M^{+}\_{i,t} =
  \prod\_{j=0}^{k-1}\mathbf 1\\z\_{i,t-j\|t} \> c\\, \qquad M^{-}\_{i,t}
  = \prod\_{j=0}^{k-1}\mathbf 1\\z\_{i,t-j\|t} \< -c\\;\$\$

- `rule = "k_of_m"`: at least \\k\\ of the last \\m\\ residuals do,
  \$\$M^{+}\_{i,t} = \mathbf 1\Bigl\\\sum\_{j=0}^{m-1}\mathbf
  1\\z\_{i,t-j\|t} \> c\\ \ge k\Bigr\\,\$\$ with \\m/2 \< k \le m\\ so
  that a category cannot be in both runs.

Here \\z = \hat\varepsilon\\ and \\c = 0\\ by default; with `min_size`
\\\> 0\\, \\z = \hat\varepsilon / \hat\sigma\\ and \\c\\ = `min_size`,
so only surprises larger than `min_size` residual standard deviations
count.

## Usage

``` r
ismi_momentum(
  roll,
  k = 3L,
  rule = c("consecutive", "k_of_m"),
  m = k,
  min_size = 0
)
```

## Arguments

- roll:

  the result of
  [`ismi_rolling`](https://myaseen208.com/ismi/reference/ismi_rolling.md)
  or
  [`ismi_benchmarks`](https://myaseen208.com/ismi/reference/ismi_benchmarks.md).

- k:

  the run length.

- rule:

  `"consecutive"` or `"k_of_m"`.

- m:

  the look-back for `"k_of_m"` (default `k`).

- min_size:

  the threshold \\c\\ in residual standard deviations (default 0).

## Value

A list with `pos`, `neg` (0/1 matrices) and `avail` (logical: the window
was fitted).

## Examples

``` r
set.seed(1)
r <- ismi_rolling(matrix(stats::rnorm(400), 200, 2), window = 60, t_idx = 61:200, threads = 1)
m <-
  ismi_momentum(
      roll     = r
    , k        = 3
    , rule     = c("consecutive", "k_of_m")[1]
    , m        = 3
    , min_size = 0
    )
colMeans(m$pos[61:200, ])
#> [1] 0.1071429 0.1214286
```
