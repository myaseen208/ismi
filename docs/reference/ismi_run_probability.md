# Probability of a run of same-signed shocks (Appendix B)

For a stationary Gaussian AR(1) shock \\\varepsilon_t =
\alpha\varepsilon\_{t-1} + u_t\\, \\\|\alpha\| \< 1\\, the probability
that \\k\\ consecutive shocks are positive is the centred Gaussian
orthant probability \$\$q_k(\alpha) = \Pr(\varepsilon_t \> 0, \dots,
\varepsilon\_{t+k-1} \> 0) = \Phi_k\bigl(0; R_k(\alpha)\bigr), \qquad
\[R_k(\alpha)\]\_{ij} = \alpha^{\|i-j\|},\$\$ (equation 19). Closed
forms: \\q_1 = 1/2\\, Sheppard's formula \\q_2 = 1/4 +
\arcsin(\alpha)/(2\pi)\\ (16), and \\q_3 = 1/8 + \\2\arcsin\alpha +
\arcsin\alpha^2\\/(4\pi)\\ (18); for \\k \ge 4\\ the probability is
computed from the Markov property of the shock values (not of their
signs): with \\s = \sqrt{1 - \alpha^2}\\, \$\$f_1(x) = \phi(x), \qquad
f\_{j+1}(y) = \int_0^\infty f_j(x)\\\frac{1}{s}\phi\Bigl(\frac{y -
\alpha x}{s}\Bigr)dx, \qquad q_k = \int_0^\infty f_k(y)\\dy,\$\$
evaluated by Gauss-Legendre quadrature with 150 nodes on \\\[0, 9\]\\
(accurate to about \\10^{-12}\\ for \\\|\alpha\| \le 0.97\\, and
deterministic). The probability of a run of either sign is \\2q_k\\. For
\\0 \le \alpha \< 1\\, \\q_k\\ increases in \\\alpha\\ (Slepian's
inequality).

`ismi_run_probability_markov()` gives the two-state Markov approximation
\\\tfrac12 p^{k-1}\\ with \\p = \tfrac12 + \arcsin(\alpha)/\pi\\
(equation 17), which is exact for \\k \le 2\\ only: the sign process of
a Gaussian AR(1) is not Markov.

## Usage

``` r
ismi_run_probability(alpha, k, sign = c("positive", "either"))

ismi_run_probability_markov(alpha, k)
```

## Arguments

- alpha:

  shock persistence, in \\(-1, 1)\\ (a vector).

- k:

  the run length.

- sign:

  `"positive"` (or negative, the same) or `"either"`.

## Value

A numeric vector, one probability per `alpha`.

## Examples

``` r
ismi_run_probability(
    alpha = c(0, 0.3, 0.6)
  , k     = 3
  , sign  = c("positive", "either")[1]
  )
#> [1] 0.1250000 0.1806650 0.2567222
ismi_run_probability_markov(
    alpha = c(0, 0.3, 0.6)
  , k     = 3
  )
#> [1] 0.1250000 0.1781966 0.2483946
```
