// Adaptive lasso by coordinate descent on the Gram matrix (Zou, 2006; Friedman, Hastie and Tibshirani, 2010).
//
// Minimises (1/2) b'Gb - c'b + lambda * sum_j w_j |b_j| for every lambda of a decreasing path, where G = X'X / N and
// c = X'y / N for the (standardized) design X of one estimation window. Working on G instead of X makes one sweep cost
// O(k^2) whatever the window length, so the expanding-window forecasts of ismi_alasso_paths() refit the whole path at
// every date cheaply. At the first date the path is solved downwards, each penalty warm-started from the previous one;
// at later dates each penalty starts from its own solution at the previous date (`B0`). Convergence follows glmnet: the largest G_jj * (change in b_j)^2 of a
// sweep below `tol`, with at
// most `maxit` sweeps per penalty (in designs with more coefficients than observations the smallest penalties may
// stop at the cap; the forecasts are then those of a nearly converged path). A coefficient with weight w_j = Inf (first-stage estimate exactly zero) stays at zero.

#include <Rcpp.h>
#include <vector>
#include <cmath>
#include <algorithm>

using namespace Rcpp;

static inline double soft(double z, double g) {
  if (z > g) return z - g;
  if (z < -g) return z + g;
  return 0.0;
}

// [[Rcpp::export(.ismi_alasso_cd)]]
NumericMatrix ismi_alasso_cd(NumericMatrix G, NumericVector c, NumericVector w, NumericVector lambda,
                             NumericMatrix B0, double tol, int maxit) {
  const int k = G.nrow();
  const int nl = lambda.size();
  NumericMatrix B(k, nl);
  const bool warm = B0.nrow() == k && B0.ncol() == nl;
  const double* GG = &G[0];
  const double* CC = &c[0];
  const double* WW = &w[0];
  double* BB = &B[0];
  // one penalty, starting from b (Gb = G b is set here); results to column l of B
  auto solve_one = [&](int l, std::vector<double>& b, std::vector<double>& Gb, std::vector<int>& act) {
    for (int j = 0; j < k; ++j) if (!std::isfinite(WW[j])) b[j] = 0.0;
    for (int i = 0; i < k; ++i) {
      double s = 0.0;
      for (int j = 0; j < k; ++j) s += GG[i + (size_t)j * k] * b[j];
      Gb[i] = s;
    }
    const double lam = lambda[l];
    // one coordinate update; returns gjj * change^2, the convergence measure of glmnet
    auto update = [&](int j) -> double {
      const double gjj = GG[j + (size_t)j * k];
      if (!(gjj > 0) || !std::isfinite(WW[j])) return 0.0;
      const double r = CC[j] - Gb[j] + gjj * b[j];
      const double nb = soft(r, lam * WW[j]) / gjj;
      const double d = nb - b[j];
      if (d == 0.0) return 0.0;
      const double* col = GG + (size_t)j * k;
      for (int i = 0; i < k; ++i) Gb[i] += col[i] * d;
      b[j] = nb;
      return d * d * gjj;
    };
    // active-set iterations: a full sweep, then sweeps over the non-zero coefficients until they settle, then a
    // full sweep again to check that no other coefficient enters; `maxit` bounds the total number of sweeps
    int sweeps = 0;
    while (sweeps < maxit) {
      double dmax = 0.0;
      for (int j = 0; j < k; ++j) dmax = std::max(dmax, update(j));
      ++sweeps;
      if (dmax < tol) break;
      act.clear();
      for (int j = 0; j < k; ++j) if (b[j] != 0.0) act.push_back(j);
      while (sweeps < maxit) {
        double da = 0.0;
        for (int j : act) da = std::max(da, update(j));
        ++sweeps;
        if (da < tol) break;
      }
    }
    for (int j = 0; j < k; ++j) BB[j + (size_t)l * k] = b[j];
  };
  // sequential: at the first date down the path (each penalty from the previous one), later from the same penalty
  // at the previous date (`B0`); running the penalties in parallel did not pay off for these small systems
  std::vector<double> b(k, 0.0), Gb(k);
  std::vector<int> act;
  for (int l = 0; l < nl; ++l) {
    if (warm) for (int j = 0; j < k; ++j) b[j] = std::isfinite(B0(j, l)) ? B0(j, l) : 0.0;
    solve_one(l, b, Gb, act);
  }
  return B;
}
