# Inflation inertia and shock persistence

Under the model of equations 1-2 of the paper, \\\pi_t = \mu +
\rho\pi\_{t-1} + \varepsilon_t\\ and \\\varepsilon_t =
\alpha\varepsilon\_{t-1} + u_t\\, inflation is the restricted AR(2)
\$\$\pi_t = \mu(1 - \alpha) + (\rho + \alpha)\pi\_{t-1} -
\rho\alpha\\\pi\_{t-2} + u_t\$\$ (footnote 5), which identifies \\\rho +
\alpha\\ and \\\rho\alpha\\ but not which root is which. `ismi_ar2()`
returns the AR(2) coefficients; `ismi_ar2_roots()` recovers the
unordered pair \\\\\rho, \alpha\\\\ from them. `ismi_momentum_corr()`
gives the time-series momentum (footnote 4)
\$\$\mathrm{Corr}(\Delta\pi_t, \Delta\pi\_{t-1}) = \frac{\rho + \alpha +
\rho\alpha - 1}{2},\$\$ which increases in both \\\rho\\ and \\\alpha\\.

## Usage

``` r
ismi_ar2(rho, alpha)

ismi_ar2_roots(phi1, phi2)

ismi_momentum_corr(rho, alpha)
```

## Arguments

- rho, alpha:

  inflation inertia and shock persistence (vectors), each in \\(-1,
  1)\\.

- phi1, phi2:

  the AR(2) coefficients.

## Value

`ismi_ar2()`: a matrix with columns `phi1`, `phi2`. `ismi_ar2_roots()`:
a matrix with the two roots (larger first). `ismi_momentum_corr()`: a
numeric vector.

## Examples

``` r
ismi_ar2(
    rho   = 0.5
  , alpha = 0.3
  )
#>      phi1  phi2
#> [1,]  0.8 -0.15
ismi_ar2_roots(
    phi1 = 0.8
  , phi2 = -0.15
  )
#>      root1 root2
#> [1,]   0.5   0.3
ismi_momentum_corr(
    rho   = c(0.2, 0.5)
  , alpha = c(0.3, 0.3)
  )
#> [1] -0.220 -0.025
```
