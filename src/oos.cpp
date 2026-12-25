// Expanding-window least-squares forecasts for many outcome series at once (ismi_oos_ols, ismi_oos_bootstrap).
//
// At forecast row u the model y_s = c + beta' Z_s + e (s = s0..u-h, complete rows only) is fitted and the forecast is
// c + beta' Z_u. The cross products X'X and X'Y (X = (1, Z)) gain one row per month. The system is solved by a
// Cholesky factor in the natural column order; a column whose pivot is negligible next to its own sum of squares
// (collinear with earlier columns, or never varying) is dropped with a zero coefficient, as R's pivoted QR does. All
// columns of Y share the predictors and the pattern of complete rows, so a bootstrap with B outcome series costs one
// factorization per date.

#include <Rcpp.h>
#include <vector>
#include <cmath>

using namespace Rcpp;

// [[Rcpp::export(.ismi_oos_ols_cpp)]]
NumericMatrix ismi_oos_ols_cpp(NumericMatrix Z, NumericMatrix Y, LogicalVector okrow, int s0, IntegerVector us,
                               int h) {
  const int Tn = Z.nrow();
  const int p = Z.ncol();
  const int k = p + 1;
  const int B = Y.ncol();
  const int nu = us.size();
  NumericMatrix F(nu, B);
  std::fill(F.begin(), F.end(), NA_REAL);
  std::vector<double> XtX((size_t)k * k, 0.0), XtY((size_t)k * B, 0.0), L((size_t)k * k), C((size_t)k * B), xr(k);
  std::vector<char> keep(k);
  int added = s0 - 2;                         // 0-based last row added
  for (int mm = 0; mm < nu; ++mm) {
    const int u = us[mm] - 1;
    while (added < u - h) {
      ++added;
      if (!okrow[added]) continue;
      xr[0] = 1.0;
      for (int j = 0; j < p; ++j) xr[j + 1] = Z(added, j);
      for (int c2 = 0; c2 < k; ++c2) for (int c1 = 0; c1 <= c2; ++c1) XtX[c1 + (size_t)c2 * k] += xr[c1] * xr[c2];
      for (int b = 0; b < B; ++b) {
        const double yv = Y(added, b);
        for (int j = 0; j < k; ++j) XtY[j + (size_t)b * k] += xr[j] * yv;
      }
    }
    // Cholesky (lower, L L' = X'X restricted to the kept columns) with dropping of negligible pivots
    for (int j = 0; j < k; ++j) {
      keep[j] = 0;
      for (int r = 0; r < k; ++r) L[r + (size_t)j * k] = 0.0;
    }
    int nkeep = 0;
    for (int j = 0; j < k; ++j) {
      const double djj = XtX[j + (size_t)j * k];
      double s = djj;
      for (int l = 0; l < j; ++l) if (keep[l]) s -= L[j + (size_t)l * k] * L[j + (size_t)l * k];
      if (!(s > 1e-9 * djj) || !(djj > 0)) continue;
      keep[j] = 1;
      ++nkeep;
      const double d = std::sqrt(s);
      L[j + (size_t)j * k] = d;
      for (int r = j + 1; r < k; ++r) {
        double v = XtX[j + (size_t)r * k];
        for (int l = 0; l < j; ++l) if (keep[l]) v -= L[r + (size_t)l * k] * L[j + (size_t)l * k];
        L[r + (size_t)j * k] = v / d;
      }
    }
    if (nkeep == 0) continue;
    xr[0] = 1.0;
    bool fin = true;
    for (int j = 0; j < p; ++j) {
      xr[j + 1] = Z(u, j);
      if (!std::isfinite(xr[j + 1])) fin = false;
    }
    if (!fin) continue;
    for (int b = 0; b < B; ++b) {
      double* cb = &C[(size_t)b * k];
      for (int j = 0; j < k; ++j) {        // forward: L c = X'y
        if (!keep[j]) {
          cb[j] = 0.0;
          continue;
        }
        double v = XtY[j + (size_t)b * k];
        for (int l = 0; l < j; ++l) if (keep[l]) v -= L[j + (size_t)l * k] * cb[l];
        cb[j] = v / L[j + (size_t)j * k];
      }
      for (int j = k - 1; j >= 0; --j) {   // backward: L' beta = c
        if (!keep[j]) continue;
        double v = cb[j];
        for (int l = j + 1; l < k; ++l) if (keep[l]) v -= L[l + (size_t)j * k] * cb[l];
        cb[j] = v / L[j + (size_t)j * k];
      }
      double f = 0.0;
      for (int j = 0; j < k; ++j) if (keep[j]) f += xr[j] * cb[j];
      F(mm, b) = f;
    }
  }
  return F;
}
