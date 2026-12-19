# Theory of the Inflation Shock Momentum Index

\\\newcommand{\E}{\operatorname{E}}
\newcommand{\Var}{\operatorname{Var}}
\newcommand{\Cov}{\operatorname{Cov}}
\newcommand{\Corr}{\operatorname{Corr}}
\newcommand{\ISMI}{\operatorname{ISMI}} \newcommand{\one}{\mathbf 1}
\newcommand{\RMSFE}{\operatorname{RMSFE}}
\newcommand{\diag}{\operatorname{diag}}
\newcommand{\epsh}{\hat\varepsilon} \newcommand{\R}{\mathbb R}\\

## 1 Overview

This vignette sets out every piece of theory behind the package: the
model that motivates the index, the rolling benchmark, the momentum
indicators and their probabilities, the shares and their behaviour when
there is no momentum, the weights (spending shares in the US, a fixed
basket in Pakistan), the generalizations of the method (frequency,
expanding windows, other benchmarks, \\k\\-of-\\m\\ runs, size
thresholds, the delay of the weights), and the statistics used to test
the index: forecast regressions with overlapping outcomes, local
projections, expanding-window least squares, ridge regression with a
recursively chosen penalty, and the Diebold-Mariano test. Results are
stated with proofs or derivations, and each is checked numerically with
the package’s functions. Equation numbers in brackets, such as (3),
refer to Lansing and Shapiro (2026).

| Symbol | Meaning |
|----|----|
| \\\pi\_{i,t}\\ | monthly inflation of category \\i\\ in month \\t\\, \\1200\\\Delta\log P\_{i,t}\\ |
| \\\pi_t\\ | aggregate inflation; \\\pi^{(12)}\_t\\ its 12-month rate |
| \\W\\ | the rolling window, counted in price levels (120 months) |
| \\p\\ | the order of the benchmark autoregression |
| \\\epsh\_{i,s\|t}\\ | the residual for month \\s\\ of the benchmark fitted on the window ending in \\t\\ |
| \\k\\ | the run length (3 in the baseline) |
| \\M^{\pm}\_{i,t}\\ | momentum indicators: the last \\k\\ residuals are all positive (negative) |
| \\\omega\_{i,t}\\ | the weight of category \\i\\, its spending share in month \\t-1\\ |
| \\S^{\pm}\_t\\ | positive and negative momentum shares |
| \\\ISMI_t\\ | \\S^+\_t - S^-\_t\\ |
| \\q_k(\alpha)\\ | the probability of \\k\\ consecutive positive Gaussian AR(1) shocks |
| \\h\\ | the forecast horizon in months |

## 2 The model behind the index

### 2.1 Inertia and shock persistence

Lansing and Shapiro posit that monthly inflation follows \\\pi_t = \mu +
\rho\\\pi\_{t-1} + \varepsilon_t, \qquad \varepsilon_t =
\alpha\\\varepsilon\_{t-1} + u_t, \tag{1-2}\\ with \\u_t\\ white noise.
Here \\\rho\\ is the *intrinsic inertia* of inflation and \\\alpha\\ the
*persistence of its shocks*. When \\\alpha = 0\\ a shock dies at once;
when \\\alpha \> 0\\ a positive shock tends to be followed by more
positive shocks. In this sense \\\alpha\\ measures inflation shock
momentum.

**Proposition 1 (the restricted AR(2)).** Under (1-2), \\\pi_t =
\mu(1-\alpha) + (\rho + \alpha)\\\pi\_{t-1} - \rho\alpha\\\pi\_{t-2} +
u_t .\\

*Proof.* From (1), \\\varepsilon_t = \pi_t - \mu - \rho\pi\_{t-1}\\, and
likewise \\\varepsilon\_{t-1} = \pi\_{t-1} - \mu - \rho\pi\_{t-2}\\.
Substituting both into (2) gives \\\pi_t - \mu - \rho\pi\_{t-1} =
\alpha(\pi\_{t-1} - \mu - \rho\pi\_{t-2}) + u_t\\; collecting terms
gives the result. \\\square\\

The AR(2) coefficients \\\phi_1 = \rho + \alpha\\ and \\\phi_2 =
-\rho\alpha\\ determine \\\rho\\ and \\\alpha\\ only as the two roots of
\\z^2 - \phi_1 z - \phi_2 = 0\\: the data cannot tell which root is
inertia and which is shock persistence. This is the first reason the
paper does not estimate \\\alpha\\. The second is that \\\alpha\\ has no
sign: the same \\\alpha\\ fits a run of positive shocks and a run of
negative ones. The third is that any estimate averages over the whole
estimation window.

``` r
co <-
  ismi_ar2(
      rho   = 0.5
    , alpha = 0.3
    )
co
       phi1  phi2
  [1,]  0.8 -0.15
ismi_ar2_roots(
    phi1 = co[1, "phi1"]
  , phi2 = co[1, "phi2"]
  )
       root1 root2
  phi1   0.5   0.3
```

### 2.2 Time-series momentum

**Proposition 2 (footnote 4).** Under (1-2) with \\\|\rho\|, \|\alpha\|
\< 1\\, \\\Corr(\Delta\pi_t, \Delta\pi\_{t-1}) = \frac{\rho + \alpha +
\rho\alpha - 1}{2},\\ which increases in both \\\rho\\ and \\\alpha\\.

*Proof.* Let \\r_j\\ be the autocorrelations of the stationary AR(2) of
Proposition 1. The Yule-Walker equations give \\r_1 = \phi_1/(1 -
\phi_2)\\ and \\r_2 = \phi_1 r_1 + \phi_2\\. With \\\gamma_j\\ the
autocovariances, \\\Cov(\Delta\pi_t, \Delta\pi\_{t-1}) = 2\gamma_1 -
\gamma_0 - \gamma_2\\ and \\\Var(\Delta\pi_t) = 2(\gamma_0 -
\gamma_1)\\, so \\\Corr(\Delta\pi_t, \Delta\pi\_{t-1}) = \frac{2r_1 -
1 - r_2}{2(1 - r_1)} .\\ Here \\r_1 = (\rho + \alpha)/(1 +
\rho\alpha)\\, so \\1 - r_1 = (1 - \rho)(1 - \alpha)/(1 + \rho\alpha)\\.
Also \\2r_1 - 1 - r_2 = r_1(2 - \phi_1) - 1 - \phi_2\\, which equals
\\\\(\rho+\alpha)(2 - \rho - \alpha) - (1 + \rho\alpha)(1 -
\rho\alpha)\\/(1 + \rho\alpha)\\. The numerator expands to
\\-(1-\rho)(1-\alpha)(1 - \rho - \alpha - \rho\alpha)\\. Dividing gives
the result. The derivatives \\(1 + \alpha)/2\\ and \\(1 + \rho)/2\\ are
positive. \\\square\\

``` r
acf_dpi <- function(rho, alpha) {
  phi1 <- rho + alpha
  phi2 <- -rho * alpha
  r1 <- phi1 / (1 - phi2)
  r2 <- phi1 * r1 + phi2
  (2 * r1 - 1 - r2) / (2 * (1 - r1))
}
grid <- expand.grid(rho = c(0, 0.3, 0.6, 0.9), alpha = c(-0.2, 0.2, 0.5))
max(abs(acf_dpi(grid$rho, grid$alpha) - ismi_momentum_corr(rho = grid$rho, alpha = grid$alpha)))
  [1] 7.21645e-16
```

## 3 The rolling benchmark

For each category the benchmark is an AR(\\p\\) with a constant,
\\\pi\_{i,s} = \mu_i + \sum\_{l=1}^{p}\rho\_{i,l}\\\pi\_{i,s-l} +
\varepsilon\_{i,s}, \qquad s = t - W + 1 + p, \dots, t, \tag{3}\\
re-estimated by least squares on a trailing window for every month
\\t\\. The window is counted in price levels: the window ending in \\t\\
uses the prices of months \\t - W, \dots, t\\. So \\W + 1\\ price levels
give \\W\\ inflation rates, of which the first \\p\\ serve as lags. With
\\W = 120\\ the first window of the paper uses the prices of January
1959 to January 1969 and the outcomes of March 1959 to January 1969
(\\W - p = 119\\ of them). From each window the package keeps the last
\\K\\ residuals \\\epsh\_{i,t-j\|t}\\, \\j = 0, \dots, K-1\\. It also
keeps two persistence measures: \\\hat\rho\_{i,t} = \sum_l
\hat\rho\_{i,l}\\, and the two-step residual persistence
\\\hat\alpha\_{i,t}\\, the slope of an AR(1) with a constant fitted to
the window’s residuals (footnote 5).

``` r
set.seed(4)
dates <- ismi_months("1959-01-01", "1969-01-01")
pi <- ismi_inflation(matrix(100 * exp(cumsum(stats::rnorm(length(dates), 0, 0.01)))))
r <-
  ismi_rolling(
      pi      = pi
    , p       = 1
    , window  = 120
    , t_idx   = length(dates)
    , K       = 3
    , xreg    = NULL
    , threads = 1
    )
rows <- 3:length(dates)
format(dates[range(rows)], "%b %Y")
  [1] "Mar 1959" "Jan 1969"
e <- stats::resid(stats::lm(pi[rows, 1] ~ pi[rows - 1, 1]))
all.equal(unname(r$tail[length(dates), 1, ]), unname(rev(utils::tail(e, 3))))
  [1] TRUE
```

Two properties of least-squares residuals matter below. First, within a
window they sum to zero and are orthogonal to the lags, so even under a
correct benchmark the last \\k\\ residuals are slightly negatively
dependent; with \\W - p = 119\\ outcomes the effect is of order \\1/W\\.
Second, the residuals measure deviations from the benchmark, not the
shocks \\\varepsilon_t\\ of (1-2): a run of residuals of one sign is
evidence that the benchmark has drifted away from the current data.

## 4 Momentum indicators and the probability of runs

### 4.1 Definition

A category has positive (negative) shock momentum in month \\t\\ when
its last \\k\\ residuals are all positive (negative): \\M^{+}\_{i,t} =
\prod\_{j=0}^{k-1}\one(\epsh\_{i,t-j\|t} \> 0), \qquad M^{-}\_{i,t} =
\prod\_{j=0}^{k-1}\one(\epsh\_{i,t-j\|t} \< 0). \tag{4-5}\\ The two
cannot both be 1, so \\M^+\_{i,t} - M^-\_{i,t} \in \\-1, 0, 1\\\\.

### 4.2 Probabilities of runs under a Gaussian AR(1)

Let \\\varepsilon_t\\ be the stationary Gaussian AR(1) of (2),
\\\|\alpha\| \< 1\\, and let \\q_k(\alpha) = \Pr(\varepsilon_t \> 0,
\dots, \varepsilon\_{t+k-1} \> 0)\\. By symmetry this is also the
probability of \\k\\ negative shocks.

**Lemma 1 (Sheppard’s formula, (16)).** For a centred bivariate normal
pair with correlation \\r\\, \\\Pr(X \> 0, Y \> 0) = \tfrac14 +
\arcsin(r)/(2\pi)\\.

*Proof.* Write \\X = Z_1\\ and \\Y = rZ_1 + \sqrt{1-r^2}\\Z_2\\ with
\\Z_1\\, \\Z_2\\ independent standard normals. The vector \\(Z_1, Z_2)\\
has a uniform direction \\\theta\\. The half-plane \\X \> 0\\ is the set
of directions \\\theta \in (-\pi/2, \pi/2)\\. The half-plane \\Y \> 0\\
is a half-plane whose boundary makes the angle \\\arcsin r\\ with that
of \\X \> 0\\. Their intersection is a wedge of angle \\\pi/2 + \arcsin
r\\. Its probability is that angle divided by \\2\pi\\. \\\square\\

Since \\\Pr(\varepsilon\_{t-1} \> 0) = 1/2\\, the probability that a
positive shock is followed by another is \\p = \Pr(\varepsilon_t \> 0
\mid \varepsilon\_{t-1} \> 0) = \tfrac12 + \arcsin(\alpha)/\pi .
\tag{17}\\

**Proposition 3 (three shocks, (18)).** \\q_3(\alpha) = \frac18 +
\frac{2\arcsin\alpha + \arcsin\alpha^2}{4\pi}.\\

*Proof.* For a centred trivariate normal vector with correlations
\\r\_{12}, r\_{13}, r\_{23}\\, a sign pattern that is not constant has
exactly two pairs whose signs disagree. Hence \\\Pr(\text{signs not all
equal}) = \tfrac12\sum\_{i\<j}\Pr(\text{signs of } X_i, X_j \text{
disagree})\\. By Lemma 1, the pair \\i, j\\ disagrees with probability
\\\tfrac12 - \arcsin(r\_{ij})/\pi\\. So \\\Pr(\text{all equal}) = 1 -
\tfrac12\sum\_{i\<j}\\\tfrac12 - \arcsin(r\_{ij})/\pi\\ = \tfrac14 +
\sum\_{i\<j}\arcsin(r\_{ij})/(2\pi)\\. By symmetry, all positive is half
of all equal: \\q = \tfrac18 + \sum\_{i\<j}\arcsin(r\_{ij})/(4\pi)\\.
For three consecutive AR(1) shocks, \\r\_{12} = r\_{23} = \alpha\\ and
\\r\_{13} = \alpha^2\\. \\\square\\

**Proposition 4 (any \\k\\, (19)).** \\q_k(\alpha) = \Phi_k\\0;
R_k(\alpha)\\\\, the centred normal orthant probability with correlation
matrix \\\[R_k(\alpha)\]\_{ij} = \alpha^{\|i-j\|}\\. For \\0 \le \alpha
\< 1\\, \\q_k\\ increases in \\\alpha\\ for every \\k \ge 2\\.

*Proof.* The vector \\(\varepsilon_t, \dots, \varepsilon\_{t+k-1})\\ is
centred normal with this correlation matrix, and the event is the
negative orthant of \\-\varepsilon\\. For \\0 \le \alpha_1 \< \alpha_2
\< 1\\ every off-diagonal entry \\\alpha^{\|i-j\|}\\ is larger at
\\\alpha_2\\. Slepian’s inequality says the orthant probability of a
centred normal vector increases when its correlations increase with the
variances fixed. \\\square\\

