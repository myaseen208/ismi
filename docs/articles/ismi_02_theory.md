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

![](data:image/png;base64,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inbQyspq8ODBkydPrlatmozZUEj4+/v//fffQggrK6uvvvrK2dlZ7kRvlp6efv78eem4bdu2BvstAyDRc4FPTExUqVSOjo48LxQAAKDgvXz5cuvWrd9+++39+/e1gyVLlhw7duy4cePKlCkjYzYUKt27d79z505SUtKECRPc3NzkjvOfgoODX716JYRwd3evWLGi3HGAd9ClZj969GjQoEFRUVE5B1NTUxs2bFi6dOmyZcs6OzvfuHFDTwkBAADwbnFxcTNmzKhQocLnn3+ube+urq6rV6+Ojo6eN28e7R0FqVSpUjNnzpw4caKnp6fcWf5TamrqxYsXpeM2bdrIGwbIDV2uwB85cmTnzp3du3fP+R1V586dpTVa1tbWjx49atCgQUJCgp2dnd6SAgAA4E2uX7/+7bff7tmzJ+cedfXr1//qq6969erFrtqQi52dnZeXl9wp3ubcuXPSnxovLy8nJ6e8TBUZGRkTE1O5cuVy5cqxGBn5R5ffrSNHjgghvL29tSOhoaHnzp2rVq1aampqWlrawoULs7Ky/P399RYTAAAA/5dGozlx4sRHH31Up04df39/bXvv2LHjmTNnQkJC+vTpQ3tHgcnKykpOTpY7xXtITk6+evWqEMLMzKx169Z5nO327dt37twJCgqKi4vTRzrgzXQp8Ddu3LC2tra3t9eOLF26VAixe/fuokWLKhSKyZMnCyEOHDjwvjNnZ2fv3r27ZcuWRYsWLVeu3IgRI6StL94pKyvr+PHjgwcPdnV1LVKkiIuLi6+v788//6zRaN43AwAAgIFLT0/ftGlTzZo1O3bsePr0aWnQ2tp69OjR4eHhgYGB3t7e7MWFgpSZmfndd9/Nnz8/MTFR7iy5debMGbVaLYRo0KBByZIl8zJVcnJybGysEMLa2rpcuXL6yQe8iS4FPikpycXFRfsyNTV1z5491atXr1evnjRiaWnp5uZ2/fr195pWpVK1atVqwIABISEhH374oaur65YtW6pVq/bOLwLOnz9ftmzZLl267N6928nJqXPnznZ2dgcOHOjQoUP37t3p8AAAwGQkJCR88803FSpUGDVqVHh4uDRYunTpb7755uHDh+vXr/fw8JA3IQqhjIyMFStWhIWFJSYmLl++PDs7W+5E7xYfHx8WFiaEsLS0bNmyZR5n0xYfT09P1s8jX+myqsrJyenx48fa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APAlVVVVZWVlQojXX389IiJCaTcajUuXLl26dKnnSsPp++CDDzxdAgAAGBkj8ACAU1BXVyeEiIuLU6d39zQajdPpfOutty6++OLw8PCoqKgVK1a8+uqrbsZ7u7u7n3zyyaKiotDQ0JiYmMsuu+ytt96y2+0n69/Z2fmHP/xh2bJlERERkZGRRUVF999/f1NTk/vCHA7HBRdcEBQUtH79eveXx8tr4JnNZqfT+corryxbtiw0NDQxMXH9+vX79u072V4dHR2PP/74vHnzjEZjZmbmLbfccvDgwZMdfHBwUAixe/fu7373u6GhoUFBQTU1NXIHSZI+/PDD9evXp6enBwcHJyYmrly58tlnn3V5gidcMnDEfVtaWq677rrVq1cLIZ588smgb9x2222n/Vz6+/vlV3z16tXyK7Js2bItW7a4ecVH+QqOsgw3Ghsb77777unTp4eEhMyZM+d3v/ud/F9eCFFUVBQUFNTS0nJKBwQAYFJJAACMmpKX+vv7R+x80UUXCSE2bdq0fPlyIYRer8/OzjYYDPIRFixYYLfbh++1Y8eOwMBAuU9GRkZMTIy8nZmZ2dHRMbz/9u3btdr/+z46LS1N6X/w4EGXSrZv3660OByOSy+9VAixcuXKE5Yx/Il89dVXK1euFEIYjcbs7Gzll95xxx1Op9Nll48//jggIEAIERgYmJWVpTzr+++//4QHP378+GOPPSaE0Gq1WVlZ4eHhZrNZrlP+pUKI8PDw7OxsvV4v/7hu3brhx9m6dav6OY647+bNm/Py8sLDw+XnlfeNBx988LSfyxdffHHeeeeN/hUfzSt4SmWczF//+tfhfwilp6f39/e3trYKIebOnTvKQwEA4BEEeADAKbDZbGFhYUKIiy++eHBw0H1nOc4Zjcb8/PzKykq50el0fvTRR3ISe/nll112OXDggByrnn/+eYvFIjd2dnZeccUVctZy+aV79+6V+//+978fGhqSG/v6+v7973+rQ7VLgHc6ndddd50QoqioyGq1jvis5d3Dw8PPPPPM2tpaudFut//973+Xf/uWLVvU/Y8eParVasPCwnbt2uVwOOTG/fv3m0wmIcSbb745/ODf+973hBB//etfXep5++235S8vGhsblcaOjo633nqrurp6+HHUAX70+z7++ONCiNtvv334cz+N52IwGPLy8ioqKuRG9Su+efNml+OP8hU8pTJO6L333pN/0QMPPGA2mx0Ox65du+Svin7xi1+88MILQohNmzaNeBwAADyIAA8AODWffPKJHISMRuPTTz99wlFxmRznhBDt7e0uDz300ENCiOXLl7u05+XlCSEee+wxl3an0zl//nw5fanb5TXbRhyDdQnwP/vZz4QQBQUFI34H4fJEuru7XR6Sh81NJpOSKiVJkkv95JNPXDpv375dCJGQkHDCg58whf7v//6vEOKFF14YZZHqAD/6fd0E+NN7Lq2trS795Vd8xYoVLu2jfAVPqYzhnE5nYmKiEGLt2rXqdvkrGIPBkJ2dLYTo6upyfxwAADyLa+ABAKfmnHPOOXr06MKFC/v7+2+99dbo6OgVK1bs3r1bOsll5CtWrIiOjnZplCfVf/311+rGhoYGeYW866+/3qW/RqN55JFHhBCPPvqo8ovq6+urqqqEELfccsvo63/iiSceeeSRrKys3bt3K1PKR0O+otul8dprrxVCdHd3y5UIIdrb27/44ovw8PBFixa5dJYnljc3N7e3t7s8NHv2bHkQ3sWMGTOEEC+88ILFYhl9qWPfV3Z6z2XFihWxsbEujfIrvn//fnXjKF/B0ytDraamRr6i/le/+pW6Xf5vPjAwcOTIkSVLlsjj+QAAeC1WoQcAnLLp06fv3r177969Tz/99ObNm999991333139uzZO3bsSE1Ndel8wqXp5Xn4yvphsvLyciFEWlqafEm2i8LCQiFEX19fR0eHfJn04cOHhRApKSkn7D+cXq//xz/+cddddyUmJu7duzc0NHQ0e7l/IiaTKTExsamp6ciRI1lZWcqzGBoaOvvss106K6u4tbS0KFd6yy6//PIT/tLvf//7v/nNb7788svk5OSHH3543bp18n+60RjLvrLTey7nn3/+8EPJv7q/v1/dOMpX8PTKUKusrJQ35C81FAaDobCwsLi4WJzi10AAAHgEAR4AcJrOOuusl19++YUXXnj55ZfvuOOOQ4cO5eTkHDlyJCUlRd0tOTl5+L4ajWZ4Y319vRgWsRRK3lYC/PHjx930H+4///nPE088IR/KaDSOci/F8FFlWW5ublNTk1yMEEIeUrZarV9++eXJDjV8PfaMjIwT9tTr9YcOHXrsscd++9vfXnfdddddd93atWvvueeeefPmjVjwWPYdy3NJSkoa3u2Er/goX8HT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)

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