**Computing \\q_k\\ for \\k \ge 4\\.** The signs are not Markov, but the
shock values are. Let \\f_j(y)\\ be the density of
\\\varepsilon\_{t+j-1}\\ at \\y \> 0\\ jointly with the event that the
earlier \\j - 1\\ shocks were positive. With \\s = \sqrt{1-\alpha^2}\\,
the conditional density of \\\varepsilon\_{t+j}\\ given
\\\varepsilon\_{t+j-1} = x\\ is \\\phi\\(y - \alpha x)/s\\/s\\, so
\\f_1(x) = \phi(x), \qquad f\_{j+1}(y) = \int_0^\infty
f_j(x)\\\frac1s\\\phi\Bigl(\frac{y-\alpha x}{s}\Bigr)\\dx, \qquad
q_k(\alpha) = \int_0^\infty f_k(y)\\dy .\\
[`ismi_run_probability()`](https://myaseen208.com/ismi/reference/ismi_run_probability.md)
evaluates these \\k - 1\\ one-dimensional integrals by Gauss-Legendre
quadrature with 150 nodes on \\\[0, 9\]\\. The result is deterministic
and accurate to about \\10^{-12}\\, so it is smooth and monotone in
\\\alpha\\; general-purpose multivariate normal routines are randomized
or lose accuracy near \\\alpha = 0\\. A check against the closed form
for \\k = 3\\:

``` r
max(abs(ismi_run_probability(alpha = seq(-0.9, 0.9, by = 0.1), k = 3) -
        vapply(seq(-0.9, 0.9, by = 0.1), function(al) ismi:::.ismi_orthant_ar1(al, 3), 0)))
  [1] 6.494805e-15
```

The sign process is not Markov: the sign of \\\varepsilon\_{t-2}\\
carries information on the size of \\\varepsilon\_{t-1}\\, and so on the
sign of \\\varepsilon_t\\. The Markov approximation \\\tfrac12 p^{k-1}\\
is exact for \\k \le 2\\ only. The error is small for moderate
\\\alpha\\:

``` r

a <- c(-0.5, 0, 0.3, 0.6, 0.9)
tab <- data.frame(
    alpha  = a
  , exact3 = ismi_run_probability(alpha = a, k = 3, sign = "positive")
  , markov3 = ismi_run_probability_markov(alpha = a, k = 3)
  , exact5 = ismi_run_probability(alpha = a, k = 5, sign = "positive")
  , markov5 = ismi_run_probability_markov(alpha = a, k = 5)
  )
ismi_table(
    x      = tab
  , digits = 4
  )
```

|   alpha | exact3 | markov3 | exact5 | markov5 |
|--------:|-------:|--------:|-------:|--------:|
| -0.5000 | 0.0618 |  0.0556 | 0.0083 |  0.0062 |
|  0.0000 | 0.1250 |  0.1250 | 0.0312 |  0.0312 |
|  0.3000 | 0.1807 |  0.1782 | 0.0665 |  0.0635 |
|  0.6000 | 0.2567 |  0.2484 | 0.1396 |  0.1234 |
|  0.9000 | 0.3784 |  0.3667 | 0.3056 |  0.2690 |

The exact probabilities agree with simulation:

``` r
set.seed(1)
e <- as.numeric(stats::arima.sim(list(ar = 0.5), 4e5))
n <- length(e)
c(simulated = mean(e[1:(n - 3)] > 0 & e[2:(n - 2)] > 0 & e[3:(n - 1)] > 0 & e[4:n] > 0),
  exact = ismi_run_probability(alpha = 0.5, k = 4, sign = "positive"))
  simulated     exact 
  0.1573362 0.1576626
```

``` r

al <- seq(-0.95, 0.95, by = 0.05)
d <- do.call(rbind, lapply(2:5, function(k) data.frame(alpha = al, k = factor(k), q = ismi_run_probability(al, k))))
ggplot(d, aes(alpha, q, colour = k, linetype = k)) +
  geom_line(linewidth = 0.5) +
  scale_colour_grey(start = 0, end = 0.6) +
  labs(
      x = if (knitr::is_latex_output()) "Shock persistence $\\alpha$" else expression("Shock persistence " * alpha)
    , y = if (knitr::is_latex_output()) "Probability of $k$ positive shocks" else "Probability of k positive shocks"
    ) +
  theme_ismi(legend = "right")
```

![](data:image/svg+xml;base64,PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiPz4KPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHhtbG5zOnhsaW5rPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5L3hsaW5rIiB3aWR0aD0iNTA0cHQiIGhlaWdodD0iMzAycHQiIHZpZXdCb3g9IjAgMCA1MDQgMzAyIj4KPGRlZnM+CjxnPgo8ZyBpZD0iZ2x5cGgtMC0wIj4KPHBhdGggZD0iTSAyLjQ2ODc1IC02LjUgQyAxLjg3NSAtNi41IDEuMzQzNzUgLTYuMjM0Mzc1IDEuMDE1NjI1IC01Ljc5Njg3NSBDIDAuNTkzNzUgLTUuMjE4NzUgMC4zOTA2MjUgLTQuMzU5Mzc1IDAuMzkwNjI1IC0zLjE1NjI1IEMgMC4zOTA2MjUgLTAuOTUzMTI1IDEuMTA5Mzc1IDAuMjAzMTI1IDIuNDY4NzUgMC4yMDMxMjUgQyAzLjgyODEyNSAwLjIwMzEyNSA0LjU2MjUgLTAuOTUzMTI1IDQuNTYyNSAtMy4wOTM3NSBDIDQuNTYyNSAtNC4zNTkzNzUgNC4zNTkzNzUgLTUuMjAzMTI1IDMuOTM3NSAtNS43OTY4NzUgQyAzLjYwOTM3NSAtNi4yNSAzLjA3ODEyNSAtNi41IDIuNDY4NzUgLTYuNSBaIE0gMi40Njg3NSAtNS44MTI1IEMgMy4zMjgxMjUgLTUuODEyNSAzLjc1IC00LjkzNzUgMy43NSAtMy4xNzE4NzUgQyAzLjc1IC0xLjMxMjUgMy4zNDM3NSAtMC40NTMxMjUgMi40NTMxMjUgLTAuNDUzMTI1IEMgMS42MjUgLTAuNDUzMTI1IDEuMjAzMTI1IC0xLjM0Mzc1IDEuMjAzMTI1IC0zLjE0MDYyNSBDIDEuMjAzMTI1IC00LjkzNzUgMS42MjUgLTUuODEyNSAyLjQ2ODc1IC01LjgxMjUgWiBNIDIuNDY4NzUgLTUuODEyNSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtMC0xIj4KPHBhdGggZD0iTSAxLjcxODc1IC0wLjkzNzUgTCAwLjc4MTI1IC0wLjkzNzUgTCAwLjc4MTI1IDAgTCAxLjcxODc1IDAgWiBNIDEuNzE4NzUgLTAuOTM3NSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtMC0yIj4KPHBhdGggZD0iTSAyLjMyODEyNSAtNC42NDA2MjUgTCAyLjMyODEyNSAwIEwgMy4xMjUgMCBMIDMuMTI1IC02LjUgTCAyLjU5Mzc1IC02LjUgQyAyLjMyODEyNSAtNS41MTU2MjUgMi4xNDA2MjUgLTUuMzc1IDAuOTIxODc1IC01LjIxODc1IEwgMC45MjE4NzUgLTQuNjQwNjI1IFogTSAyLjMyODEyNSAtNC42NDA2MjUgIi8+CjwvZz4KPGcgaWQ9ImdseXBoLTAtMyI+CjxwYXRoIGQ9Ik0gNC41NDY4NzUgLTAuNzgxMjUgTCAxLjIwMzEyNSAtMC43ODEyNSBDIDEuMjgxMjUgLTEuMzI4MTI1IDEuNTYyNSAtMS42NzE4NzUgMi4zNDM3NSAtMi4xNDA2MjUgTCAzLjI1IC0yLjY0MDYyNSBDIDQuMTQwNjI1IC0zLjE0MDYyNSA0LjU5Mzc1IC0zLjgxMjUgNC41OTM3NSAtNC42MDkzNzUgQyA0LjU5Mzc1IC01LjE0MDYyNSA0LjM5MDYyNSAtNS42NTYyNSA0IC02IEMgMy42MjUgLTYuMzQzNzUgMy4xNTYyNSAtNi41IDIuNTYyNSAtNi41IEMgMS43NSAtNi41IDEuMTQwNjI1IC02LjIxODc1IDAuNzk2ODc1IC01LjY1NjI1IEMgMC41NjI1IC01LjMxMjUgMC40Njg3NSAtNC45MDYyNSAwLjQ1MzEyNSAtNC4yNSBMIDEuMjM0Mzc1IC00LjI1IEMgMS4yNjU2MjUgLTQuNzAzMTI1IDEuMzI4MTI1IC00Ljk1MzEyNSAxLjQzNzUgLTUuMTcxODc1IEMgMS42NDA2MjUgLTUuNTc4MTI1IDIuMDQ2ODc1IC01LjgxMjUgMi41MzEyNSAtNS44MTI1IEMgMy4yNSAtNS44MTI1IDMuNzgxMjUgLTUuMjk2ODc1IDMuNzgxMjUgLTQuNTkzNzUgQyAzLjc4MTI1IC00LjA2MjUgMy40ODQzNzUgLTMuNjI1IDIuOTIxODc1IC0zLjI5Njg3NSBMIDIuMDkzNzUgLTIuODEyNSBDIDAuNzY1NjI1IC0yLjA0Njg3NSAwLjM3NSAtMS40Mzc1IDAuMzEyNSAtMC4wMTU2MjUgTCA0LjU0Njg3NSAtMC4wMTU2MjUgWiBNIDQuNTQ2ODc1IC0wLjc4MTI1ICIvPgo8L2c+CjxnIGlkPSJnbHlwaC0wLTQiPgo8cGF0aCBkPSJNIDEuOTg0Mzc1IC0zIEwgMi40MjE4NzUgLTMgQyAzLjI4MTI1IC0zIDMuNzUgLTIuNTkzNzUgMy43NSAtMS44MTI1IEMgMy43NSAtMC45ODQzNzUgMy4yNSAtMC41IDIuNDM3NSAtMC41IEMgMS41NjI1IC0wLjUgMS4xNDA2MjUgLTAuOTM3NSAxLjA3ODEyNSAtMS44OTA2MjUgTCAwLjI4MTI1IC0xLjg5MDYyNSBDIDAuMzI4MTI1IC0xLjM3NSAwLjQwNjI1IC0xLjAzMTI1IDAuNTYyNSAtMC43MzQzNzUgQyAwLjkwNjI1IC0wLjEwOTM3NSAxLjUxNTYyNSAwLjIwMzEyNSAyLjM5MDYyNSAwLjIwMzEyNSBDIDMuNzAzMTI1IDAuMjAzMTI1IDQuNTQ2ODc1IC0wLjU3ODEyNSA0LjU0Njg3NSAtMS44MTI1IEMgNC41NDY4NzUgLTIuNjQwNjI1IDQuMjM0Mzc1IC0zLjA5Mzc1IDMuNDY4NzUgLTMuMzU5Mzc1IEMgNC4wNjI1IC0zLjYwOTM3NSA0LjM1OTM3NSAtNC4wNjI1IDQuMzU5Mzc1IC00LjcxODc1IEMgNC4zNTkzNzUgLTUuODI4MTI1IDMuNjQwNjI1IC02LjUgMi40MjE4NzUgLTYuNSBDIDEuMTQwNjI1IC02LjUgMC40NTMxMjUgLTUuNzgxMjUgMC40MjE4NzUgLTQuNDA2MjUgTCAxLjIxODc1IC00LjQwNjI1IEMgMS4yMTg3NSAtNC44MTI1IDEuMjY1NjI1IC01LjAzMTI1IDEuMzU5Mzc1IC01LjIzNDM3NSBDIDEuNTMxMjUgLTUuNTkzNzUgMS45Mzc1IC01LjgxMjUgMi40Mzc1IC01LjgxMjUgQyAzLjEyNSAtNS44MTI1IDMuNTYyNSAtNS4zOTA2MjUgMy41NjI1IC00LjY4NzUgQyAzLjU2MjUgLTQuMjM0Mzc1IDMuMzkwNjI1IC0zLjk1MzEyNSAzLjA0Njg3NSAtMy43OTY4NzUgQyAyLjgyODEyNSAtMy43MDMxMjUgMi41MzEyNSAtMy42NzE4NzUgMS45ODQzNzUgLTMuNjU2MjUgWiBNIDEuOTg0Mzc1IC0zICIvPgo8L2c+CjxnIGlkPSJnbHlwaC0wLTUiPgo8cGF0aCBkPSJNIDIuOTM3NSAtMS41NzgxMjUgTCAyLjkzNzUgMCBMIDMuNzM0Mzc1IDAgTCAzLjczNDM3NSAtMS41NzgxMjUgTCA0LjY4NzUgLTEuNTc4MTI1IEwgNC42ODc1IC0yLjI4MTI1IEwgMy43MzQzNzUgLTIuMjgxMjUgTCAzLjczNDM3NSAtNi41IEwgMy4xNTYyNSAtNi41IEwgMC4yNSAtMi40MDYyNSBMIDAuMjUgLTEuNTc4MTI1IFogTSAyLjkzNzUgLTIuMjgxMjUgTCAwLjkzNzUgLTIuMjgxMjUgTCAyLjkzNzUgLTUuMTU2MjUgWiBNIDIuOTM3NSAtMi4yODEyNSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtMC02Ij4KPHBhdGggZD0iTSAyLjU2MjUgLTIuODEyNSBMIDAuNDA2MjUgLTIuODEyNSBMIDAuNDA2MjUgLTIuMTU2MjUgTCAyLjU2MjUgLTIuMTU2MjUgWiBNIDIuNTYyNSAtMi44MTI1ICIvPgo8L2c+CjxnIGlkPSJnbHlwaC0wLTciPgo8cGF0aCBkPSJNIDQuMjgxMjUgLTYuMzc1IEwgMC45ODQzNzUgLTYuMzc1IEwgMC41MTU2MjUgLTIuOTA2MjUgTCAxLjIzNDM3NSAtMi45MDYyNSBDIDEuNjA5Mzc1IC0zLjM0Mzc1IDEuOTIxODc1IC0zLjUgMi40MjE4NzUgLTMuNSBDIDMuMjgxMjUgLTMuNSAzLjgxMjUgLTIuOTIxODc1IDMuODEyNSAtMS45Njg3NSBDIDMuODEyNSAtMS4wNDY4NzUgMy4yODEyNSAtMC41IDIuNDA2MjUgLTAuNSBDIDEuNzE4NzUgLTAuNSAxLjI5Njg3NSAtMC44NDM3NSAxLjEwOTM3NSAtMS41NjI1IEwgMC4zMTI1IC0xLjU2MjUgQyAwLjQyMTg3NSAtMS4wNDY4NzUgMC41MTU2MjUgLTAuNzk2ODc1IDAuNzAzMTI1IC0wLjU2MjUgQyAxLjA2MjUgLTAuMDc4MTI1IDEuNzAzMTI1IDAuMjAzMTI1IDIuNDM3NSAwLjIwMzEyNSBDIDMuNzE4NzUgMC4yMDMxMjUgNC42MDkzNzUgLTAuNzM0Mzc1IDQuNjA5Mzc1IC0yLjA3ODEyNSBDIDQuNjA5Mzc1IC0zLjM0Mzc1IDMuNzgxMjUgLTQuMjAzMTI1IDIuNTYyNSAtNC4yMDMxMjUgQyAyLjEwOTM3NSAtNC4yMDMxMjUgMS43NSAtNC4wOTM3NSAxLjM3NSAtMy44MTI1IEwgMS42MjUgLTUuNTkzNzUgTCA0LjI4MTI1IC01LjU5Mzc1IFogTSA0LjI4MTI1IC02LjM3NSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtMS0wIj4KPHBhdGggZD0iTSA1Ljk1MzEyNSAtNS4xNTYyNSBDIDUuOTUzMTI1IC01LjY1NjI1IDUuOTM3NSAtNS43OTY4NzUgNS43NjU2MjUgLTYuMTI1IEMgNS4zNzUgLTYuOTY4NzUgNC41MTU2MjUgLTcuNDA2MjUgMy4yOTY4NzUgLTcuNDA2MjUgQyAxLjY4NzUgLTcuNDA2MjUgMC43MDMxMjUgLTYuNTkzNzUgMC43MDMxMjUgLTUuMjY1NjI1IEMgMC43MDMxMjUgLTQuMzc1IDEuMTcxODc1IC0zLjgxMjUgMi4xMjUgLTMuNTYyNSBMIDMuOTM3NSAtMy4wOTM3NSBDIDQuODc1IC0yLjg0Mzc1IDUuMjgxMjUgLTIuNDg0Mzc1IDUuMjgxMjUgLTEuOTA2MjUgQyA1LjI4MTI1IC0xLjUxNTYyNSA1LjA2MjUgLTEuMTI1IDQuNzY1NjI1IC0wLjkwNjI1IEMgNC40Njg3NSAtMC42ODc1IDQuMDE1NjI1IC0wLjU5Mzc1IDMuNDIxODc1IC0wLjU5Mzc1IEMgMi42MjUgLTAuNTkzNzUgMi4wOTM3NSAtMC43ODEyNSAxLjczNDM3NSAtMS4yMDMxMjUgQyAxLjQ2ODc1IC0xLjUxNTYyNSAxLjM0Mzc1IC0xLjg3NSAxLjM1OTM3NSAtMi4zMTI1IEwgMC40ODQzNzUgLTIuMzEyNSBDIDAuNDg0Mzc1IC0xLjY1NjI1IDAuNjI1IC0xLjIwMzEyNSAwLjkwNjI1IC0wLjgxMjUgQyAxLjQwNjI1IC0wLjEyNSAyLjI1IDAuMjM0Mzc1IDMuMzU5Mzc1IDAuMjM0Mzc1IEMgNC4yMzQzNzUgMC4yMzQzNzUgNC45Mzc1IDAuMDMxMjUgNS40MDYyNSAtMC4zMjgxMjUgQyA1LjkwNjI1IC0wLjcxODc1IDYuMjAzMTI1IC0xLjM3NSA2LjIwMzEyNSAtMiBDIDYuMjAzMTI1IC0yLjkwNjI1IDUuNjU2MjUgLTMuNTYyNSA0LjY1NjI1IC0zLjgyODEyNSBMIDIuODI4MTI1IC00LjMxMjUgQyAxLjk1MzEyNSAtNC41NjI1IDEuNjI1IC00Ljg0Mzc1IDEuNjI1IC01LjQwNjI1IEMgMS42MjUgLTYuMTQwNjI1IDIuMjgxMjUgLTYuNjI1IDMuMjY1NjI1IC02LjYyNSBDIDQuNDIxODc1IC02LjYyNSA1LjA2MjUgLTYuMTA5Mzc1IDUuMDc4MTI1IC01LjE1NjI1IFogTSA1Ljk1MzEyNSAtNS4xNTYyNSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtMS0xIj4KPHBhdGggZD0iTSAwLjcwMzEyNSAtNy4yOTY4NzUgTCAwLjcwMzEyNSAwIEwgMS41MzEyNSAwIEwgMS41MzEyNSAtMi44OTA2MjUgQyAxLjUzMTI1IC0zLjk1MzEyNSAyLjA5Mzc1IC00LjY1NjI1IDIuOTUzMTI1IC00LjY1NjI1IEMgMy4yMzQzNzUgLTQuNjU2MjUgMy40ODQzNzUgLTQuNTc4MTI1IDMuNjg3NSAtNC40Mzc1IEMgMy45Mzc1IC00LjI1IDQuMDMxMjUgLTQgNC4wMzEyNSAtMy42MjUgTCA0LjAzMTI1IDAgTCA0Ljg1OTM3NSAwIEwgNC44NTkzNzUgLTMuOTUzMTI1IEMgNC44NTkzNzUgLTQuODQzNzUgNC4yMzQzNzUgLTUuMzkwNjI1IDMuMjAzMTI1IC01LjM5MDYyNSBDIDIuNDY4NzUgLTUuMzkwNjI1IDIuMDE1NjI1IC01LjE1NjI1IDEuNTMxMjUgLTQuNTE1NjI1IEwgMS41MzEyNSAtNy4yOTY4NzUgWiBNIDAuNzAzMTI1IC03LjI5Njg3NSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtMS0yIj4KPHBhdGggZD0iTSAyLjcxODc1IC01LjM5MDYyNSBDIDEuMjM0Mzc1IC01LjM5MDYyNSAwLjM1OTM3NSAtNC4zNDM3NSAwLjM1OTM3NSAtMi41NzgxMjUgQyAwLjM1OTM3NSAtMC44MTI1IDEuMjM0Mzc1IDAuMjM0Mzc1IDIuNzM0Mzc1IDAuMjM0Mzc1IEMgNC4yMDMxMjUgMC4yMzQzNzUgNS4wOTM3NSAtMC44MTI1IDUuMDkzNzUgLTIuNTQ2ODc1IEMgNS4wOTM3NSAtNC4zNTkzNzUgNC4yMzQzNzUgLTUuMzkwNjI1IDIuNzE4NzUgLTUuMzkwNjI1IFogTSAyLjczNDM3NSAtNC42MjUgQyAzLjY3MTg3NSAtNC42MjUgNC4yMzQzNzUgLTMuODQzNzUgNC4yMzQzNzUgLTIuNTQ2ODc1IEMgNC4yMzQzNzUgLTEuMzEyNSAzLjY1NjI1IC0wLjU0Njg3NSAyLjczNDM3NSAtMC41NDY4NzUgQyAxLjc5Njg3NSAtMC41NDY4NzUgMS4yMzQzNzUgLTEuMzEyNSAxLjIzNDM3NSAtMi41NzgxMjUgQyAxLjIzNDM3NSAtMy44NDM3NSAxLjc5Njg3NSAtNC42MjUgMi43MzQzNzUgLTQuNjI1IFogTSAyLjczNDM3NSAtNC42MjUgIi8+CjwvZz4KPGcgaWQ9ImdseXBoLTEtMyI+CjxwYXRoIGQ9Ik0gNC43MDMxMjUgLTMuNDg0Mzc1IEMgNC42NzE4NzUgLTMuOTg0Mzc1IDQuNTYyNSAtNC4zMTI1IDQuMzU5Mzc1IC00LjYwOTM3NSBDIDQgLTUuMDkzNzUgMy4zNzUgLTUuMzkwNjI1IDIuNjQwNjI1IC01LjM5MDYyNSBDIDEuMjE4NzUgLTUuMzkwNjI1IDAuMzEyNSAtNC4yNjU2MjUgMC4zMTI1IC0yLjUzMTI1IEMgMC4zMTI1IC0wLjg0Mzc1IDEuMjAzMTI1IDAuMjM0Mzc1IDIuNjI1IDAuMjM0Mzc1IEMgMy44NzUgMC4yMzQzNzUgNC42NzE4NzUgLTAuNTE1NjI1IDQuNzY1NjI1IC0xLjc5Njg3NSBMIDMuOTM3NSAtMS43OTY4NzUgQyAzLjc5Njg3NSAtMC45NTMxMjUgMy4zNTkzNzUgLTAuNTQ2ODc1IDIuNjU2MjUgLTAuNTQ2ODc1IEMgMS43MzQzNzUgLTAuNTQ2ODc1IDEuMTg3NSAtMS4yOTY4NzUgMS4xODc1IC0yLjUzMTI1IEMgMS4xODc1IC0zLjg0Mzc1IDEuNzE4NzUgLTQuNjI1IDIuNjI1IC00LjYyNSBDIDMuMzI4MTI1IC00LjYyNSAzLjc2NTYyNSAtNC4yMDMxMjUgMy44NzUgLTMuNDg0Mzc1IFogTSA0LjcwMzEyNSAtMy40ODQzNzUgIi8+CjwvZz4KPGcgaWQ9ImdseXBoLTEtNCI+CjxwYXRoIGQ9Ik0gMS40MDYyNSAtNy4yOTY4NzUgTCAwLjU3ODEyNSAtNy4yOTY4NzUgTCAwLjU3ODEyNSAwIEwgMS40MDYyNSAwIEwgMS40MDYyNSAtMi4wNDY4NzUgTCAyLjIxODc1IC0yLjg0Mzc1IEwgMy45ODQzNzUgMCBMIDUuMDE1NjI1IDAgTCAyLjg3NSAtMy40Mzc1IEwgNC43MDMxMjUgLTUuMjM0Mzc1IEwgMy42MjUgLTUuMjM0Mzc1IEwgMS40MDYyNSAtMy4wMTU2MjUgWiBNIDEuNDA2MjUgLTcuMjk2ODc1ICIvPgo8L2c+CjxnIGlkPSJnbHlwaC0xLTUiPgo8L2c+CjxnIGlkPSJnbHlwaC0xLTYiPgo8cGF0aCBkPSJNIDAuNTQ2ODc1IDIuMTg3NSBMIDEuMzc1IDIuMTg3NSBMIDEuMzc1IC0wLjU0Njg3NSBDIDEuODEyNSAtMC4wMTU2MjUgMi4zMTI1IDAuMjM0Mzc1IDIuOTg0Mzc1IDAuMjM0Mzc1IEMgNC4zNDM3NSAwLjIzNDM3NSA1LjIzNDM3NSAtMC44NTkzNzUgNS4yMzQzNzUgLTIuNTMxMjUgQyA1LjIzNDM3NSAtNC4yOTY4NzUgNC4zNzUgLTUuMzkwNjI1IDIuOTg0Mzc1IC01LjM5MDYyNSBDIDIuMjY1NjI1IC01LjM5MDYyNSAxLjcwMzEyNSAtNS4wNjI1IDEuMzEyNSAtNC40NTMxMjUgTCAxLjMxMjUgLTUuMjM0Mzc1IEwgMC41NDY4NzUgLTUuMjM0Mzc1IFogTSAyLjg0Mzc1IC00LjYwOTM3NSBDIDMuNzY1NjI1IC00LjYwOTM3NSA0LjM1OTM3NSAtMy43OTY4NzUgNC4zNTkzNzUgLTIuNTQ2ODc1IEMgNC4zNTkzNzUgLTEuMzU5Mzc1IDMuNzUgLTAuNTQ2ODc1IDIuODQzNzUgLTAuNTQ2ODc1IEMgMS45NTMxMjUgLTAuNTQ2ODc1IDEuMzc1IC0xLjM0Mzc1IDEuMzc1IC0yLjU3ODEyNSBDIDEuMzc1IC0zLjgxMjUgMS45NTMxMjUgLTQuNjA5Mzc1IDIuODQzNzUgLTQuNjA5Mzc1IFogTSAyLjg0Mzc1IC00LjYwOTM3NSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtMS03Ij4KPHBhdGggZD0iTSA1LjEyNSAtMi4zNDM3NSBDIDUuMTI1IC0zLjE0MDYyNSA1LjA2MjUgLTMuNjI1IDQuOTIxODc1IC00LjAxNTYyNSBDIDQuNTc4MTI1IC00Ljg3NSAzLjc4MTI1IC01LjM5MDYyNSAyLjc5Njg3NSAtNS4zOTA2MjUgQyAxLjM0Mzc1IC01LjM5MDYyNSAwLjQwNjI1IC00LjI4MTI1IDAuNDA2MjUgLTIuNTQ2ODc1IEMgMC40MDYyNSAtMC44MTI1IDEuMjk2ODc1IDAuMjM0Mzc1IDIuNzgxMjUgMC4yMzQzNzUgQyAzLjk4NDM3NSAwLjIzNDM3NSA0LjgxMjUgLTAuNDUzMTI1IDUuMDE1NjI1IC0xLjU5Mzc1IEwgNC4xODc1IC0xLjU5Mzc1IEMgMy45NTMxMjUgLTAuOTA2MjUgMy40ODQzNzUgLTAuNTQ2ODc1IDIuODEyNSAtMC41NDY4NzUgQyAyLjI4MTI1IC0wLjU0Njg3NSAxLjgyODEyNSAtMC43ODEyNSAxLjU0Njg3NSAtMS4yMTg3NSBDIDEuMzQzNzUgLTEuNTE1NjI1IDEuMjgxMjUgLTEuODEyNSAxLjI2NTYyNSAtMi4zNDM3NSBaIE0gMS4yOTY4NzUgLTMuMDE1NjI1IEMgMS4zNTkzNzUgLTMuOTg0Mzc1IDEuOTUzMTI1IC00LjYyNSAyLjc5Njg3NSAtNC42MjUgQyAzLjY0MDYyNSAtNC42MjUgNC4yMzQzNzUgLTMuOTUzMTI1IDQuMjM0Mzc1IC0zLjAxNTYyNSBaIE0gMS4yOTY4NzUgLTMuMDE1NjI1ICIvPgo8L2c+CjxnIGlkPSJnbHlwaC0xLTgiPgo8cGF0aCBkPSJNIDAuNjg3NSAtNS4yMzQzNzUgTCAwLjY4NzUgMCBMIDEuNTMxMjUgMCBMIDEuNTMxMjUgLTIuNzE4NzUgQyAxLjU0Njg3NSAtMy45ODQzNzUgMi4wNjI1IC00LjU0Njg3NSAzLjIwMzEyNSAtNC41MTU2MjUgTCAzLjIwMzEyNSAtNS4zNTkzNzUgQyAzLjA2MjUgLTUuMzc1IDIuOTg0Mzc1IC01LjM5MDYyNSAyLjg5MDYyNSAtNS4zOTA2MjUgQyAyLjM0Mzc1IC01LjM5MDYyNSAxLjkzNzUgLTUuMDYyNSAxLjQ1MzEyNSAtNC4yOTY4NzUgTCAxLjQ1MzEyNSAtNS4yMzQzNzUgWiBNIDAuNjg3NSAtNS4yMzQzNzUgIi8+CjwvZz4KPGcgaWQ9ImdseXBoLTEtOSI+CjxwYXRoIGQ9Ik0gNC4zNzUgLTMuNzgxMjUgQyA0LjM3NSAtNC44MTI1IDMuNjg3NSAtNS4zOTA2MjUgMi40ODQzNzUgLTUuMzkwNjI1IEMgMS4yNjU2MjUgLTUuMzkwNjI1IDAuNDY4NzUgLTQuNzY1NjI1IDAuNDY4NzUgLTMuNzk2ODc1IEMgMC40Njg3NSAtMi45Njg3NSAwLjg5MDYyNSAtMi41NzgxMjUgMi4xMjUgLTIuMjgxMjUgTCAyLjkwNjI1IC0yLjA5Mzc1IEMgMy40ODQzNzUgLTEuOTUzMTI1IDMuNzE4NzUgLTEuNzM0Mzc1IDMuNzE4NzUgLTEuMzc1IEMgMy43MTg3NSAtMC44NzUgMy4yMzQzNzUgLTAuNTQ2ODc1IDIuNSAtMC41NDY4NzUgQyAyLjA0Njg3NSAtMC41NDY4NzUgMS42NzE4NzUgLTAuNjcxODc1IDEuNDUzMTI1IC0wLjg5MDYyNSBDIDEuMzI4MTI1IC0xLjA0Njg3NSAxLjI2NTYyNSAtMS4xODc1IDEuMjE4NzUgLTEuNTYyNSBMIDAuMzQzNzUgLTEuNTYyNSBDIDAuMzc1IC0wLjM0Mzc1IDEuMDYyNSAwLjIzNDM3NSAyLjQzNzUgMC4yMzQzNzUgQyAzLjc1IDAuMjM0Mzc1IDQuNTkzNzUgLTAuNDIxODc1IDQuNTkzNzUgLTEuNDM3NSBDIDQuNTkzNzUgLTIuMjAzMTI1IDQuMTU2MjUgLTIuNjQwNjI1IDMuMTA5Mzc1IC0yLjg5MDYyNSBMIDIuMzEyNSAtMy4wNzgxMjUgQyAxLjYyNSAtMy4yMzQzNzUgMS4zNDM3NSAtMy40NTMxMjUgMS4zNDM3NSAtMy44MjgxMjUgQyAxLjM0Mzc1IC00LjMxMjUgMS43NjU2MjUgLTQuNjI1IDIuNDUzMTI1IC00LjYyNSBDIDMuMTI1IC00LjYyNSAzLjQ4NDM3NSAtNC4zMjgxMjUgMy41IC0zLjc4MTI1IFogTSA0LjM3NSAtMy43ODEyNSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtMS0xMCI+CjxwYXRoIGQ9Ik0gMS41IC01LjIzNDM3NSBMIDAuNjcxODc1IC01LjIzNDM3NSBMIDAuNjcxODc1IDAgTCAxLjUgMCBaIE0gMS41IC03LjI5Njg3NSBMIDAuNjU2MjUgLTcuMjk2ODc1IEwgMC42NTYyNSAtNi4yMzQzNzUgTCAxLjUgLTYuMjM0Mzc1IFogTSAxLjUgLTcuMjk2ODc1ICIvPgo8L2c+CjxnIGlkPSJnbHlwaC0xLTExIj4KPHBhdGggZD0iTSAyLjU0Njg3NSAtNS4yMzQzNzUgTCAxLjY4NzUgLTUuMjM0Mzc1IEwgMS42ODc1IC02LjY4NzUgTCAwLjg0Mzc1IC02LjY4NzUgTCAwLjg0Mzc1IC01LjIzNDM3NSBMIDAuMTQwNjI1IC01LjIzNDM3NSBMIDAuMTQwNjI1IC00LjU2MjUgTCAwLjg0Mzc1IC00LjU2MjUgTCAwLjg0Mzc1IC0wLjU5Mzc1IEMgMC44NDM3NSAtMC4wNjI1IDEuMjAzMTI1IDAuMjM0Mzc1IDEuODU5Mzc1IDAuMjM0Mzc1IEMgMi4wNzgxMjUgMC4yMzQzNzUgMi4yNjU2MjUgMC4yMDMxMjUgMi41NDY4NzUgMC4xNTYyNSBMIDIuNTQ2ODc1IC0wLjU0Njg3NSBDIDIuNDIxODc1IC0wLjUxNTYyNSAyLjMxMjUgLTAuNSAyLjE0MDYyNSAtMC41IEMgMS43ODEyNSAtMC41IDEuNjg3NSAtMC41OTM3NSAxLjY4NzUgLTAuOTY4NzUgTCAxLjY4NzUgLTQuNTYyNSBMIDIuNTQ2ODc1IC00LjU2MjUgWiBNIDIuNTQ2ODc1IC01LjIzNDM3NSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtMS0xMiI+CjxwYXRoIGQ9Ik0gMC43MDMxMjUgLTUuMjM0Mzc1IEwgMC43MDMxMjUgMCBMIDEuNTQ2ODc1IDAgTCAxLjU0Njg3NSAtMi44OTA2MjUgQyAxLjU0Njg3NSAtMy45NTMxMjUgMi4wOTM3NSAtNC42NTYyNSAyLjk1MzEyNSAtNC42NTYyNSBDIDMuNjI1IC00LjY1NjI1IDQuMDQ2ODc1IC00LjI2NTYyNSA0LjA0Njg3NSAtMy42MjUgTCA0LjA0Njg3NSAwIEwgNC44NzUgMCBMIDQuODc1IC0zLjk1MzEyNSBDIDQuODc1IC00LjgyODEyNSA0LjIxODc1IC01LjM5MDYyNSAzLjIwMzEyNSAtNS4zOTA2MjUgQyAyLjQzNzUgLTUuMzkwNjI1IDEuOTM3NSAtNS4wOTM3NSAxLjQ2ODc1IC00LjM1OTM3NSBMIDEuNDY4NzUgLTUuMjM0Mzc1IFogTSAwLjcwMzEyNSAtNS4yMzQzNzUgIi8+CjwvZz4KPGcgaWQ9ImdseXBoLTItMCI+CjxwYXRoIGQ9Ik0gMi43NSAwLjA5Mzc1IEMgMi4wOTM3NSAwLjA5Mzc1IDEuNTYyNSAtMC4xMzI4MTIgMS4xNTYyNSAtMC41OTM3NSBDIDAuNzUgLTEuMDYyNSAwLjU0Njg3NSAtMS43NSAwLjU0Njg3NSAtMi42NTYyNSBDIDAuNTQ2ODc1IC0zLjU2MjUgMC43NDIxODggLTQuMjUzOTA2IDEuMTQwNjI1IC00LjczNDM3NSBDIDEuNTQ2ODc1IC01LjIxMDkzOCAyLjEwOTM3NSAtNS40NTMxMjUgMi44MjgxMjUgLTUuNDUzMTI1IEMgMy4yMjI2NTYgLTUuNDUzMTI1IDMuNTUwNzgxIC01LjM4MjgxMiAzLjgxMjUgLTUuMjUgQyA0LjA3MDMxMiAtNS4xMTMyODEgNC4yODkwNjIgLTQuOTEwMTU2IDQuNDY4NzUgLTQuNjQwNjI1IEwgNC41MzEyNSAtNC42NDA2MjUgQyA0LjU2MjUgLTQuNzUzOTA2IDQuNjAxNTYyIC00Ljg3NSA0LjY1NjI1IC01IEMgNC43MDcwMzEgLTUuMTMyODEyIDQuNzY5NTMxIC01LjI1MzkwNiA0Ljg0Mzc1IC01LjM1OTM3NSBMIDUuNTQ2ODc1IC01LjM1OTM3NSBDIDUuNDkyMTg4IC01LjIxMDkzOCA1LjQ0NTMxMiAtNS4wMTk1MzEgNS40MDYyNSAtNC43ODEyNSBDIDUuMzYzMjgxIC00LjUzOTA2MiA1LjMzMjAzMSAtNC4yODUxNTYgNS4zMTI1IC00LjAxNTYyNSBDIDUuMzAwNzgxIC0zLjc1MzkwNiA1LjI5Njg3NSAtMy41MDM5MDYgNS4yOTY4NzUgLTMuMjY1NjI1IEwgNS4yOTY4NzUgLTEuMTg3NSBDIDUuMjk2ODc1IC0wLjk3NjU2MiA1LjMzMjAzMSAtMC44MzIwMzEgNS40MDYyNSAtMC43NSBDIDUuNDg4MjgxIC0wLjY2NDA2MiA1LjU4NTkzOCAtMC42MjUgNS43MDMxMjUgLTAuNjI1IEMgNS43NTM5MDYgLTAuNjI1IDUuODA0Njg4IC0wLjYyODkwNiA1Ljg1OTM3NSAtMC42NDA2MjUgQyA1LjkyMTg3NSAtMC42NDg0MzggNS45Njg3NSAtMC42NjAxNTYgNiAtMC42NzE4NzUgTCA2IC0wLjAzMTI1IEMgNS45NTcwMzEgMCA1Ljg3ODkwNiAwLjAyMzQzNzUgNS43NjU2MjUgMC4wNDY4NzUgQyA1LjY2MDE1NiAwLjA3ODEyNSA1LjU1MDc4MSAwLjA5Mzc1IDUuNDM3NSAwLjA5Mzc1IEMgNS4xODc1IDAuMDkzNzUgNC45ODQzNzUgMC4wMzUxNTYyIDQuODI4MTI1IC0wLjA3ODEyNSBDIDQuNjcxODc1IC0wLjIwMzEyNSA0LjU1NDY4OCAtMC40MTQwNjIgNC40ODQzNzUgLTAuNzE4NzUgTCA0LjQyMTg3NSAtMC43MTg3NSBDIDQuMjY1NjI1IC0wLjQ4ODI4MSA0LjA2MjUgLTAuMjk2ODc1IDMuODEyNSAtMC4xNDA2MjUgQyAzLjU2MjUgMC4wMTU2MjUgMy4yMDcwMzEgMC4wOTM3NSAyLjc1IDAuMDkzNzUgWiBNIDIuOTA2MjUgLTAuNjI1IEMgMy40NTcwMzEgLTAuNjI1IDMuODQ3NjU2IC0wLjc4MTI1IDQuMDc4MTI1IC0xLjA5Mzc1IEMgNC4zMDQ2ODggLTEuNDE0MDYyIDQuNDIxODc1IC0xLjkyMTg3NSA0LjQyMTg3NSAtMi42MDkzNzUgTCA0LjQyMTg3NSAtMi42NzE4NzUgQyA0LjQyMTg3NSAtMy4zMzU5MzggNC4zMTI1IC0zLjg0Mzc1IDQuMDkzNzUgLTQuMTg3NSBDIDMuODc1IC00LjUzOTA2MiAzLjQ3MjY1NiAtNC43MTg3NSAyLjg5MDYyNSAtNC43MTg3NSBDIDIuMzk4NDM4IC00LjcxODc1IDIuMDM1MTU2IC00LjUzOTA2MiAxLjc5Njg3NSAtNC4xODc1IEMgMS41NjY0MDYgLTMuODMyMDMxIDEuNDUzMTI1IC0zLjMyMDMxMiAxLjQ1MzEyNSAtMi42NTYyNSBDIDEuNDUzMTI1IC0xLjk4ODI4MSAxLjU2NjQwNiAtMS40ODQzNzUgMS43OTY4NzUgLTEuMTQwNjI1IEMgMi4wMzUxNTYgLTAuNzk2ODc1IDIuNDA2MjUgLTAuNjI1IDIuOTA2MjUgLTAuNjI1IFogTSAyLjkwNjI1IC0wLjYyNSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtMy0wIj4KPHBhdGggZD0iTSAtMy4wOTM3NSAtMS44NDM3NSBMIC0zLjA5Mzc1IC00LjEyNSBDIC0zLjA5Mzc1IC00LjcwMzEyNSAtMy4yNjU2MjUgLTUuMTU2MjUgLTMuNjA5Mzc1IC01LjU0Njg3NSBDIC00LjAxNTYyNSAtNS45ODQzNzUgLTQuNDg0Mzc1IC02LjE3MTg3NSAtNS4xNTYyNSAtNi4xNzE4NzUgQyAtNi41MTU2MjUgLTYuMTcxODc1IC03LjI5Njg3NSAtNS4zNTkzNzUgLTcuMjk2ODc1IC0zLjkyMTg3NSBMIC03LjI5Njg3NSAtMC45MDYyNSBMIDAgLTAuOTA2MjUgTCAwIC0xLjg0Mzc1IFogTSAtMy45MDYyNSAtMS44NDM3NSBMIC02LjQ2ODc1IC0xLjg0Mzc1IEwgLTYuNDY4NzUgLTMuNzgxMjUgQyAtNi40Njg3NSAtNC42NzE4NzUgLTUuOTg0Mzc1IC01LjIwMzEyNSAtNS4xODc1IC01LjIwMzEyNSBDIC00LjM5MDYyNSAtNS4yMDMxMjUgLTMuOTA2MjUgLTQuNjcxODc1IC0zLjkwNjI1IC0zLjc4MTI1IFogTSAtMy45MDYyNSAtMS44NDM3NSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtMy0xIj4KPHBhdGggZD0iTSAtNS4yMzQzNzUgLTAuNjg3NSBMIDAgLTAuNjg3NSBMIDAgLTEuNTMxMjUgTCAtMi43MTg3NSAtMS41MzEyNSBDIC0zLjk4NDM3NSAtMS41NDY4NzUgLTQuNTQ2ODc1IC0yLjA2MjUgLTQuNTE1NjI1IC0zLjIwMzEyNSBMIC01LjM1OTM3NSAtMy4yMDMxMjUgQyAtNS4zNzUgLTMuMDYyNSAtNS4zOTA2MjUgLTIuOTg0Mzc1IC01LjM5MDYyNSAtMi44OTA2MjUgQyAtNS4zOTA2MjUgLTIuMzQzNzUgLTUuMDYyNSAtMS45Mzc1IC00LjI5Njg3NSAtMS40NTMxMjUgTCAtNS4yMzQzNzUgLTEuNDUzMTI1IFogTSAtNS4yMzQzNzUgLTAuNjg3NSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtMy0yIj4KPHBhdGggZD0iTSAtNS4zOTA2MjUgLTIuNzE4NzUgQyAtNS4zOTA2MjUgLTEuMjM0Mzc1IC00LjM0Mzc1IC0wLjM1OTM3NSAtMi41NzgxMjUgLTAuMzU5Mzc1IEMgLTAuODEyNSAtMC4zNTkzNzUgMC4yMzQzNzUgLTEuMjM0Mzc1IDAuMjM0Mzc1IC0yLjczNDM3NSBDIDAuMjM0Mzc1IC00LjIwMzEyNSAtMC44MTI1IC01LjA5Mzc1IC0yLjU0Njg3NSAtNS4wOTM3NSBDIC00LjM1OTM3NSAtNS4wOTM3NSAtNS4zOTA2MjUgLTQuMjM0Mzc1IC01LjM5MDYyNSAtMi43MTg3NSBaIE0gLTQuNjI1IC0yLjczNDM3NSBDIC00LjYyNSAtMy42NzE4NzUgLTMuODQzNzUgLTQuMjM0Mzc1IC0yLjU0Njg3NSAtNC4yMzQzNzUgQyAtMS4zMTI1IC00LjIzNDM3NSAtMC41NDY4NzUgLTMuNjU2MjUgLTAuNTQ2ODc1IC0yLjczNDM3NSBDIC0wLjU0Njg3NSAtMS43OTY4NzUgLTEuMzEyNSAtMS4yMzQzNzUgLTIuNTc4MTI1IC0xLjIzNDM3NSBDIC0zLjg0Mzc1IC0xLjIzNDM3NSAtNC42MjUgLTEuNzk2ODc1IC00LjYyNSAtMi43MzQzNzUgWiBNIC00LjYyNSAtMi43MzQzNzUgIi8+CjwvZz4KPGcgaWQ9ImdseXBoLTMtMyI+CjxwYXRoIGQ9Ik0gLTcuMjk2ODc1IC0wLjU0Njg3NSBMIDAgLTAuNTQ2ODc1IEwgMCAtMS4yOTY4NzUgTCAtMC42NzE4NzUgLTEuMjk2ODc1IEMgLTAuMDYyNSAtMS42ODc1IDAuMjM0Mzc1IC0yLjIxODc1IDAuMjM0Mzc1IC0yLjk1MzEyNSBDIDAuMjM0Mzc1IC00LjMyODEyNSAtMC45MDYyNSAtNS4yMzQzNzUgLTIuNjQwNjI1IC01LjIzNDM3NSBDIC00LjM0Mzc1IC01LjIzNDM3NSAtNS4zOTA2MjUgLTQuMzc1IC01LjM5MDYyNSAtMi45ODQzNzUgQyAtNS4zOTA2MjUgLTIuMjY1NjI1IC01LjEyNSAtMS43NjU2MjUgLTQuNTMxMjUgLTEuMzc1IEwgLTcuMjk2ODc1IC0xLjM3NSBaIE0gLTQuNjA5Mzc1IC0yLjgyODEyNSBDIC00LjYwOTM3NSAtMy43NjU2MjUgLTMuNzk2ODc1IC00LjM1OTM3NSAtMi41NDY4NzUgLTQuMzU5Mzc1IEMgLTEuMzU5Mzc1IC00LjM1OTM3NSAtMC41NDY4NzUgLTMuNzM0Mzc1IC0wLjU0Njg3NSAtMi44MjgxMjUgQyAtMC41NDY4NzUgLTEuOTM3NSAtMS4zNDM3NSAtMS4zNzUgLTIuNTc4MTI1IC0xLjM3NSBDIC0zLjgxMjUgLTEuMzc1IC00LjYwOTM3NSAtMS45Mzc1IC00LjYwOTM3NSAtMi44MjgxMjUgWiBNIC00LjYwOTM3NSAtMi44MjgxMjUgIi8+CjwvZz4KPGcgaWQ9ImdseXBoLTMtNCI+CjxwYXRoIGQ9Ik0gLTAuNDg0Mzc1IC01LjM0Mzc1IEMgLTAuNDY4NzUgLTUuMjY1NjI1IC0wLjQ2ODc1IC01LjIxODc1IC0wLjQ2ODc1IC01LjE3MTg3NSBDIC0wLjQ2ODc1IC00Ljg3NSAtMC42MjUgLTQuNzE4NzUgLTAuODc1IC00LjcxODc1IEwgLTMuOTUzMTI1IC00LjcxODc1IEMgLTQuODkwNjI1IC00LjcxODc1IC01LjM5MDYyNSAtNC4wNDY4NzUgLTUuMzkwNjI1IC0yLjc1IEMgLTUuMzkwNjI1IC0xLjk4NDM3NSAtNS4xNzE4NzUgLTEuMzc1IC00Ljc4MTI1IC0xLjAxNTYyNSBDIC00LjUxNTYyNSAtMC43NjU2MjUgLTQuMjAzMTI1IC0wLjY3MTg3NSAtMy42ODc1IC0wLjY1NjI1IEwgLTMuNjg3NSAtMS40ODQzNzUgQyAtNC4zMjgxMjUgLTEuNTYyNSAtNC42MjUgLTEuOTM3NSAtNC42MjUgLTIuNzE4NzUgQyAtNC42MjUgLTMuNDg0Mzc1IC00LjM0Mzc1IC0zLjg5MDYyNSAtMy44NDM3NSAtMy44OTA2MjUgTCAtMy42MjUgLTMuODkwNjI1IEMgLTMuMjY1NjI1IC0zLjg3NSAtMy4xMjUgLTMuNzAzMTI1IC0zLjA0Njg3NSAtMy4wMTU2MjUgQyAtMi44OTA2MjUgLTEuODQzNzUgLTIuODQzNzUgLTEuNjU2MjUgLTIuNzE4NzUgLTEuMzQzNzUgQyAtMi40NTMxMjUgLTAuNzM0Mzc1IC0yIC0wLjQyMTg3NSAtMS4zMTI1IC0wLjQyMTg3NSBDIC0wLjM3NSAtMC40MjE4NzUgMC4yMzQzNzUgLTEuMDc4MTI1IDAuMjM0Mzc1IC0yLjE0MDYyNSBDIDAuMjM0Mzc1IC0yLjc5Njg3NSAwIC0zLjMyODEyNSAtMC41NDY4NzUgLTMuOTIxODc1IEMgMCAtMy45ODQzNzUgMC4yMzQzNzUgLTQuMjM0Mzc1IDAuMjM0Mzc1IC00Ljc4MTI1IEMgMC4yMzQzNzUgLTQuOTUzMTI1IDAuMjAzMTI1IC01LjA2MjUgMC4xNDA2MjUgLTUuMzQzNzUgWiBNIC0xLjY1NjI1IC0zLjg5MDYyNSBDIC0xLjM3NSAtMy44OTA2MjUgLTEuMjAzMTI1IC0zLjgxMjUgLTAuOTY4NzUgLTMuNTYyNSBDIC0wLjY1NjI1IC0zLjIxODc1IC0wLjUgLTIuODEyNSAtMC41IC0yLjMxMjUgQyAtMC41IC0xLjY3MTg3NSAtMC44MTI1IC0xLjI5Njg3NSAtMS4zNDM3NSAtMS4yOTY4NzUgQyAtMS44OTA2MjUgLTEuMjk2ODc1IC0yLjE3MTg3NSAtMS42NTYyNSAtMi4yOTY4NzUgLTIuNTQ2ODc1IEMgLTIuNDIxODc1IC0zLjQzNzUgLTIuNDUzMTI1IC0zLjYwOTM3NSAtMi41OTM3NSAtMy44OTA2MjUgWiBNIC0xLjY1NjI1IC0zLjg5MDYyNSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtMy01Ij4KPHBhdGggZD0iTSAtNS4yMzQzNzUgLTEuNSBMIC01LjIzNDM3NSAtMC42NzE4NzUgTCAwIC0wLjY3MTg3NSBMIDAgLTEuNSBaIE0gLTcuMjk2ODc1IC0xLjUgTCAtNy4yOTY4NzUgLTAuNjU2MjUgTCAtNi4yMzQzNzUgLTAuNjU2MjUgTCAtNi4yMzQzNzUgLTEuNSBaIE0gLTcuMjk2ODc1IC0xLjUgIi8+CjwvZz4KPGcgaWQ9ImdseXBoLTMtNiI+CjxwYXRoIGQ9Ik0gLTcuMjk2ODc1IC0xLjUxNTYyNSBMIC03LjI5Njg3NSAtMC42ODc1IEwgMCAtMC42ODc1IEwgMCAtMS41MTU2MjUgWiBNIC03LjI5Njg3NSAtMS41MTU2MjUgIi8+CjwvZz4KPGcgaWQ9ImdseXBoLTMtNyI+CjxwYXRoIGQ9Ik0gLTUuMjM0Mzc1IC0yLjU0Njg3NSBMIC01LjIzNDM3NSAtMS42ODc1IEwgLTYuNjg3NSAtMS42ODc1IEwgLTYuNjg3NSAtMC44NDM3NSBMIC01LjIzNDM3NSAtMC44NDM3NSBMIC01LjIzNDM3NSAtMC4xNDA2MjUgTCAtNC41NjI1IC0wLjE0MDYyNSBMIC00LjU2MjUgLTAuODQzNzUgTCAtMC41OTM3NSAtMC44NDM3NSBDIC0wLjA2MjUgLTAuODQzNzUgMC4yMzQzNzUgLTEuMjAzMTI1IDAuMjM0Mzc1IC0xLjg1OTM3NSBDIDAuMjM0Mzc1IC0yLjA3ODEyNSAwLjIwMzEyNSAtMi4yNjU2MjUgMC4xNTYyNSAtMi41NDY4NzUgTCAtMC41NDY4NzUgLTIuNTQ2ODc1IEMgLTAuNTE1NjI1IC0yLjQyMTg3NSAtMC41IC0yLjMxMjUgLTAuNSAtMi4xNDA2MjUgQyAtMC41IC0xLjc4MTI1IC0wLjU5Mzc1IC0xLjY4NzUgLTAuOTY4NzUgLTEuNjg3NSBMIC00LjU2MjUgLTEuNjg3NSBMIC00LjU2MjUgLTIuNTQ2ODc1IFogTSAtNS4yMzQzNzUgLTIuNTQ2ODc1ICIvPgo8L2c+CjxnIGlkPSJnbHlwaC0zLTgiPgo8cGF0aCBkPSJNIC01LjIzNDM3NSAtMy44NzUgTCAtMS4xNTYyNSAtMi40Mzc1IEwgLTUuMjM0Mzc1IC0xLjA5Mzc1IEwgLTUuMjM0Mzc1IC0wLjIwMzEyNSBMIDAuMDE1NjI1IC0xLjk2ODc1IEwgMC44NDM3NSAtMS42NTYyNSBDIDEuMjE4NzUgLTEuNTE1NjI1IDEuMzU5Mzc1IC0xLjMyODEyNSAxLjM1OTM3NSAtMC45ODQzNzUgQyAxLjM1OTM3NSAtMC44NDM3NSAxLjM0Mzc1IC0wLjcxODc1IDEuMjk2ODc1IC0wLjU0Njg3NSBMIDIuMDQ2ODc1IC0wLjU0Njg3NSBDIDIuMTQwNjI1IC0wLjcwMzEyNSAyLjE4NzUgLTAuODc1IDIuMTg3NSAtMS4wOTM3NSBDIDIuMTg3NSAtMS4zNzUgMi4wOTM3NSAtMS42NTYyNSAxLjkzNzUgLTEuODc1IEMgMS43MzQzNzUgLTIuMTQwNjI1IDEuNTE1NjI1IC0yLjI5Njg3NSAxLjA5Mzc1IC0yLjQ1MzEyNSBMIC01LjIzNDM3NSAtNC43ODEyNSBaIE0gLTUuMjM0Mzc1IC0zLjg3NSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtMy05Ij4KPC9nPgo8ZyBpZD0iZ2x5cGgtMy0xMCI+CjxwYXRoIGQ9Ik0gLTUuMjM0Mzc1IC0yLjU3ODEyNSBMIC01LjIzNDM3NSAtMS43MDMxMjUgTCAtNi4wNjI1IC0xLjcwMzEyNSBDIC02LjQwNjI1IC0xLjcwMzEyNSAtNi41OTM3NSAtMS45MDYyNSAtNi41OTM3NSAtMi4yOTY4NzUgQyAtNi41OTM3NSAtMi4zNTkzNzUgLTYuNTkzNzUgLTIuMzkwNjI1IC02LjU3ODEyNSAtMi41NzgxMjUgTCAtNy4yNjU2MjUgLTIuNTc4MTI1IEMgLTcuMzEyNSAtMi4zOTA2MjUgLTcuMzEyNSAtMi4yODEyNSAtNy4zMTI1IC0yLjEwOTM3NSBDIC03LjMxMjUgLTEuMzQzNzUgLTYuODc1IC0wLjg3NSAtNi4xMjUgLTAuODc1IEwgLTUuMjM0Mzc1IC0wLjg3NSBMIC01LjIzNDM3NSAtMC4xODc1IEwgLTQuNTYyNSAtMC4xODc1IEwgLTQuNTYyNSAtMC44NzUgTCAwIC0wLjg3NSBMIDAgLTEuNzAzMTI1IEwgLTQuNTYyNSAtMS43MDMxMjUgTCAtNC41NjI1IC0yLjU3ODEyNSBaIE0gLTUuMjM0Mzc1IC0yLjU3ODEyNSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtMy0xMSI+CjxwYXRoIGQ9Ik0gLTcuMjk2ODc1IC0xLjQwNjI1IEwgLTcuMjk2ODc1IC0wLjU3ODEyNSBMIDAgLTAuNTc4MTI1IEwgMCAtMS40MDYyNSBMIC0yLjA0Njg3NSAtMS40MDYyNSBMIC0yLjg0Mzc1IC0yLjIxODc1IEwgMCAtMy45ODQzNzUgTCAwIC01LjAxNTYyNSBMIC0zLjQzNzUgLTIuODc1IEwgLTUuMjM0Mzc1IC00LjcwMzEyNSBMIC01LjIzNDM3NSAtMy42MjUgTCAtMy4wMTU2MjUgLTEuNDA2MjUgWiBNIC03LjI5Njg3NSAtMS40MDYyNSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtMy0xMiI+CjxwYXRoIGQ9Ik0gMi4xODc1IC0wLjU0Njg3NSBMIDIuMTg3NSAtMS4zNzUgTCAtMC41NDY4NzUgLTEuMzc1IEMgLTAuMDE1NjI1IC0xLjgxMjUgMC4yMzQzNzUgLTIuMzEyNSAwLjIzNDM3NSAtMi45ODQzNzUgQyAwLjIzNDM3NSAtNC4zNDM3NSAtMC44NTkzNzUgLTUuMjM0Mzc1IC0yLjUzMTI1IC01LjIzNDM3NSBDIC00LjI5Njg3NSAtNS4yMzQzNzUgLTUuMzkwNjI1IC00LjM3NSAtNS4zOTA2MjUgLTIuOTg0Mzc1IEMgLTUuMzkwNjI1IC0yLjI2NTYyNSAtNS4wNjI1IC0xLjcwMzEyNSAtNC40NTMxMjUgLTEuMzEyNSBMIC01LjIzNDM3NSAtMS4zMTI1IEwgLTUuMjM0Mzc1IC0wLjU0Njg3NSBaIE0gLTQuNjA5Mzc1IC0yLjg0Mzc1IEMgLTQuNjA5Mzc1IC0zLjc2NTYyNSAtMy43OTY4NzUgLTQuMzU5Mzc1IC0yLjU0Njg3NSAtNC4zNTkzNzUgQyAtMS4zNTkzNzUgLTQuMzU5Mzc1IC0wLjU0Njg3NSAtMy43NSAtMC41NDY4NzUgLTIuODQzNzUgQyAtMC41NDY4NzUgLTEuOTUzMTI1IC0xLjM0Mzc1IC0xLjM3NSAtMi41NzgxMjUgLTEuMzc1IEMgLTMuODEyNSAtMS4zNzUgLTQuNjA5Mzc1IC0xLjk1MzEyNSAtNC42MDkzNzUgLTIuODQzNzUgWiBNIC00LjYwOTM3NSAtMi44NDM3NSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtMy0xMyI+CjxwYXRoIGQ9Ik0gLTMuNzgxMjUgLTQuMzc1IEMgLTQuODEyNSAtNC4zNzUgLTUuMzkwNjI1IC0zLjY4NzUgLTUuMzkwNjI1IC0yLjQ4NDM3NSBDIC01LjM5MDYyNSAtMS4yNjU2MjUgLTQuNzY1NjI1IC0wLjQ2ODc1IC0zLjc5Njg3NSAtMC40Njg3NSBDIC0yLjk2ODc1IC0wLjQ2ODc1IC0yLjU3ODEyNSAtMC44OTA2MjUgLTIuMjgxMjUgLTIuMTI1IEwgLTIuMDkzNzUgLTIuOTA2MjUgQyAtMS45NTMxMjUgLTMuNDg0Mzc1IC0xLjczNDM3NSAtMy43MTg3NSAtMS4zNzUgLTMuNzE4NzUgQyAtMC44NzUgLTMuNzE4NzUgLTAuNTQ2ODc1IC0zLjIzNDM3NSAtMC41NDY4NzUgLTIuNSBDIC0wLjU0Njg3NSAtMi4wNDY4NzUgLTAuNjcxODc1IC0xLjY3MTg3NSAtMC44OTA2MjUgLTEuNDUzMTI1IEMgLTEuMDQ2ODc1IC0xLjMyODEyNSAtMS4xODc1IC0xLjI2NTYyNSAtMS41NjI1IC0xLjIxODc1IEwgLTEuNTYyNSAtMC4zNDM3NSBDIC0wLjM0Mzc1IC0wLjM3NSAwLjIzNDM3NSAtMS4wNjI1IDAuMjM0Mzc1IC0yLjQzNzUgQyAwLjIzNDM3NSAtMy43NSAtMC40MjE4NzUgLTQuNTkzNzUgLTEuNDM3NSAtNC41OTM3NSBDIC0yLjIwMzEyNSAtNC41OTM3NSAtMi42NDA2MjUgLTQuMTU2MjUgLTIuODkwNjI1IC0zLjEwOTM3NSBMIC0zLjA3ODEyNSAtMi4zMTI1IEMgLTMuMjM0Mzc1IC0xLjYyNSAtMy40NTMxMjUgLTEuMzQzNzUgLTMuODI4MTI1IC0xLjM0Mzc1IEMgLTQuMzEyNSAtMS4zNDM3NSAtNC42MjUgLTEuNzY1NjI1IC00LjYyNSAtMi40NTMxMjUgQyAtNC42MjUgLTMuMTI1IC00LjMyODEyNSAtMy40ODQzNzUgLTMuNzgxMjUgLTMuNSBaIE0gLTMuNzgxMjUgLTQuMzc1ICIvPgo8L2c+CjxnIGlkPSJnbHlwaC0zLTE0Ij4KPHBhdGggZD0iTSAwIC0yLjg0Mzc1IEwgLTUuMjM0Mzc1IC00Ljg1OTM3NSBMIC01LjIzNDM3NSAtMy45MjE4NzUgTCAtMC45ODQzNzUgLTIuNDM3NSBMIC01LjIzNDM3NSAtMS4wNDY4NzUgTCAtNS4yMzQzNzUgLTAuMDkzNzUgTCAwIC0xLjkzNzUgWiBNIDAgLTIuODQzNzUgIi8+CjwvZz4KPGcgaWQ9ImdseXBoLTMtMTUiPgo8cGF0aCBkPSJNIC0yLjM0Mzc1IC01LjEyNSBDIC0zLjE0MDYyNSAtNS4xMjUgLTMuNjI1IC01LjA2MjUgLTQuMDE1NjI1IC00LjkyMTg3NSBDIC00Ljg3NSAtNC41NzgxMjUgLTUuMzkwNjI1IC0zLjc4MTI1IC01LjM5MDYyNSAtMi43OTY4NzUgQyAtNS4zOTA2MjUgLTEuMzQzNzUgLTQuMjgxMjUgLTAuNDA2MjUgLTIuNTQ2ODc1IC0wLjQwNjI1IEMgLTAuODEyNSAtMC40MDYyNSAwLjIzNDM3NSAtMS4yOTY4NzUgMC4yMzQzNzUgLTIuNzgxMjUgQyAwLjIzNDM3NSAtMy45ODQzNzUgLTAuNDUzMTI1IC00LjgxMjUgLTEuNTkzNzUgLTUuMDE1NjI1IEwgLTEuNTkzNzUgLTQuMTg3NSBDIC0wLjkwNjI1IC0zLjk1MzEyNSAtMC41NDY4NzUgLTMuNDg0Mzc1IC0wLjU0Njg3NSAtMi44MTI1IEMgLTAuNTQ2ODc1IC0yLjI4MTI1IC0wLjc4MTI1IC0xLjgyODEyNSAtMS4yMTg3NSAtMS41NDY4NzUgQyAtMS41MTU2MjUgLTEuMzQzNzUgLTEuODEyNSAtMS4yODEyNSAtMi4zNDM3NSAtMS4yNjU2MjUgWiBNIC0zLjAxNTYyNSAtMS4yOTY4NzUgQyAtMy45ODQzNzUgLTEuMzU5Mzc1IC00LjYyNSAtMS45NTMxMjUgLTQuNjI1IC0yLjc5Njg3NSBDIC00LjYyNSAtMy42NDA2MjUgLTMuOTUzMTI1IC00LjIzNDM3NSAtMy4wMTU2MjUgLTQuMjM0Mzc1IFogTSAtMy4wMTU2MjUgLTEuMjk2ODc1ICIvPgo8L2c+CjxnIGlkPSJnbHlwaC0zLTE2Ij4KPHBhdGggZD0iTSAtNy4yOTY4NzUgLTAuNzAzMTI1IEwgMCAtMC43MDMxMjUgTCAwIC0xLjUzMTI1IEwgLTIuODkwNjI1IC0xLjUzMTI1IEMgLTMuOTUzMTI1IC0xLjUzMTI1IC00LjY1NjI1IC0yLjA5Mzc1IC00LjY1NjI1IC0yLjk1MzEyNSBDIC00LjY1NjI1IC0zLjIzNDM3NSAtNC41NzgxMjUgLTMuNDg0Mzc1IC00LjQzNzUgLTMuNjg3NSBDIC00LjI1IC0zLjkzNzUgLTQgLTQuMDMxMjUgLTMuNjI1IC00LjAzMTI1IEwgMCAtNC4wMzEyNSBMIDAgLTQuODU5Mzc1IEwgLTMuOTUzMTI1IC00Ljg1OTM3NSBDIC00Ljg0Mzc1IC00Ljg1OTM3NSAtNS4zOTA2MjUgLTQuMjM0Mzc1IC01LjM5MDYyNSAtMy4yMDMxMjUgQyAtNS4zOTA2MjUgLTIuNDY4NzUgLTUuMTU2MjUgLTIuMDE1NjI1IC00LjUxNTYyNSAtMS41MzEyNSBMIC03LjI5Njg3NSAtMS41MzEyNSBaIE0gLTcuMjk2ODc1IC0wLjcwMzEyNSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtMy0xNyI+CjxwYXRoIGQ9Ik0gLTMuNDg0Mzc1IC00LjcwMzEyNSBDIC0zLjk4NDM3NSAtNC42NzE4NzUgLTQuMzEyNSAtNC41NjI1IC00LjYwOTM3NSAtNC4zNTkzNzUgQyAtNS4wOTM3NSAtNCAtNS4zOTA2MjUgLTMuMzc1IC01LjM5MDYyNSAtMi42NDA2MjUgQyAtNS4zOTA2MjUgLTEuMjE4NzUgLTQuMjY1NjI1IC0wLjMxMjUgLTIuNTMxMjUgLTAuMzEyNSBDIC0wLjg0Mzc1IC0wLjMxMjUgMC4yMzQzNzUgLTEuMjAzMTI1IDAuMjM0Mzc1IC0yLjYyNSBDIDAuMjM0Mzc1IC0zLjg3NSAtMC41MTU2MjUgLTQuNjcxODc1IC0xLjc5Njg3NSAtNC43NjU2MjUgTCAtMS43OTY4NzUgLTMuOTM3NSBDIC0wLjk1MzEyNSAtMy43OTY4NzUgLTAuNTQ2ODc1IC0zLjM1OTM3NSAtMC41NDY4NzUgLTIuNjU2MjUgQyAtMC41NDY4NzUgLTEuNzM0Mzc1IC0xLjI5Njg3NSAtMS4xODc1IC0yLjUzMTI1IC0xLjE4NzUgQyAtMy44NDM3NSAtMS4xODc1IC00LjYyNSAtMS43MTg3NSAtNC42MjUgLTIuNjI1IEMgLTQuNjI1IC0zLjMyODEyNSAtNC4yMDMxMjUgLTMuNzY1NjI1IC0zLjQ4NDM3NSAtMy44NzUgWiBNIC0zLjQ4NDM3NSAtNC43MDMxMjUgIi8+CjwvZz4KPGcgaWQ9ImdseXBoLTQtMCI+CjxwYXRoIGQ9Ik0gNC44MTI1IC0wLjgyODEyNSBMIDEuMjY1NjI1IC0wLjgyODEyNSBDIDEuMzQzNzUgLTEuMzkwNjI1IDEuNjU2MjUgLTEuNzUgMi40ODQzNzUgLTIuMjY1NjI1IEwgMy40MjE4NzUgLTIuNzk2ODc1IEMgNC4zNzUgLTMuMzEyNSA0Ljg1OTM3NSAtNC4wMTU2MjUgNC44NTkzNzUgLTQuODU5Mzc1IEMgNC44NTkzNzUgLTUuNDM3NSA0LjYyNSAtNS45Njg3NSA0LjIzNDM3NSAtNi4zNDM3NSBDIDMuODI4MTI1IC02LjcwMzEyNSAzLjMyODEyNSAtNi44NzUgMi43MDMxMjUgLTYuODc1IEMgMS44NDM3NSAtNi44NzUgMS4yMDMxMjUgLTYuNTYyNSAwLjg0Mzc1IC01Ljk2ODc1IEMgMC41OTM3NSAtNS42MDkzNzUgMC41IC01LjE4NzUgMC40Njg3NSAtNC41IEwgMS4zMTI1IC00LjUgQyAxLjM0Mzc1IC00Ljk1MzEyNSAxLjM5MDYyNSAtNS4yMzQzNzUgMS41MTU2MjUgLTUuNDY4NzUgQyAxLjczNDM3NSAtNS44NzUgMi4xNzE4NzUgLTYuMTQwNjI1IDIuNjcxODc1IC02LjE0MDYyNSBDIDMuNDIxODc1IC02LjE0MDYyNSA0IC01LjU5Mzc1IDQgLTQuODQzNzUgQyA0IC00LjI5Njg3NSAzLjY4NzUgLTMuODEyNSAzLjA5Mzc1IC0zLjQ4NDM3NSBMIDIuMjE4NzUgLTIuOTY4NzUgQyAwLjgxMjUgLTIuMTU2MjUgMC40MDYyNSAtMS41MTU2MjUgMC4zMjgxMjUgLTAuMDE1NjI1IEwgNC44MTI1IC0wLjAxNTYyNSBaIE0gNC44MTI1IC0wLjgyODEyNSAiLz4KPC9nPgo8ZyBpZD0iZ2x5cGgtNC0xIj4KPHBhdGggZD0iTSAyLjA5Mzc1IC0zLjE1NjI1IEwgMi41NjI1IC0zLjE1NjI1IEMgMy40Njg3NSAtMy4xNTYyNSAzLjk1MzEyNSAtMi43MzQzNzUgMy45NTMxMjUgLTEuOTA2MjUgQyAzLjk1MzEyNSAtMS4wNDY4NzUgMy40MjE4NzUgLTAuNTE1NjI1IDIuNTYyNSAtMC41MTU2MjUgQyAxLjY0MDYyNSAtMC41MTU2MjUgMS4yMDMxMjUgLTAuOTg0Mzc1IDEuMTQwNjI1IC0yIEwgMC4yOTY4NzUgLTIgQyAwLjM0Mzc1IC0xLjQzNzUgMC40Mzc1IC0xLjA3ODEyNSAwLjU5Mzc1IC0wLjc4MTI1IEMgMC45NTMxMjUgLTAuMTA5Mzc1IDEuNjA5Mzc1IDAuMjE4NzUgMi41MzEyNSAwLjIxODc1IEMgMy45MDYyNSAwLjIxODc1IDQuODEyNSAtMC42MjUgNC44MTI1IC0xLjkyMTg3NSBDIDQuODEyNSAtMi43OTY4NzUgNC40Njg3NSAtMy4yNjU2MjUgMy42NzE4NzUgLTMuNTQ2ODc1IEMgNC4yOTY4NzUgLTMuODEyNSA0LjYwOTM3NSAtNC4yODEyNSA0LjYwOTM3NSAtNC45ODQzNzUgQyA0LjYwOTM3NSAtNi4xNTYyNSAzLjg0Mzc1IC02Ljg3NSAyLjU2MjUgLTYuODc1IEMgMS4yMDMxMjUgLTYuODc1IDAuNDY4NzUgLTYuMTA5Mzc1IDAuNDUzMTI1IC00LjY1NjI1IEwgMS4yODEyNSAtNC42NTYyNSBDIDEuMjk2ODc1IC01LjA3ODEyNSAxLjMyODEyNSAtNS4zMTI1IDEuNDM3NSAtNS41MTU2MjUgQyAxLjYyNSAtNS45MDYyNSAyLjA0Njg3NSAtNi4xNDA2MjUgMi41NjI1IC02LjE0MDYyNSBDIDMuMzEyNSAtNi4xNDA2MjUgMy43NSAtNS42ODc1IDMuNzUgLTQuOTUzMTI1IEMgMy43NSAtNC40Njg3NSAzLjU3ODEyNSAtNC4xNzE4NzUgMy4yMTg3NSAtNC4wMTU2MjUgQyAyLjk4NDM3NSAtMy45MDYyNSAyLjY3MTg3NSAtMy44NzUgMi4wOTM3NSAtMy44NTkzNzUgWiBNIDIuMDkzNzUgLTMuMTU2MjUgIi8+CjwvZz4KPGcgaWQ9ImdseXBoLTQtMiI+CjxwYXRoIGQ9Ik0gMy4xMDkzNzUgLTEuNjU2MjUgTCAzLjEwOTM3NSAwIEwgMy45Mzc1IDAgTCAzLjkzNzUgLTEuNjU2MjUgTCA0LjkzNzUgLTEuNjU2MjUgTCA0LjkzNzUgLTIuNDA2MjUgTCAzLjkzNzUgLTIuNDA2MjUgTCAzLjkzNzUgLTYuODc1IEwgMy4zMjgxMjUgLTYuODc1IEwgMC4yNjU2MjUgLTIuNTQ2ODc1IEwgMC4yNjU2MjUgLTEuNjU2MjUgWiBNIDMuMTA5Mzc1IC0yLjQwNjI1IEwgMSAtMi40MDYyNSBMIDMuMTA5Mzc1IC01LjQzNzUgWiBNIDMuMTA5Mzc1IC0yLjQwNjI1ICIvPgo8L2c+CjxnIGlkPSJnbHlwaC00LTMiPgo8cGF0aCBkPSJNIDQuNTE1NjI1IC02LjczNDM3NSBMIDEuMDQ2ODc1IC02LjczNDM3NSBMIDAuNTQ2ODc1IC0zLjA2MjUgTCAxLjMxMjUgLTMuMDYyNSBDIDEuNzAzMTI1IC0zLjUzMTI1IDIuMDMxMjUgLTMuNzAzMTI1IDIuNTYyNSAtMy43MDMxMjUgQyAzLjQ1MzEyNSAtMy43MDMxMjUgNC4wMTU2MjUgLTMuMDc4MTI1IDQuMDE1NjI1IC0yLjA3ODEyNSBDIDQuMDE1NjI1IC0xLjEwOTM3NSAzLjQ1MzEyNSAtMC41MTU2MjUgMi41NDY4NzUgLTAuNTE1NjI1IEMgMS44MTI1IC0wLjUxNTYyNSAxLjM3NSAtMC44OTA2MjUgMS4xNzE4NzUgLTEuNjU2MjUgTCAwLjMyODEyNSAtMS42NTYyNSBDIDAuNDUzMTI1IC0xLjEwOTM3NSAwLjU0Njg3NSAtMC44NDM3NSAwLjczNDM3NSAtMC41OTM3NSBDIDEuMTI1IC0wLjA3ODEyNSAxLjgxMjUgMC4yMTg3NSAyLjU2MjUgMC4yMTg3NSBDIDMuOTIxODc1IDAuMjE4NzUgNC44NzUgLTAuNzY1NjI1IDQuODc1IC0yLjE4NzUgQyA0Ljg3NSAtMy41MzEyNSAzLjk4NDM3NSAtNC40Mzc1IDIuNzAzMTI1IC00LjQzNzUgQyAyLjIxODc1IC00LjQzNzUgMS44NDM3NSAtNC4zMTI1IDEuNDUzMTI1IC00LjAzMTI1IEwgMS43MTg3NSAtNS45MDYyNSBMIDQuNTE1NjI1IC01LjkwNjI1IFogTSA0LjUxNTYyNSAtNi43MzQzNzUgIi8+CjwvZz4KPC9nPgo8Y2xpcFBhdGggaWQ9ImNsaXAtMCI+CjxwYXRoIGNsaXAtcnVsZT0ibm9uemVybyIgZD0iTSAzNS40NTcwMzEgNC45ODA0NjkgTCA0NTcuMTU2MjUgNC45ODA0NjkgTCA0NTcuMTU2MjUgMjY3LjU0Mjk2OSBMIDM1LjQ1NzAzMSAyNjcuNTQyOTY5IFogTSAzNS40NTcwMzEgNC45ODA0NjkgIi8+CjwvY2xpcFBhdGg+CjxjbGlwUGF0aCBpZD0iY2xpcC0xIj4KPHBhdGggY2xpcC1ydWxlPSJub256ZXJvIiBkPSJNIDM1LjQ1NzAzMSA0Ljk4MDQ2OSBMIDQ1Ny4xNTYyNSA0Ljk4MDQ2OSBMIDQ1Ny4xNTYyNSAyNjcuNTQyOTY5IEwgMzUuNDU3MDMxIDI2Ny41NDI5NjkgWiBNIDM1LjQ1NzAzMSA0Ljk4MDQ2OSAiLz4KPC9jbGlwUGF0aD4KPC9kZWZzPgo8cmVjdCB4PSItNTAuNCIgeT0iLTMwLjIiIHdpZHRoPSI2MDQuOCIgaGVpZ2h0PSIzNjIuNCIgZmlsbD0icmdiKDEwMCUsIDEwMCUsIDEwMCUpIiBmaWxsLW9wYWNpdHk9IjEiLz4KPHJlY3QgeD0iLTUwLjQiIHk9Ii0zMC4yIiB3aWR0aD0iNjA0LjgiIGhlaWdodD0iMzYyLjQiIGZpbGw9InJnYigxMDAlLCAxMDAlLCAxMDAlKSIgZmlsbC1vcGFjaXR5PSIxIi8+CjxwYXRoIGZpbGw9Im5vbmUiIHN0cm9rZS13aWR0aD0iMC45Njk5OCIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIiBzdHJva2U9InJnYigxMDAlLCAxMDAlLCAxMDAlKSIgc3Ryb2tlLW9wYWNpdHk9IjEiIHN0cm9rZS1taXRlcmxpbWl0PSIxMCIgZD0iTSAwIDMwMiBMIDUwNCAzMDIgTCA1MDQgMCBMIDAgMCBaIE0gMCAzMDIgIi8+CjxnIGNsaXAtcGF0aD0idXJsKCNjbGlwLTApIj4KPHBhdGggZmlsbC1ydWxlPSJub256ZXJvIiBmaWxsPSJyZ2IoMTAwJSwgMTAwJSwgMTAwJSkiIGZpbGwtb3BhY2l0eT0iMSIgZD0iTSAzNS40NTcwMzEgMjY3LjU0Mjk2OSBMIDQ1Ny4xNTYyNSAyNjcuNTQyOTY5IEwgNDU3LjE1NjI1IDQuOTgwNDY5IEwgMzUuNDU3MDMxIDQuOTgwNDY5IFogTSAzNS40NTcwMzEgMjY3LjU0Mjk2OSAiLz4KPC9nPgo8cGF0aCBmaWxsPSJub25lIiBzdHJva2Utd2lkdGg9IjEuMDY2OTc4IiBzdHJva2UtbGluZWNhcD0iYnV0dCIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIgc3Ryb2tlPSJyZ2IoMCUsIDAlLCAwJSkiIHN0cm9rZS1vcGFjaXR5PSIxIiBzdHJva2UtbWl0ZXJsaW1pdD0iMTAiIGQ9Ik0gNTQuNjI1IDIyOS4zNTU0NjkgTCA2NC43MTQ4NDQgMjE4LjA0Mjk2OSBMIDc0LjgwMDc4MSAyMDkuMjQ2MDk0IEwgODQuODkwNjI1IDIwMS43MzA0NjkgTCA5NC45ODA0NjkgMTk1LjAxMTcxOSBMIDEwNS4wNjY0MDYgMTg4Ljg1NTQ2OSBMIDExNS4xNTYyNSAxODMuMTA1NDY5IEwgMTI1LjI0NjA5NCAxNzcuNjc1NzgxIEwgMTM1LjMzMjAzMSAxNzIuNDkyMTg4IEwgMTQ1LjQyMTg3NSAxNjcuNTExNzE5IEwgMTU1LjUxMTcxOSAxNjIuNjk1MzEyIEwgMTY1LjU5NzY1NiAxNTguMDExNzE5IEwgMTc1LjY4NzUgMTUzLjQ0MTQwNiBMIDE4NS43NzczNDQgMTQ4Ljk2MDkzOCBMIDE5NS44NjMyODEgMTQ0LjU1MDc4MSBMIDIwNS45NTMxMjUgMTQwLjIwMzEyNSBMIDIxNi4wNDI5NjkgMTM1Ljg5ODQzOCBMIDIyNi4xMjg5MDYgMTMxLjYyNSBMIDIzNi4yMTg3NSAxMjcuMzc1IEwgMjQ2LjMwODU5NCAxMjMuMTM2NzE5IEwgMjU2LjM5NDUzMSAxMTguODk0NTMxIEwgMjY2LjQ4NDM3NSAxMTQuNjQ0NTMxIEwgMjc2LjU3NDIxOSAxMTAuMzc1IEwgMjg2LjY2MDE1NiAxMDYuMDcwMzEyIEwgMjk2Ljc1IDEwMS43MTg3NSBMIDMwNi44Mzk4NDQgOTcuMzA4NTk0IEwgMzE2LjkyNTc4MSA5Mi44MjgxMjUgTCAzMjcuMDE1NjI1IDg4LjI1NzgxMiBMIDMzNy4xMDU0NjkgODMuNTc0MjE5IEwgMzQ3LjE5MTQwNiA3OC43NTc4MTIgTCAzNTcuMjgxMjUgNzMuNzc3MzQ0IEwgMzY3LjM2NzE4OCA2OC41OTM3NSBMIDM3Ny40NTcwMzEgNjMuMTY0MDYyIEwgMzg3LjU0Njg3NSA1Ny40MTQwNjIgTCAzOTcuNjMyODEyIDUxLjI1NzgxMiBMIDQwNy43MjI2NTYgNDQuNTQyOTY5IEwgNDE3LjgxMjUgMzcuMDIzNDM4IEwgNDI3Ljg5ODQzOCAyOC4yMjY1NjIgTCA0MzcuOTg4MjgxIDE2LjkxNDA2MiAiLz4KPHBhdGggZmlsbD0ibm9uZSIgc3Ryb2tlLXdpZHRoPSIxLjA2Njk3OCIgc3Ryb2tlLWxpbmVjYXA9ImJ1dHQiIHN0cm9rZS1saW5lam9pbj0icm91bmQiIHN0cm9rZT0icmdiKDM2LjQ3MDU4OCUsIDM2LjQ3MDU4OCUsIDM2LjQ3MDU4OCUpIiBzdHJva2Utb3BhY2l0eT0iMSIgc3Ryb2tlLWRhc2hhcnJheT0iMi4xMzM5NTcgMi4xMzM5NTciIHN0cm9rZS1taXRlcmxpbWl0PSIxMCIgZD0iTSA1NC42MjUgMjQ4LjIyMjY1NiBMIDY0LjcxNDg0NCAyNDQuNTk3NjU2IEwgNzQuODAwNzgxIDI0MS41OTc2NTYgTCA4NC44OTA2MjUgMjM4Ljg2MzI4MSBMIDk0Ljk4MDQ2OSAyMzYuMjYxNzE5IEwgMTA1LjA2NjQwNiAyMzMuNzE4NzUgTCAxMTUuMTU2MjUgMjMxLjE4NzUgTCAxMjUuMjQ2MDk0IDIyOC42MzY3MTkgTCAxMzUuMzMyMDMxIDIyNi4wMzkwNjIgTCAxNDUuNDIxODc1IDIyMy4zNzEwOTQgTCAxNTUuNTExNzE5IDIyMC42MjEwOTQgTCAxNjUuNTk3NjU2IDIxNy43Njk1MzEgTCAxNzUuNjg3NSAyMTQuODA0Njg4IEwgMTg1Ljc3NzM0NCAyMTEuNzA3MDMxIEwgMTk1Ljg2MzI4MSAyMDguNDY4NzUgTCAyMDUuOTUzMTI1IDIwNS4wNzQyMTkgTCAyMTYuMDQyOTY5IDIwMS41MTE3MTkgTCAyMjYuMTI4OTA2IDE5Ny43Njk1MzEgTCAyMzYuMjE4NzUgMTkzLjgzNTkzOCBMIDI0Ni4zMDg1OTQgMTg5LjcwMzEyNSBMIDI1Ni4zOTQ1MzEgMTg1LjM1NTQ2OSBMIDI2Ni40ODQzNzUgMTgwLjc4OTA2MiBMIDI3Ni41NzQyMTkgMTc1Ljk4ODI4MSBMIDI4Ni42NjAxNTYgMTcwLjk0MTQwNiBMIDI5Ni43NSAxNjUuNjM2NzE5IEwgMzA2LjgzOTg0NCAxNjAuMDU4NTk0IEwgMzE2LjkyNTc4MSAxNTQuMTkxNDA2IEwgMzI3LjAxNTYyNSAxNDguMDE1NjI1IEwgMzM3LjEwNTQ2OSAxNDEuNSBMIDM0Ny4xOTE0MDYgMTM0LjYxNzE4OCBMIDM1Ny4yODEyNSAxMjcuMzIwMzEyIEwgMzY3LjM2NzE4OCAxMTkuNTU0Njg4IEwgMzc3LjQ1NzAzMSAxMTEuMjQ2MDk0IEwgMzg3LjU0Njg3NSAxMDIuMjgxMjUgTCAzOTcuNjMyODEyIDkyLjUwNzgxMiBMIDQwNy43MjI2NTYgODEuNjc1NzgxIEwgNDE3LjgxMjUgNjkuMzc1IEwgNDI3Ljg5ODQzOCA1NC43ODUxNTYgTCA0MzcuOTg4MjgxIDM1Ljc4NTE1NiAiLz4KPHBhdGggZmlsbD0ibm9uZSIgc3Ryb2tlLXdpZHRoPSIxLjA2Njk3OCIgc3Ryb2tlLWxpbmVjYXA9ImJ1dHQiIHN0cm9rZS1saW5lam9pbj0icm91bmQiIHN0cm9rZT0icmdiKDQ5LjgwMzkyMiUsIDQ5LjgwMzkyMiUsIDQ5LjgwMzkyMiUpIiBzdHJva2Utb3BhY2l0eT0iMSIgc3Ryb2tlLWRhc2hhcnJheT0iNC4yNjc5MTMgMi4xMzM5NTciIHN0cm9rZS1taXRlcmxpbWl0PSIxMCIgZD0iTSA1NC42MjUgMjUzLjk2ODc1IEwgNjQuNzE0ODQ0IDI1Mi44NDM3NSBMIDc0LjgwMDc4MSAyNTEuODQ3NjU2IEwgODQuODkwNjI1IDI1MC44Nzg5MDYgTCA5NC45ODA0NjkgMjQ5LjkwMjM0NCBMIDEwNS4wNjY0MDYgMjQ4Ljg5MDYyNSBMIDExNS4xNTYyNSAyNDcuODI0MjE5IEwgMTI1LjI0NjA5NCAyNDYuNjk1MzEyIEwgMTM1LjMzMjAzMSAyNDUuNDg4MjgxIEwgMTQ1LjQyMTg3NSAyNDQuMTg3NSBMIDE1NS41MTE3MTkgMjQyLjc4MTI1IEwgMTY1LjU5NzY1NiAyNDEuMjU3ODEyIEwgMTc1LjY4NzUgMjM5LjYwNTQ2OSBMIDE4NS43NzczNDQgMjM3LjgwNDY4OCBMIDE5NS44NjMyODEgMjM1Ljg0Mzc1IEwgMjA1Ljk1MzEyNSAyMzMuNzAzMTI1IEwgMjE2LjA0Mjk2OSAyMzEuMzY3MTg4IEwgMjI2LjEyODkwNiAyMjguODEyNSBMIDIzNi4yMTg3NSAyMjYuMDI3MzQ0IEwgMjQ2LjMwODU5NCAyMjIuOTg0Mzc1IEwgMjU2LjM5NDUzMSAyMTkuNjY0MDYyIEwgMjY2LjQ4NDM3NSAyMTYuMDM5MDYyIEwgMjc2LjU3NDIxOSAyMTIuMDgyMDMxIEwgMjg2LjY2MDE1NiAyMDcuNzYxNzE5IEwgMjk2Ljc1IDIwMy4wNTQ2ODggTCAzMDYuODM5ODQ0IDE5Ny45MjE4NzUgTCAzMTYuOTI1NzgxIDE5Mi4zMjgxMjUgTCAzMjcuMDE1NjI1IDE4Ni4yMjY1NjIgTCAzMzcuMTA1NDY5IDE3OS41NzQyMTkgTCAzNDcuMTkxNDA2IDE3Mi4zMDg1OTQgTCAzNTcuMjgxMjUgMTY0LjM2MzI4MSBMIDM2Ny4zNjcxODggMTU1LjY2MDE1NiBMIDM3Ny40NTcwMzEgMTQ2LjA3ODEyNSBMIDM4Ny41NDY4NzUgMTM1LjQ3MjY1NiBMIDM5Ny42MzI4MTIgMTIzLjYyODkwNiBMIDQwNy43MjI2NTYgMTEwLjIxMDkzOCBMIDQxNy44MTI1IDk0LjY1NjI1IEwgNDI3Ljg5ODQzOCA3NS44NjcxODggTCA0MzcuOTg4MjgxIDUwLjk4NDM3NSAiLz4KPHBhdGggZmlsbD0ibm9uZSIgc3Ryb2tlLXdpZHRoPSIxLjA2Njk3OCIgc3Ryb2tlLWxpbmVjYXA9ImJ1dHQiIHN0cm9rZS1saW5lam9pbj0icm91bmQiIHN0cm9rZT0icmdiKDYwJSwgNjAlLCA2MCUpIiBzdHJva2Utb3BhY2l0eT0iMSIgc3Ryb2tlLWRhc2hhcnJheT0iNC4yNjc5MTMgNC4yNjc5MTMiIHN0cm9rZS1taXRlcmxpbWl0PSIxMCIgZD0iTSA1NC42MjUgMjU1LjYwOTM3NSBMIDY0LjcxNDg0NCAyNTUuMjU3ODEyIEwgNzQuODAwNzgxIDI1NC45Mjk2ODggTCA4NC44OTA2MjUgMjU0LjU5Mzc1IEwgOTQuOTgwNDY5IDI1NC4yMzgyODEgTCAxMDUuMDY2NDA2IDI1My44NDc2NTYgTCAxMTUuMTU2MjUgMjUzLjQyMTg3NSBMIDEyNS4yNDYwOTQgMjUyLjk0NTMxMiBMIDEzNS4zMzIwMzEgMjUyLjQxNzk2OSBMIDE0NS40MjE4NzUgMjUxLjgyODEyNSBMIDE1NS41MTE3MTkgMjUxLjE2NDA2MiBMIDE2NS41OTc2NTYgMjUwLjQxNDA2MiBMIDE3NS42ODc1IDI0OS41NzAzMTIgTCAxODUuNzc3MzQ0IDI0OC42MTcxODggTCAxOTUuODYzMjgxIDI0Ny41MzkwNjIgTCAyMDUuOTUzMTI1IDI0Ni4zMjAzMTIgTCAyMTYuMDQyOTY5IDI0NC45NDE0MDYgTCAyMjYuMTI4OTA2IDI0My4zODI4MTIgTCAyMzYuMjE4NzUgMjQxLjYyMTA5NCBMIDI0Ni4zMDg1OTQgMjM5LjYyODkwNiBMIDI1Ni4zOTQ1MzEgMjM3LjM3NSBMIDI2Ni40ODQzNzUgMjM0LjgyNDIxOSBMIDI3Ni41NzQyMTkgMjMxLjk0NTMxMiBMIDI4Ni42NjAxNTYgMjI4LjY5NTMxMiBMIDI5Ni43NSAyMjUuMDIzNDM4IEwgMzA2LjgzOTg0NCAyMjAuODc1IEwgMzE2LjkyNTc4MSAyMTYuMTk1MzEyIEwgMzI3LjAxNTYyNSAyMTAuOTEwMTU2IEwgMzM3LjEwNTQ2OSAyMDQuOTQxNDA2IEwgMzQ3LjE5MTQwNiAxOTguMjAzMTI1IEwgMzU3LjI4MTI1IDE5MC41NzgxMjUgTCAzNjcuMzY3MTg4IDE4MS45NDUzMTIgTCAzNzcuNDU3MDMxIDE3Mi4xNDQ1MzEgTCAzODcuNTQ2ODc1IDE2MC45NjA5MzggTCAzOTcuNjMyODEyIDE0OC4xMTMyODEgTCA0MDcuNzIyNjU2IDEzMy4xNzU3ODEgTCA0MTcuODEyNSAxMTUuNDM3NSBMIDQyNy44OTg0MzggOTMuNTMxMjUgTCA0MzcuOTg4MjgxIDYzLjk0NTMxMiAiLz4KPGcgY2xpcC1wYXRoPSJ1cmwoI2NsaXAtMSkiPgo8cGF0aCBmaWxsPSJub25lIiBzdHJva2Utd2lkdGg9IjAuODUzNTgzIiBzdHJva2UtbGluZWNhcD0icm91bmQiIHN0cm9rZS1saW5lam9pbj0icm91bmQiIHN0cm9rZT0icmdiKDAlLCAwJSwgMCUpIiBzdHJva2Utb3BhY2l0eT0iMSIgc3Ryb2tlLW1pdGVybGltaXQ9IjEwIiBkPSJNIDM1LjQ1NzAzMSAyNjcuNTQyOTY5IEwgNDU3LjE1NjI1IDI2Ny41NDI5NjkgTCA0NTcuMTU2MjUgNC45ODA0NjkgTCAzNS40NTcwMzEgNC45ODA0NjkgWiBNIDM1LjQ1NzAzMSAyNjcuNTQyOTY5ICIvPgo8L2c+CjxnIGZpbGw9InJnYigwJSwgMCUsIDAlKSIgZmlsbC1vcGFjaXR5PSIxIj4KPHVzZSB4bGluazpocmVmPSIjZ2x5cGgtMC0wIiB4PSIxOC40NzI2NTYiIHk9IjI1OS4zMzAwNzgiLz4KPHVzZSB4bGluazpocmVmPSIjZ2x5cGgtMC0xIiB4PSIyMy40NzI2NTYiIHk9IjI1OS4zMzAwNzgiLz4KPHVzZSB4bGluazpocmVmPSIjZ2x5cGgtMC0wIiB4PSIyNi40NzI2NTYiIHk9IjI1OS4zMzAwNzgiLz4KPC9nPgo8ZyBmaWxsPSJyZ2IoMCUsIDAlLCAwJSkiIGZpbGwtb3BhY2l0eT0iMSI+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTAtMCIgeD0iMTguNDcyNjU2IiB5PSIyMDYuMDc2MTcyIi8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTAtMSIgeD0iMjMuNDcyNjU2IiB5PSIyMDYuMDc2MTcyIi8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTAtMiIgeD0iMjYuNDcyNjU2IiB5PSIyMDYuMDc2MTcyIi8+CjwvZz4KPGcgZmlsbD0icmdiKDAlLCAwJSwgMCUpIiBmaWxsLW9wYWNpdHk9IjEiPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0wLTAiIHg9IjE4LjQ3MjY1NiIgeT0iMTUyLjgyMjI2NiIvPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0wLTEiIHg9IjIzLjQ3MjY1NiIgeT0iMTUyLjgyMjI2NiIvPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0wLTMiIHg9IjI2LjQ3MjY1NiIgeT0iMTUyLjgyMjI2NiIvPgo8L2c+CjxnIGZpbGw9InJnYigwJSwgMCUsIDAlKSIgZmlsbC1vcGFjaXR5PSIxIj4KPHVzZSB4bGluazpocmVmPSIjZ2x5cGgtMC0wIiB4PSIxOC40NzI2NTYiIHk9Ijk5LjU2ODM1OSIvPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0wLTEiIHg9IjIzLjQ3MjY1NiIgeT0iOTkuNTY4MzU5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTAtNCIgeD0iMjYuNDcyNjU2IiB5PSI5OS41NjgzNTkiLz4KPC9nPgo8ZyBmaWxsPSJyZ2IoMCUsIDAlLCAwJSkiIGZpbGwtb3BhY2l0eT0iMSI+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTAtMCIgeD0iMTguNDcyNjU2IiB5PSI0Ni4zMTQ0NTMiLz4KPHVzZSB4bGluazpocmVmPSIjZ2x5cGgtMC0xIiB4PSIyMy40NzI2NTYiIHk9IjQ2LjMxNDQ1MyIvPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0wLTUiIHg9IjI2LjQ3MjY1NiIgeT0iNDYuMzE0NDUzIi8+CjwvZz4KPHBhdGggZmlsbD0ibm9uZSIgc3Ryb2tlLXdpZHRoPSIwLjY0MDE4NyIgc3Ryb2tlLWxpbmVjYXA9ImJ1dHQiIHN0cm9rZS1saW5lam9pbj0icm91bmQiIHN0cm9rZT0icmdiKDAlLCAwJSwgMCUpIiBzdHJva2Utb3BhY2l0eT0iMSIgc3Ryb2tlLW1pdGVybGltaXQ9IjEwIiBkPSJNIDM2LjcwMzEyNSAyNTYuMjY5NTMxIEwgMzUuNDU3MDMxIDI1Ni4yNjk1MzEgIi8+CjxwYXRoIGZpbGw9Im5vbmUiIHN0cm9rZS13aWR0aD0iMC42NDAxODciIHN0cm9rZS1saW5lY2FwPSJidXR0IiBzdHJva2UtbGluZWpvaW49InJvdW5kIiBzdHJva2U9InJnYigwJSwgMCUsIDAlKSIgc3Ryb2tlLW9wYWNpdHk9IjEiIHN0cm9rZS1taXRlcmxpbWl0PSIxMCIgZD0iTSAzNi43MDMxMjUgMjAzLjAxNTYyNSBMIDM1LjQ1NzAzMSAyMDMuMDE1NjI1ICIvPgo8cGF0aCBmaWxsPSJub25lIiBzdHJva2Utd2lkdGg9IjAuNjQwMTg3IiBzdHJva2UtbGluZWNhcD0iYnV0dCIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIgc3Ryb2tlPSJyZ2IoMCUsIDAlLCAwJSkiIHN0cm9rZS1vcGFjaXR5PSIxIiBzdHJva2UtbWl0ZXJsaW1pdD0iMTAiIGQ9Ik0gMzYuNzAzMTI1IDE0OS43NjE3MTkgTCAzNS40NTcwMzEgMTQ5Ljc2MTcxOSAiLz4KPHBhdGggZmlsbD0ibm9uZSIgc3Ryb2tlLXdpZHRoPSIwLjY0MDE4NyIgc3Ryb2tlLWxpbmVjYXA9ImJ1dHQiIHN0cm9rZS1saW5lam9pbj0icm91bmQiIHN0cm9rZT0icmdiKDAlLCAwJSwgMCUpIiBzdHJva2Utb3BhY2l0eT0iMSIgc3Ryb2tlLW1pdGVybGltaXQ9IjEwIiBkPSJNIDM2LjcwMzEyNSA5Ni41MDc4MTIgTCAzNS40NTcwMzEgOTYuNTA3ODEyICIvPgo8cGF0aCBmaWxsPSJub25lIiBzdHJva2Utd2lkdGg9IjAuNjQwMTg3IiBzdHJva2UtbGluZWNhcD0iYnV0dCIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIgc3Ryb2tlPSJyZ2IoMCUsIDAlLCAwJSkiIHN0cm9rZS1vcGFjaXR5PSIxIiBzdHJva2UtbWl0ZXJsaW1pdD0iMTAiIGQ9Ik0gMzYuNzAzMTI1IDQzLjI1MzkwNiBMIDM1LjQ1NzAzMSA0My4yNTM5MDYgIi8+CjxwYXRoIGZpbGw9Im5vbmUiIHN0cm9rZS13aWR0aD0iMC42NDAxODciIHN0cm9rZS1saW5lY2FwPSJidXR0IiBzdHJva2UtbGluZWpvaW49InJvdW5kIiBzdHJva2U9InJnYigwJSwgMCUsIDAlKSIgc3Ryb2tlLW9wYWNpdHk9IjEiIHN0cm9rZS1taXRlcmxpbWl0PSIxMCIgZD0iTSA0NC41MzUxNTYgMjY2LjI5Njg3NSBMIDQ0LjUzNTE1NiAyNjcuNTQyOTY5ICIvPgo8cGF0aCBmaWxsPSJub25lIiBzdHJva2Utd2lkdGg9IjAuNjQwMTg3IiBzdHJva2UtbGluZWNhcD0iYnV0dCIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIgc3Ryb2tlPSJyZ2IoMCUsIDAlLCAwJSkiIHN0cm9rZS1vcGFjaXR5PSIxIiBzdHJva2UtbWl0ZXJsaW1pdD0iMTAiIGQ9Ik0gMTQ1LjQyMTg3NSAyNjYuMjk2ODc1IEwgMTQ1LjQyMTg3NSAyNjcuNTQyOTY5ICIvPgo8cGF0aCBmaWxsPSJub25lIiBzdHJva2Utd2lkdGg9IjAuNjQwMTg3IiBzdHJva2UtbGluZWNhcD0iYnV0dCIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIgc3Ryb2tlPSJyZ2IoMCUsIDAlLCAwJSkiIHN0cm9rZS1vcGFjaXR5PSIxIiBzdHJva2UtbWl0ZXJsaW1pdD0iMTAiIGQ9Ik0gMjQ2LjMwODU5NCAyNjYuMjk2ODc1IEwgMjQ2LjMwODU5NCAyNjcuNTQyOTY5ICIvPgo8cGF0aCBmaWxsPSJub25lIiBzdHJva2Utd2lkdGg9IjAuNjQwMTg3IiBzdHJva2UtbGluZWNhcD0iYnV0dCIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIgc3Ryb2tlPSJyZ2IoMCUsIDAlLCAwJSkiIHN0cm9rZS1vcGFjaXR5PSIxIiBzdHJva2UtbWl0ZXJsaW1pdD0iMTAiIGQ9Ik0gMzQ3LjE5MTQwNiAyNjYuMjk2ODc1IEwgMzQ3LjE5MTQwNiAyNjcuNTQyOTY5ICIvPgo8cGF0aCBmaWxsPSJub25lIiBzdHJva2Utd2lkdGg9IjAuNjQwMTg3IiBzdHJva2UtbGluZWNhcD0iYnV0dCIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIgc3Ryb2tlPSJyZ2IoMCUsIDAlLCAwJSkiIHN0cm9rZS1vcGFjaXR5PSIxIiBzdHJva2UtbWl0ZXJsaW1pdD0iMTAiIGQ9Ik0gNDQ4LjA3ODEyNSAyNjYuMjk2ODc1IEwgNDQ4LjA3ODEyNSAyNjcuNTQyOTY5ICIvPgo8ZyBmaWxsPSJyZ2IoMCUsIDAlLCAwJSkiIGZpbGwtb3BhY2l0eT0iMSI+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTAtNiIgeD0iMzYuNTM1MTU2IiB5PSIyNzguMDg3ODkxIi8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTAtMiIgeD0iMzkuNTM1MTU2IiB5PSIyNzguMDg3ODkxIi8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTAtMSIgeD0iNDQuNTM1MTU2IiB5PSIyNzguMDg3ODkxIi8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTAtMCIgeD0iNDcuNTM1MTU2IiB5PSIyNzguMDg3ODkxIi8+CjwvZz4KPGcgZmlsbD0icmdiKDAlLCAwJSwgMCUpIiBmaWxsLW9wYWNpdHk9IjEiPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0wLTYiIHg9IjEzNy40MjE4NzUiIHk9IjI3OC4wODc4OTEiLz4KPHVzZSB4bGluazpocmVmPSIjZ2x5cGgtMC0wIiB4PSIxNDAuNDIxODc1IiB5PSIyNzguMDg3ODkxIi8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTAtMSIgeD0iMTQ1LjQyMTg3NSIgeT0iMjc4LjA4Nzg5MSIvPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0wLTciIHg9IjE0OC40MjE4NzUiIHk9IjI3OC4wODc4OTEiLz4KPC9nPgo8ZyBmaWxsPSJyZ2IoMCUsIDAlLCAwJSkiIGZpbGwtb3BhY2l0eT0iMSI+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTAtMCIgeD0iMjM5LjgwODU5NCIgeT0iMjc4LjA4Nzg5MSIvPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0wLTEiIHg9IjI0NC44MDg1OTQiIHk9IjI3OC4wODc4OTEiLz4KPHVzZSB4bGluazpocmVmPSIjZ2x5cGgtMC0wIiB4PSIyNDcuODA4NTk0IiB5PSIyNzguMDg3ODkxIi8+CjwvZz4KPGcgZmlsbD0icmdiKDAlLCAwJSwgMCUpIiBmaWxsLW9wYWNpdHk9IjEiPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0wLTAiIHg9IjM0MC42OTE0MDYiIHk9IjI3OC4wODc4OTEiLz4KPHVzZSB4bGluazpocmVmPSIjZ2x5cGgtMC0xIiB4PSIzNDUuNjkxNDA2IiB5PSIyNzguMDg3ODkxIi8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTAtNyIgeD0iMzQ4LjY5MTQwNiIgeT0iMjc4LjA4Nzg5MSIvPgo8L2c+CjxnIGZpbGw9InJnYigwJSwgMCUsIDAlKSIgZmlsbC1vcGFjaXR5PSIxIj4KPHVzZSB4bGluazpocmVmPSIjZ2x5cGgtMC0yIiB4PSI0NDEuNTc4MTI1IiB5PSIyNzguMDg3ODkxIi8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTAtMSIgeD0iNDQ2LjU3ODEyNSIgeT0iMjc4LjA4Nzg5MSIvPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0wLTAiIHg9IjQ0OS41NzgxMjUiIHk9IjI3OC4wODc4OTEiLz4KPC9nPgo8ZyBmaWxsPSJyZ2IoMCUsIDAlLCAwJSkiIGZpbGwtb3BhY2l0eT0iMSI+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTEtMCIgeD0iMTk5LjMwODU5NCIgeT0iMjkwLjMwOTU3Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTEtMSIgeD0iMjA2LjMwODU5NCIgeT0iMjkwLjMwOTU3Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTEtMiIgeD0iMjEyLjMwODU5NCIgeT0iMjkwLjMwOTU3Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTEtMyIgeD0iMjE4LjMwODU5NCIgeT0iMjkwLjMwOTU3Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTEtNCIgeD0iMjIzLjMwODU5NCIgeT0iMjkwLjMwOTU3Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTEtNSIgeD0iMjI4LjMwODU5NCIgeT0iMjkwLjMwOTU3Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTEtNiIgeD0iMjMxLjMwODU5NCIgeT0iMjkwLjMwOTU3Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTEtNyIgeD0iMjM3LjMwODU5NCIgeT0iMjkwLjMwOTU3Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTEtOCIgeD0iMjQzLjMwODU5NCIgeT0iMjkwLjMwOTU3Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTEtOSIgeD0iMjQ2LjMwODU5NCIgeT0iMjkwLjMwOTU3Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTEtMTAiIHg9IjI1MS4zMDg1OTQiIHk9IjI5MC4zMDk1NyIvPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0xLTkiIHg9IjI1My4zMDg1OTQiIHk9IjI5MC4zMDk1NyIvPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0xLTExIiB4PSIyNTguMzA4NTk0IiB5PSIyOTAuMzA5NTciLz4KPHVzZSB4bGluazpocmVmPSIjZ2x5cGgtMS03IiB4PSIyNjEuMzA4NTk0IiB5PSIyOTAuMzA5NTciLz4KPHVzZSB4bGluazpocmVmPSIjZ2x5cGgtMS0xMiIgeD0iMjY3LjMwODU5NCIgeT0iMjkwLjMwOTU3Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTEtMyIgeD0iMjczLjMwODU5NCIgeT0iMjkwLjMwOTU3Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTEtNyIgeD0iMjc4LjMwODU5NCIgeT0iMjkwLjMwOTU3Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTEtNSIgeD0iMjg0LjMwODU5NCIgeT0iMjkwLjMwOTU3Ii8+CjwvZz4KPGcgZmlsbD0icmdiKDAlLCAwJSwgMCUpIiBmaWxsLW9wYWNpdHk9IjEiPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0yLTAiIHg9IjI4Ny4zMDg1OTQiIHk9IjI5MC43MDk5NjEiLz4KPC9nPgo8ZyBmaWxsPSJyZ2IoMCUsIDAlLCAwJSkiIGZpbGwtb3BhY2l0eT0iMSI+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtMCIgeD0iMTIuMjcwNTA4IiB5PSIyMDYuNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtMSIgeD0iMTIuMjcwNTA4IiB5PSIxOTkuNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtMiIgeD0iMTIuMjcwNTA4IiB5PSIxOTYuNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtMyIgeD0iMTIuMjcwNTA4IiB5PSIxOTAuNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtNCIgeD0iMTIuMjcwNTA4IiB5PSIxODQuNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtMyIgeD0iMTIuMjcwNTA4IiB5PSIxNzguNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtNSIgeD0iMTIuMjcwNTA4IiB5PSIxNzIuNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtNiIgeD0iMTIuMjcwNTA4IiB5PSIxNzAuNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtNSIgeD0iMTIuMjcwNTA4IiB5PSIxNjguNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtNyIgeD0iMTIuMjcwNTA4IiB5PSIxNjYuNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtOCIgeD0iMTIuMjcwNTA4IiB5PSIxNjMuNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtOSIgeD0iMTIuMjcwNTA4IiB5PSIxNTguNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtMiIgeD0iMTIuMjcwNTA4IiB5PSIxNTUuNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtMTAiIHg9IjEyLjI3MDUwOCIgeT0iMTQ5Ljc2MTcxOSIvPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0zLTkiIHg9IjEyLjI3MDUwOCIgeT0iMTQ2Ljc2MTcxOSIvPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0zLTExIiB4PSIxMi4yNzA1MDgiIHk9IjE0My43NjE3MTkiLz4KPHVzZSB4bGluazpocmVmPSIjZ2x5cGgtMy05IiB4PSIxMi4yNzA1MDgiIHk9IjEzOC43NjE3MTkiLz4KPHVzZSB4bGluazpocmVmPSIjZ2x5cGgtMy0xMiIgeD0iMTIuMjcwNTA4IiB5PSIxMzUuNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtMiIgeD0iMTIuMjcwNTA4IiB5PSIxMjkuNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtMTMiIHg9IjEyLjI3MDUwOCIgeT0iMTIzLjc2MTcxOSIvPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0zLTUiIHg9IjEyLjI3MDUwOCIgeT0iMTE4Ljc2MTcxOSIvPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0zLTciIHg9IjEyLjI3MDUwOCIgeT0iMTE2Ljc2MTcxOSIvPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0zLTUiIHg9IjEyLjI3MDUwOCIgeT0iMTEzLjc2MTcxOSIvPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC0zLTE0IiB4PSIxMi4yNzA1MDgiIHk9IjExMS43NjE3MTkiLz4KPHVzZSB4bGluazpocmVmPSIjZ2x5cGgtMy0xNSIgeD0iMTIuMjcwNTA4IiB5PSIxMDYuNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtOSIgeD0iMTIuMjcwNTA4IiB5PSIxMDAuNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtMTMiIHg9IjEyLjI3MDUwOCIgeT0iOTcuNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtMTYiIHg9IjEyLjI3MDUwOCIgeT0iOTIuNzYxNzE5Ii8+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTMtMiIgeD0iMTIuMjcwNTA4IiB5PSI4Ni43NjE3MTkiLz4KPHVzZSB4bGluazpocmVmPSIjZ2x5cGgtMy0xNyIgeD0iMTIuMjcwNTA4IiB5PSI4MC43NjE3MTkiLz4KPHVzZSB4bGluazpocmVmPSIjZ2x5cGgtMy0xMSIgeD0iMTIuMjcwNTA4IiB5PSI3NS43NjE3MTkiLz4KPHVzZSB4bGluazpocmVmPSIjZ2x5cGgtMy0xMyIgeD0iMTIuMjcwNTA4IiB5PSI3MC43NjE3MTkiLz4KPC9nPgo8cGF0aCBmaWxsPSJub25lIiBzdHJva2Utd2lkdGg9IjEuMDY2OTc4IiBzdHJva2UtbGluZWNhcD0iYnV0dCIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIgc3Ryb2tlPSJyZ2IoMCUsIDAlLCAwJSkiIHN0cm9rZS1vcGFjaXR5PSIxIiBzdHJva2UtbWl0ZXJsaW1pdD0iMTAiIGQ9Ik0gNDYyLjUzNTE1NiAxMTAuMzQzNzUgTCA0ODEuNjY0MDYyIDExMC4zNDM3NSAiLz4KPHBhdGggZmlsbD0ibm9uZSIgc3Ryb2tlLXdpZHRoPSIxLjA2Njk3OCIgc3Ryb2tlLWxpbmVjYXA9ImJ1dHQiIHN0cm9rZS1saW5lam9pbj0icm91bmQiIHN0cm9rZT0icmdiKDM2LjQ3MDU4OCUsIDM2LjQ3MDU4OCUsIDM2LjQ3MDU4OCUpIiBzdHJva2Utb3BhY2l0eT0iMSIgc3Ryb2tlLWRhc2hhcnJheT0iMi4xMzM5NTcgMi4xMzM5NTciIHN0cm9rZS1taXRlcmxpbWl0PSIxMCIgZD0iTSA0NjIuNTM1MTU2IDEyNy42MjEwOTQgTCA0ODEuNjY0MDYyIDEyNy42MjEwOTQgIi8+CjxwYXRoIGZpbGw9Im5vbmUiIHN0cm9rZS13aWR0aD0iMS4wNjY5NzgiIHN0cm9rZS1saW5lY2FwPSJidXR0IiBzdHJva2UtbGluZWpvaW49InJvdW5kIiBzdHJva2U9InJnYig0OS44MDM5MjIlLCA0OS44MDM5MjIlLCA0OS44MDM5MjIlKSIgc3Ryb2tlLW9wYWNpdHk9IjEiIHN0cm9rZS1kYXNoYXJyYXk9IjQuMjY3OTEzIDIuMTMzOTU3IiBzdHJva2UtbWl0ZXJsaW1pdD0iMTAiIGQ9Ik0gNDYyLjUzNTE1NiAxNDQuOTAyMzQ0IEwgNDgxLjY2NDA2MiAxNDQuOTAyMzQ0ICIvPgo8cGF0aCBmaWxsPSJub25lIiBzdHJva2Utd2lkdGg9IjEuMDY2OTc4IiBzdHJva2UtbGluZWNhcD0iYnV0dCIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIgc3Ryb2tlPSJyZ2IoNjAlLCA2MCUsIDYwJSkiIHN0cm9rZS1vcGFjaXR5PSIxIiBzdHJva2UtZGFzaGFycmF5PSI0LjI2NzkxMyA0LjI2NzkxMyIgc3Ryb2tlLW1pdGVybGltaXQ9IjEwIiBkPSJNIDQ2Mi41MzUxNTYgMTYyLjE4MzU5NCBMIDQ4MS42NjQwNjIgMTYyLjE4MzU5NCAiLz4KPGcgZmlsbD0icmdiKDAlLCAwJSwgMCUpIiBmaWxsLW9wYWNpdHk9IjEiPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC00LTAiIHg9IjQ4OS4wMzkwNjIiIHk9IjExMy43Njk1MzEiLz4KPC9nPgo8ZyBmaWxsPSJyZ2IoMCUsIDAlLCAwJSkiIGZpbGwtb3BhY2l0eT0iMSI+Cjx1c2UgeGxpbms6aHJlZj0iI2dseXBoLTQtMSIgeD0iNDg5LjAzOTA2MiIgeT0iMTMxLjA0Njg3NSIvPgo8L2c+CjxnIGZpbGw9InJnYigwJSwgMCUsIDAlKSIgZmlsbC1vcGFjaXR5PSIxIj4KPHVzZSB4bGluazpocmVmPSIjZ2x5cGgtNC0yIiB4PSI0ODkuMDM5MDYyIiB5PSIxNDguMzI4MTI1Ii8+CjwvZz4KPGcgZmlsbD0icmdiKDAlLCAwJSwgMCUpIiBmaWxsLW9wYWNpdHk9IjEiPgo8dXNlIHhsaW5rOmhyZWY9IiNnbHlwaC00LTMiIHg9IjQ4OS4wMzkwNjIiIHk9IjE2NS42MDkzNzUiLz4KPC9nPgo8L3N2Zz4K)

Figure 1: Probability of k consecutive positive shocks of a Gaussian
AR(1) (Figure A3 of the paper).

## 5 The momentum shares and the index

### 5.1 Definition and bounds

With weights \\\omega\_{i,t} \ge 0\\, \\\sum_i\omega\_{i,t} = 1\\, dated
\\t - 1\\, \\S^{+}\_t = \sum\_{i=1}^{N}\omega\_{i,t}M^{+}\_{i,t}, \qquad
S^{-}\_t = \sum\_{i=1}^{N}\omega\_{i,t}M^{-}\_{i,t}, \qquad \ISMI_t =
S^{+}\_t - S^{-}\_t. \tag{6-8}\\

**Proposition 5.** \\0 \le S^{\pm}\_t\\, \\S^+\_t + S^-\_t \le 1\\, and
\\-1 \le \ISMI_t \le 1\\. \\\ISMI_t = 1\\ only when every category with
positive weight is in a positive run.

*Proof.* \\M^+\_{i,t} + M^-\_{i,t} \le 1\\ for each \\i\\; multiply by
\\\omega\_{i,t}\\ and sum. \\\square\\

The index is a diffusion index: the net share of the basket under
persistent upward pressure. It is not the size of that pressure.

### 5.2 The index when there is no momentum

**Proposition 6.** Suppose the benchmark residuals of different
categories are independent, and those of category \\i\\ are a symmetric
stationary sequence whose runs of \\k\\ have probability \\q\_{k,i}\\.
Then \\\E(\ISMI_t) = 0, \qquad \Var(\ISMI_t) =
2\sum\_{i}\omega\_{i,t}^2\\q\_{k,i} .\\ With independent shocks,
\\q\_{k,i} = 2^{-k}\\ and \\\mathrm{sd}(\ISMI_t) =
\sqrt{2^{1-k}/N\_{\mathrm{eff}}}\\, where \\N\_{\mathrm{eff}} =
1/\sum_i\omega\_{i,t}^2\\ is the effective number of categories.

*Proof.* By symmetry \\\E M^+\_{i,t} = \E M^-\_{i,t} = q\_{k,i}\\. Since
\\M^+M^- = 0\\, \\\E(M^+ - M^-)^2 = \E M^+ + \E M^- = 2q\_{k,i}\\.
Independence across categories adds the variances. \\\square\\

This gives a null band for the index. With 130 equally weighted
categories and \\k = 3\\ its standard deviation is \\\sqrt{0.25/130}
\approx 0.044\\, so swings of \\\pm0.3\\ in US data are far outside it.
Under the null the run shares of Figure A2 of the paper would be
\\2^{-k}\\: 0.125 for \\k = 3\\, against the observed 0.13 and 0.17. On
a simulated panel with no common force the simulated standard deviation
matches the formula:

``` r
sim0 <-
  ismi_simulate(
      n_months     = 600
    , n_categories = 60
    , start        = "1959-01-01"
    , phi          = 0
    , sd_g         = 1e-8
    , basket       = FALSE
    , base_period  = NULL
    , seed         = 2
    )
x0 <-
  ismi(
      prices      = sim0$prices
    , dates       = sim0$dates
    , weights     = sim0$expenditures
    , weight_type = "expenditure"
    , window      = 120
    , k           = 3
    )
ok <- !is.na(x0$data$ISMI)
w2 <- rowSums(x0$w_lag[ok, ]^2, na.rm = TRUE)
c(
    simulated_sd = stats::sd(x0$data$ISMI[ok])
  , sd_iid       = sqrt(mean(2 * w2 * 2^-3))
  , sd_ar1       = sqrt(mean(2 * w2 * mean(ismi_run_probability(sim0$params$alpha, k = 3))))
  )
  simulated_sd       sd_iid       sd_ar1 
    0.07054103   0.07301617   0.07616359
```

The simulated shocks are AR(1) with small \\\alpha_i\\, so `sd_ar1` uses
their run probabilities; `sd_iid` uses \\2^{-k}\\. The benchmark AR(1)
absorbs part of the shock persistence, and window residuals are slightly
negatively dependent, so the simulated value lies near or below these
two.

### 5.3 Common momentum

With a common persistent force, as in
[`ismi_simulate()`](https://myaseen208.com/ismi/reference/ismi_simulate.md)
with \\\phi\\ near 1, a stretch of positive force pushes many
categories’ residuals positive together. The shares then move far
outside the null band, which is the pattern the index is built to
detect:

``` r
sim1 <-
  ismi_simulate(
      n_months     = 600
    , n_categories = 60
    , start        = "1959-01-01"
    , phi          = 0.985
    , sd_g         = 0.6
    , basket       = FALSE
    , base_period  = NULL
    , seed         = 2
    )
x1 <-
  ismi(
      prices      = sim1$prices
    , dates       = sim1$dates
    , weights     = sim1$expenditures
    , weight_type = "expenditure"
    )
ok <- !is.na(x1$data$ISMI)
c(sd_with_common_force = stats::sd(x1$data$ISMI[ok]),
  correlation_with_force = stats::cor(x1$data$ISMI[ok], sim1$common[ok]))
    sd_with_common_force correlation_with_force 
               0.2227780              0.6547469
```

### 5.4 Alternative weights (equations 12-14)

Weighting factors \\\phi\_{i,t}\\ multiply the spending shares, and the
products are renormalized over all categories, including those without a
run: \\\tilde\omega\_{i,t}(\phi) =
\frac{\omega\_{i,t}\phi\_{i,t}}{\sum_j\omega\_{j,t}\phi\_{j,t}}, \qquad
\phi\_{i,t} \in
\Bigl\\\Bigl\|\sum\_{j=0}^{2}\epsh\_{i,t-j\|t}\Bigr\|/\hat\sigma\_{i,t},\\
\\1 - \min(\hat\rho\_{i,t}, 0.9)\\^{-1},\\ 1 - \min(\hat\alpha\_{i,t},
0.9)\Bigr\\.\\ The first weights large shocks more, the second weights
categories with persistent inflation more, and the third weights
categories in which a run is unlikely (low residual persistence) more,
because a run is more informative there. `ismi_variant(x, scheme = )`
computes each variant from the stored residuals without refitting.

### 5.5 Weights of a fixed-basket index

The US weights are monthly spending shares. A Laspeyres consumer price
index such as Pakistan’s has fixed basket weights \\w_i\\ (base period
\\b\\, \\\sum_i w_i = 1\\): \\L_t = \sum_i w_i P\_{i,t}/P\_{i,b}\\.

**Proposition 7.** The monthly change of a Laspeyres index is the
average of the commodity changes, weighted by the effective shares of
the previous month: \\\frac{L_t}{L\_{t-1}} - 1 = \sum_i
s\_{i,t-1}\Bigl(\frac{P\_{i,t}}{P\_{i,t-1}} - 1\Bigr), \qquad s\_{i,t-1}
= \frac{w_i P\_{i,t-1}/P\_{i,b}}{\sum_j w_j P\_{j,t-1}/P\_{j,b}} .\\

*Proof.* Write \\L_t = \sum_i (w_i
P\_{i,t-1}/P\_{i,b})(P\_{i,t}/P\_{i,t-1})\\, divide by \\L\_{t-1} =
\sum_i w_i P\_{i,t-1}/P\_{i,b}\\, and subtract 1. \\\square\\

So the right weight of commodity \\i\\ in month \\t\\ is \\s\_{i,t-1}\\,
the basket weight times the price relative to the base. This is what
`ismi_weights(type = "basket")` computes. Weights drift towards
commodities whose prices rose most.

``` r
P <- cbind(c(100, 120, 150), c(100, 100, 110))
w <- c(0.5, 0.5)
L <- as.vector(P %*% w)
s <- ismi_weights(weights = w, prices = P, type = "basket", base = 100)
c(direct = L[3] / L[2] - 1, weighted = sum(s[3, ] * (P[3, ] / P[2, ] - 1)))
     direct  weighted 
  0.1818182 0.1818182
```

### 5.6 Linking two bases

When an index on an old base must be linked to a new base, the old
series is rescaled by the ratio of the two series’ means over an overlap
\\O\\: \\\tilde P^{\text{old}}\_t = P^{\text{old}}\_t\\\bar
P^{\text{new}}\_O/\bar P^{\text{old}}\_O\\. Rescaling leaves
\\\Delta\log P\\ unchanged, so the linked series has the old series’
inflation before the link and the new one’s after it
([`ismi_splice()`](https://myaseen208.com/ismi/reference/ismi_splice.md)).
The benchmark residuals are therefore unaffected, except in the single
month where the two bases meet.

### 5.7 The aggregate indicator

Applied to one aggregate series, the same filter gives \\M^+\_t - M^-\_t
\in \\-1, 0, 1\\\\ (Figure A5). By Proposition 6, with \\N\_{\text{eff}}
= 1\\, its variance is \\2q_k\\, against \\2q_k/N\_{\text{eff}}\\ for
the category index. The category data average over many simultaneous
signals, which is the paper’s case for them: about 100 new observations
a month instead of one.

## 6 Generalizations of the method

The paper fixes one design: monthly data, an AR(1) on a ten-year rolling
window, three consecutive residuals, weights dated \\t-1\\. Each piece
is an option of
[`ismi()`](https://myaseen208.com/ismi/reference/ismi.md); this section
states what each one does.

### 6.1 Frequency

With \\m\\ periods per year (\\m = 12\\ monthly, \\4\\ quarterly),
inflation is \\\pi\_{i,t} = 100\\m\\\Delta\log P\_{i,t}\\ (annualized
percent), the default window is \\10m\\ periods, the default minimum
expanding window \\3m\\, and year-over-year inflation is
\\100(p_t/p\_{t-m} - 1)\\. Only signs of residuals enter the indicators,
so the scale is immaterial; what changes with the frequency is the
clock. Three quarters in a row is a run of nine months, so a quarterly
index with \\k = 3\\ reacts more slowly than a monthly one with \\k =
3\\, but each of its residuals averages out more noise.

### 6.2 Expanding windows

The window \\\mathcal W_t = \\f_i + p, \dots, t\\\\ starts at the first
inflation observation \\f_i\\ of the category and grows by one period at
a time, once it has \\W_0\\ observations. All of the category’s history
then informs the benchmark, which is useful when the history is short (a
CPI base introduced recently), but the benchmark adapts slowly to a
change in trend inflation: after a shift in the mean, an expanding
window keeps predicting the old mean for long, and the residuals of the
category stay of one sign. Runs then become more frequent than with a
rolling window, and the index partly reflects the change in trend rather
than shocks around it.

### 6.3 The benchmark model

- **AR(\\q\\) chosen by BIC.** In every window, orders \\q = 0, \dots,
  p\_{\max}\\ are fitted on a common sample of outcomes (the last \\W -
  p\_{\max}\\, so that the residual sums of squares are comparable), and
  the order minimizing \\\mathrm{BIC}(q) = n\log(\mathrm{RSS}\_q/n) +
  (q + 1 + d)\log n\\ is kept (\\d\\ common regressors). The criterion
  is consistent for the order of a finite autoregression; the order used
  is returned in `roll$order`.
- **Window mean** (\\p = 0\\). The residual is the deviation from the
  window average. A category whose inflation is persistent will spend
  long stretches above or below its average, so runs are frequent; the
  index then measures persistence of inflation itself as much as
  persistence of shocks.
- **Linear trend.** A constant and a time trend: the residual is the
  deviation from the window’s trend line.
- **Your own forecasts.** With forecasts \\E\_{t-1}\pi\_{i,t}\\ made
  with data up to \\t-1\\ (a survey, or another model), the residual is
  the forecast error. With the naive forecast \\E\_{t-1}\pi\_{i,t} =
  \pi\_{i,t-1}\\ the residual is \\\Delta\pi\_{i,t}\\, and a run is
  three accelerations in a row; Proposition 2 gives the autocorrelation
  of \\\Delta\pi_t\\ under the model (1-2), which governs how often such
  runs occur.

On the same panel, the index under the different benchmarks:

``` r
pn1 <-
  ismi_panel(
      prices      = sim1$prices
    , dates       = sim1$dates
    , weights     = sim1$expenditures
    , weight_type = "expenditure"
    )
pi1 <- ismi_inflation(sim1$prices)
naive <- rbind(NA, pi1[-nrow(pi1), ])
v <- sapply(c("ar", "ar_bic", "mean", "trend", "user"), function(b)
  ismi(
      prices    = pn1
    , benchmark = b
    , expected  = if (b == "user") naive else NULL
    , start     = "1970-01-01"
    )$data$ISMI)
round(stats::cor(v, use = "complete.obs"), 2)
           ar ar_bic mean trend user
  ar     1.00   0.97 0.88  0.56 0.32
  ar_bic 0.97   1.00 0.84  0.60 0.33
  mean   0.88   0.84 1.00  0.48 0.07
  trend  0.56   0.60 0.48  1.00 0.15
  user   0.32   0.33 0.07  0.15 1.00
```

### 6.4 Runs of \\k\\ out of \\m\\

The rule “at least \\k\\ of the last \\m\\ residuals are positive”
tolerates one interruption of a run. With \\m/2 \< k \le m\\ a category
cannot be in a positive and a negative run at once: both would need at
least \\2k \> m\\ residuals. For independent symmetric residuals the
probability of a positive \\k\\-of-\\m\\ run is binomial, \\q\_{k,m} =
2^{-m}\sum\_{j=k}^{m}\binom{m}{j},\\ so that \\q\_{3,3} = 1/8\\ and
\\q\_{3,4} = 5/16\\. The rule raises the share of categories in runs and
makes the index less sensitive to one contrary month; by Proposition 6,
its standard deviation without momentum is \\\sqrt{2
q\_{k,m}/N\_{\mathrm{eff}}}\\.

``` r
set.seed(5)
e <- matrix(stats::rnorm(4e5), ncol = 4)
c(simulated = mean(rowSums(e > 0) >= 3), binomial = sum(choose(4, 3:4)) / 2^4)
  simulated  binomial 
    0.31101   0.31250
```

### 6.5 A size threshold

With `min_size` \\= c \> 0\\, a residual counts only if it exceeds \\c\\
residual standard deviations: \\z\_{i,s} =
\hat\varepsilon\_{i,s\|t}/\hat\sigma\_{i,t}\\ must be \\\> c\\ (or \\\<
-c\\). For independent normal residuals the probability of a positive
run of \\k\\ is \\\\1 - \Phi(c)\\^k\\: at \\c = 0.5\\ and \\k = 3\\,
\\0.031\\ instead of \\0.125\\. The threshold removes runs of small
surprises, so the index counts only categories hit by sizeable shocks;
it becomes sparser, and with few categories it is mostly zero.

``` r
c(simulated = mean(rowSums(e[, 1:3] > 0.5) == 3), formula = (1 - stats::pnorm(0.5))^3)
   simulated    formula 
  0.03004000 0.02937136
```

### 6.6 The delay of the weights

The paper dates the weights at \\t - 1\\. For a fixed-basket index the
effective weight \\w_iP\_{i,t-\ell}/P\_{i,b}\\ contains the price level;
with \\\ell = 0\\ a category hit by a positive shock in \\t\\ would get
a larger weight in the same period in which its residual is positive, so
the weights and the indicators would be correlated by construction. With
\\\ell \ge 1\\ the weights are known before the period’s prices, and the
index is a weighted count of indicators with predetermined weights.

## 7 Testing the index

### 7.1 In-sample forecast regressions with overlapping outcomes

The in-sample regressions (Table 1) are \\\pi^{(12)}\_{t+h} = c +
\beta^\top X_t + e\_{t+h} .\\ Consecutive outcomes overlap by \\h - 1\\
months, so under the null of a correct linear projection \\e\_{t+h}\\ is
at most an MA(\\h-1\\). The Newey-West estimator with \\L = h - 1\\
Bartlett lags is \\\hat V = (X^\top X)^{-1}\Bigl\\\hat\Gamma_0 +
\sum\_{l=1}^{L}\Bigl(1 - \frac{l}{L+1}\Bigr)(\hat\Gamma_l +
\hat\Gamma_l^\top)\Bigr\\(X^\top X)^{-1}, \qquad \hat\Gamma_l =
\sum\_{t} x_t\hat e_t\hat e\_{t-l}x\_{t-l}^\top,\\ with no prewhitening
and no small-sample factor. The Bartlett weights keep the middle matrix
positive semidefinite.
[`ismi_ols()`](https://myaseen208.com/ismi/reference/ismi_ols.md)
computes it directly; it agrees with
`sandwich::NeweyWest(..., prewhite = FALSE, adjust = FALSE)` to rounding
(see the tests). All specifications in a table share one sample, so
their adjusted \\R^2\\ can be compared.

### 7.2 Local projections (equations 9 and 11)

The price response to an index surprise is \\100\\\log p\_{t+h} - \log
p\_{t-1}\\ = c + \beta_0^h\\m_t + \sum\_{i=1}^{12}\beta^h_i m\_{t-i} +
\sum\_{i=0}^{12}A_i^h X\_{t-i} + e\_{t+h}. \tag{9}\\ By the
Frisch-Waugh-Lovell theorem, \\\hat\beta_0^h\\ is the slope of the
outcome on the residual of \\m_t\\ given the other regressors. That
residual is the *surprise*: the part of the index not predicted by its
own past and by the current and past controls. The package scales
\\\hat\beta_0^h\\ by the standard deviation of \\m_t\\ on the sample (a
one-standard-deviation increase, as in Figure 2) and uses HC1 standard
errors. The response of the index to external shocks is \\\ISMI\_{t+h} -
\ISMI\_{t-1} = c + \beta^h s_t +
\sum\_{i=1}^{12}\gamma^h_i\ISMI\_{t-i} + \sum\_{i=1}^{12}\delta^h_i
z\_{t-i} + e\_{t+h}, \tag{11}\\ with Newey-West errors using \\h + 1\\
lags.

### 7.3 Out-of-sample least squares

At forecast month \\u\\, the model for horizon \\h\\ uses only the pairs
\\(Z_s, \pi\_{s+h})\\, \\s = s_0, \dots, u - h\\, whose outcomes are
observed at \\u\\. As \\u\\ advances by one month, one pair enters the
sample. So the cross products \\X^\top X\\ and \\X^\top y\\ are updated
by one rank-one term, and each forecast costs one \\(k+1)\times(k+1)\\
solve instead of a refit.
[`ismi_oos_ols()`](https://myaseen208.com/ismi/reference/ismi_oos_ols.md)
does this; a rank-deficient early window falls back to pivoted QR.

### 7.4 Ridge regression with a recursively chosen penalty (Appendix C)

The ridge model forecasts the change \\y_s = \pi\_{s+h} - \pi_s\\ with
standardized predictors \\w\_{s\|u} = (1, \tilde z_s^\top)^\top\\, where
\\\tilde z_s = (z_s - \bar z)/\mathrm{sd}(z)\\ on the estimation sample:
\\\hat\theta_u(\lambda) = \arg\min\_\theta\\\frac{1}{2N_u}\sum\_{s\in
E_u}(y_s - w\_{s\|u}^\top\theta)^2 +
\frac{\lambda}{2}\lVert\theta\rVert_2^2, \qquad
\hat\pi\_{u+h\|u}(\lambda) = \pi_u +
w\_{u\|u}^\top\hat\theta_u(\lambda). \tag{21-22}\\

**Proposition 8 (closed form).** Let \\\tilde Z\\ be the matrix of
standardized predictors, \\C = \tilde Z^\top\tilde Z =
V\diag(d)V^\top\\, and \\\bar y\\ the mean outcome. Then
\\\hat\theta_0(\lambda) = \frac{\bar y}{1 + \lambda}, \qquad
\hat\theta\_{\text{slope}}(\lambda) = V\diag\Bigl(\frac{1}{d_j +
N\lambda}\Bigr)V^\top\tilde Z^\top y .\\ The forecast tends to the
random walk \\\pi_u\\ as \\\lambda \to \infty\\.

*Proof.* The first-order condition is \\(W^\top W + N\lambda I)\theta =
W^\top y\\, with \\W = \[\one, \tilde Z\]\\. The standardized columns
are centred, so \\\one^\top\tilde Z = 0\\ and \\W^\top W = \diag(N, C)\\
is block diagonal. The intercept equation is \\(N + N\lambda)\theta_0 =
N\bar y\\. The slope equation is solved with the eigendecomposition of
\\C\\. Both parts tend to zero as \\\lambda \to \infty\\, which leaves
\\\pi_u\\. \\\square\\

The intercept is penalized too, so shrinkage moves the whole forecast
towards no change, that is towards the random walk. One
eigendecomposition per forecast date serves the whole grid of 25
penalties. The raw moments \\\sum z\\, \\\sum zz^\top\\, \\\sum y\\ and
\\\sum zy\\ are updated by one row per month, and the centred and scaled
cross products are formed from them.
[`ismi_ridge_paths()`](https://myaseen208.com/ismi/reference/ismi_ridge_paths.md)
does this; the tests check it against a direct solve.

The penalty is chosen at each date \\t\\ from the forecasts already
completed: \\V\_{t,h} = \\v : N_v \ge 60,\\ v + h \le t\\, \qquad
\hat\lambda\_{t,h} \in
\arg\min\_{\lambda\in\Lambda}\frac{1}{\|V\_{t,h}\|}\sum\_{v\in
V\_{t,h}}\\\pi\_{v+h} - \hat\pi\_{v+h\|v}(\lambda)\\^2, \tag{23-24}\\
over 25 penalties and \\\lambda = \infty\\, with ties broken towards
larger penalties. Every quantity used at \\t\\ is observed at \\t\\.

### 7.5 The Diebold-Mariano test

With loss differences \\d_t = e\_{1,t}^2 - e\_{0,t}^2\\, the statistic
is \\\mathrm{DM} = \bar d/\sqrt{\hat\Omega/n}\\, where \\\hat\Omega =
\hat\gamma_0 + 2\sum\_{j=1}^{h-1}(1 - j/h)\hat\gamma_j\\ is the Bartlett
long-run variance of \\d_t\\ with \\h - 1\\ lags, because \\h\\-step
errors are serially correlated up to lag \\h - 1\\. The statistic is
compared with the standard normal. A negative value favours the first
model. With expanding windows and nested models the normal approximation
is conservative; the paper adds a bootstrap under the model without the
index.

## 8 Computation

A window costs \\O\\(W - p)(p + q)^2\\\\ for its cross products and
\\O\\(p+q)^3\\\\ for the solve, so the whole panel costs \\O\\NT(W -
p)(p+q)^2\\\\; BIC selection multiplies this by \\p\_{\max} + 1\\, and
an expanding window replaces \\W\\ by the average window length. The
package does this in compiled code, with categories in parallel
(`options(ismi.threads = )`), and stores the residuals so that run
lengths and weighting schemes can be changed without refitting. The
out-of-sample routines update their moments by one row per month. The
speed vignette compares the timings.

## 9 References

Diebold, F. X. and Mariano, R. S. (1995). Comparing predictive accuracy.
*Journal of Business and Economic Statistics* 13, 253-263.

Jordà, Ò. (2005). Estimation and inference of impulse responses by local
projections. *American Economic Review* 95, 161-182.

Lansing, K. J. and Shapiro, A. H. (2026). Measuring inflation shock
momentum. Federal Reserve Bank of San Francisco Working Paper 2026-10.
<https://doi.org/10.24148/wp2026-10>

Newey, W. K. and West, K. D. (1987). A simple, positive semi-definite,
heteroskedasticity and autocorrelation consistent covariance matrix.
*Econometrica* 55, 703-708.

Sheppard, W. F. (1899). On the application of the theory of error to
cases of normal distribution and normal correlation. *Philosophical
Transactions of the Royal Society A* 192, 101-167.

Slepian, D. (1962). The one-sided barrier problem for Gaussian noise.
*Bell System Technical Journal* 41, 463-501.
