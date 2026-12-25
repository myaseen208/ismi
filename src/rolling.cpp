// Rolling-window autoregressive benchmarks for every category (equation 3 of Lansing and Shapiro, 2026).
//
// For category i and window end t, the AR(p) with a constant (and optional common regressors) is fitted by least
// squares on the inflation outcomes t - window + 1 + p, ..., t (rolling window), or first_i + p, ..., t (expanding
// window, first_i the first inflation observation of category i, once t - first_i + 1 >= min_window). The fit uses the centred normal equations solved by a
// Cholesky factor of the (p + q) x (p + q) cross-product, which is exact for these small systems. Stored per (t, i):
// the last K residuals of the window (newest first), the sum of the AR coefficients (rho), the AR(1) slope of the
// window's residuals with a constant (alpha), the residual standard deviation (denominator n - 1) and the number of
// outcomes. Categories run in parallel. A series without gaps is handled with sliding moments: moving the window one
// month adds the new outcome and drops the oldest from the weighted moments of v = (y, 1, regressors), so the
// normal equations cost O(k^2) per step whatever the window length (the old cost was O(n k^2)); the sums are rebuilt
// from scratch every `window` steps (at least 120) to keep rounding drift away. The residuals, their sum of squares
// and their AR(1) slope are then evaluated directly over the window (O(n k)), as before. Series with gaps are fitted window by window as before. With time weights w (one per row; empty = unweighted) the coefficients are
// weighted least squares, as used by the block-weighted bootstrap (ismi_block_bootstrap); the residuals and their
// standard deviation stay unweighted.

#include <Rcpp.h>
#include <vector>
#include <cmath>
#ifdef _OPENMP
#include <omp.h>
#endif

using namespace Rcpp;

// solve A x = b for symmetric positive definite A (k x k, column major), in place; false if not positive definite
static bool chol_solve(std::vector<double>& A, std::vector<double>& b, int k) {
  for (int j = 0; j < k; ++j) {
    double s = A[j + j * k];
    for (int l = 0; l < j; ++l) s -= A[j + l * k] * A[j + l * k];
    if (!(s > 1e-12 * (1.0 + std::fabs(A[j + j * k])))) return false;
    double d = std::sqrt(s);
    A[j + j * k] = d;
    for (int r = j + 1; r < k; ++r) {
      double v = A[r + j * k];
      for (int l = 0; l < j; ++l) v -= A[r + l * k] * A[j + l * k];
      A[r + j * k] = v / d;
    }
  }
  for (int j = 0; j < k; ++j) {
    double v = b[j];
    for (int l = 0; l < j; ++l) v -= A[j + l * k] * b[l];
    b[j] = v / A[j + j * k];
  }
  for (int j = k - 1; j >= 0; --j) {
    double v = b[j];
    for (int l = j + 1; l < k; ++l) v -= A[l + j * k] * b[l];
    b[j] = v / A[j + j * k];
  }
  return true;
}

// [[Rcpp::export(.ismi_rolling_cpp)]]
List ismi_rolling_cpp(NumericMatrix pi, int p, int window, IntegerVector t_idx, int K, NumericMatrix xreg,
                      int nthreads, int expanding, IntegerVector first, int min_window, NumericVector w) {
  const int Tn = pi.nrow();
  const int N = pi.ncol();
  const int q = xreg.ncol();
  const int nt = t_idx.size();
  const int k = p + q;
  const int m = k + 2;                    // v = (y, 1, lags, regressors)
  NumericVector tail(Tn * N * K, NA_REAL);
  NumericMatrix rho(Tn, N), alpha(Tn, N), sdr(Tn, N);
  IntegerMatrix nobs(Tn, N);
  std::fill(rho.begin(), rho.end(), NA_REAL);
  std::fill(alpha.begin(), alpha.end(), NA_REAL);
  std::fill(sdr.begin(), sdr.end(), NA_REAL);
  const double* P = &pi[0];
  const double* XR = q > 0 ? &xreg[0] : nullptr;
  double* TL = &tail[0];
  double* RH = &rho[0];
  double* AL = &alpha[0];
  double* SD = &sdr[0];
  int* NO = &nobs[0];
  const int* TI = &t_idx[0];
  const int* FI = &first[0];
  const bool weighted = w.size() == Tn;
  const double* WT = weighted ? &w[0] : nullptr;
  // the sliding updates need t_idx increasing and complete regressors; otherwise every window is fitted directly
  bool xr_ok = true;
  for (size_t c = 0; c < (size_t)Tn * q && xr_ok; ++c) if (!std::isfinite(XR[c])) xr_ok = false;
  bool incr = true;
  for (int s = 1; s < nt; ++s) if (TI[s] <= TI[s - 1]) incr = false;
  std::vector<double> xmu(q, 0.0);
  for (int j = 0; j < q && xr_ok; ++j) {
    double a = 0.0;
    for (int r = 0; r < Tn; ++r) a += XR[r + (size_t)j * Tn];
    xmu[j] = a / Tn;
  }
#ifdef _OPENMP
  if (nthreads < 1) nthreads = 1;
#pragma omp parallel for num_threads(nthreads) schedule(dynamic)
#endif
  for (int i = 0; i < N; ++i) {
    const double* x = P + (size_t)i * Tn;
    std::vector<double> A(k * k), b(k), xm(k), e, Z;
    // store the results of window (t, n) from coefficients c0 (intercept) and b, residuals by direct evaluation
    auto store_common = [&](int t, int n, double sd, double al) {
      const size_t cell = (size_t)t + (size_t)i * Tn;
      double rs = 0.0;
      for (int j = 0; j < p; ++j) rs += b[j];
      RH[cell] = rs;
      SD[cell] = sd;
      NO[cell] = n;
      AL[cell] = al;
    };
    // ---- direct fit of one window (any data); the original algorithm
    auto direct = [&](int t, int r0) {
      const int n = t - r0 + 1;
      bool ok = true;
      for (int r = r0 - p; r <= t && ok; ++r) if (!std::isfinite(x[r])) ok = false;
      for (int j = 0; j < q && ok; ++j) for (int r = r0; r <= t; ++r) if (!std::isfinite(XR[r + (size_t)j * Tn])) { ok = false; break; }
      if (!ok) return;
      Z.assign((size_t)n * k, 0.0);
      std::vector<double> wr(n, 1.0);
      double sw = n;
      if (weighted) {
        sw = 0.0;
        for (int r = 0; r < n; ++r) {
          wr[r] = WT[r0 + r];
          sw += wr[r];
        }
        if (!(sw > 0)) return;
      }
      double ym = 0.0;
      for (int r = 0; r < n; ++r) ym += wr[r] * x[r0 + r];
      ym /= sw;
      for (int j = 0; j < k; ++j) {
        double mm = 0.0;
        for (int r = 0; r < n; ++r) {
          double v = j < p ? x[r0 + r - j - 1] : XR[r0 + r + (size_t)(j - p) * Tn];
          Z[r + (size_t)j * n] = v;
          mm += wr[r] * v;
        }
        xm[j] = mm / sw;
      }
      for (int j = 0; j < k; ++j) {
        for (int l = 0; l <= j; ++l) {
          double s2 = 0.0;
          for (int r = 0; r < n; ++r) s2 += wr[r] * (Z[r + (size_t)j * n] - xm[j]) * (Z[r + (size_t)l * n] - xm[l]);
          A[j + l * k] = s2;
          A[l + j * k] = s2;
        }
        double sy = 0.0;
        for (int r = 0; r < n; ++r) sy += wr[r] * (Z[r + (size_t)j * n] - xm[j]) * (x[r0 + r] - ym);
        b[j] = sy;
      }
      if (!chol_solve(A, b, k)) return;
      double c0 = ym;
      for (int j = 0; j < k; ++j) c0 -= b[j] * xm[j];
      e.assign(n, 0.0);
      double ss = 0.0;
      for (int r = 0; r < n; ++r) {
        double f = c0;
        for (int j = 0; j < k; ++j) f += b[j] * Z[r + (size_t)j * n];
        e[r] = x[r0 + r] - f;
        ss += e[r] * e[r];
      }
      const size_t cell = (size_t)t + (size_t)i * Tn;
      for (int j = 0; j < K && j < n; ++j) TL[cell + (size_t)j * Tn * N] = e[n - 1 - j];
      double m1 = 0.0, m0 = 0.0;
      for (int r = 1; r < n; ++r) {
        m1 += e[r];
        m0 += e[r - 1];
      }
      m1 /= (n - 1);
      m0 /= (n - 1);
      double sxy = 0.0, sxx = 0.0;
      for (int r = 1; r < n; ++r) {
        sxy += (e[r - 1] - m0) * (e[r] - m1);
        sxx += (e[r - 1] - m0) * (e[r - 1] - m0);
      }
      store_common(t, n, std::sqrt(ss / (n - 1)), sxx > 0 ? sxy / sxx : NA_REAL);
    };
    // ---- sliding moments for a series without gaps after its first value
    bool clean = xr_ok && incr && FI[i] >= 0;
    for (int r = std::max(FI[i], 0); r < Tn && clean; ++r) if (!std::isfinite(x[r])) clean = false;
    double mu = 0.0;
    if (clean) {
      for (int r = FI[i]; r < Tn; ++r) mu += x[r];
      mu /= (Tn - FI[i]);
    }
    std::vector<double> WV(m * m, 0.0), v(m);
    int lo = 0, hi = -1, adds = 0;
    auto vrow = [&](int r, double* out) {
      out[0] = x[r] - mu;
      out[1] = 1.0;
      for (int j = 0; j < p; ++j) out[2 + j] = x[r - j - 1] - mu;
      for (int j = 0; j < q; ++j) out[2 + p + j] = XR[r + (size_t)j * Tn] - xmu[j];
    };
    auto add_row = [&](int r) {        // r == hi + 1
      vrow(r, v.data());
      const double wt = weighted ? WT[r] : 1.0;
      for (int c2 = 0; c2 < m; ++c2) for (int c1 = 0; c1 <= c2; ++c1) WV[c1 + c2 * m] += wt * v[c1] * v[c2];
      hi = r;
      ++adds;
    };
    auto drop_row = [&](int r) {       // r == lo
      vrow(r, v.data());
      const double wt = weighted ? WT[r] : 1.0;
      for (int c2 = 0; c2 < m; ++c2) for (int c1 = 0; c1 <= c2; ++c1) WV[c1 + c2 * m] -= wt * v[c1] * v[c2];
      lo = r + 1;
    };
    auto rebuild = [&](int r0, int t) {
      std::fill(WV.begin(), WV.end(), 0.0);
      lo = r0;
      hi = r0 - 1;
      adds = 0;
      for (int r = r0; r <= t; ++r) add_row(r);
      adds = 0;
    };
    const int refresh = std::max(window, 120);
    for (int s = 0; s < nt; ++s) {
      const int t = TI[s] - 1;              // 0-based end row
      int r0;                               // first outcome row
      if (expanding) {
        if (FI[i] < 0 || t - FI[i] + 1 < min_window) continue;
        r0 = FI[i] + p;
      } else {
        r0 = t - window + 1 + p;
      }
      if (r0 - p < 0 || r0 > t) continue;
      const int n = t - r0 + 1;
      if (n < k + 3) continue;
      if (!clean) {
        direct(t, r0);
        continue;
      }
      if (r0 - p < FI[i]) continue;         // the window reaches before the first value
      if (hi < lo || r0 < lo || r0 > hi + 1 || t < hi || adds > refresh) {
        rebuild(r0, t);
      } else {
        while (lo < r0) drop_row(lo);
        while (hi < t) add_row(hi + 1);
      }
      // weighted fit: centred normal equations from the moments of v (indices: 0 = y, 1 = constant, 2.. = z)
      // WV holds the upper triangle (row <= column) of the weighted moments of v = (y, 1, z)
      const double sw = WV[1 + 1 * m];
      if (!(sw > 0)) continue;
      for (int j = 0; j < k; ++j) {
        const double zj = WV[1 + (2 + j) * m];
        for (int l = 0; l <= j; ++l) {
          const double val = WV[(2 + l) + (2 + j) * m] - zj * WV[1 + (2 + l) * m] / sw;
          A[j + l * k] = val;
          A[l + j * k] = val;
        }
        b[j] = WV[0 + (2 + j) * m] - zj * WV[0 + 1 * m] / sw;
      }
      // a regressor that is constant in the window makes the system singular, as in the direct fit (the raw moments
      // leave rounding noise where centred sums give an exact zero)
      bool sing = false;
      for (int j = 0; j < k && !sing; ++j) {
        if (!(A[j + j * k] > 1e-10 * (WV[(2 + j) + (2 + j) * m] + 1e-300))) sing = true;
      }
      if (sing) continue;
      const bool yconst = !(WV[0] - WV[1 * m] * WV[1 * m] / sw > 1e-12 * (WV[0] + 1e-300));
      if (!chol_solve(A, b, k)) continue;
      double c0 = WV[0 + 1 * m];
      for (int j = 0; j < k; ++j) c0 -= b[j] * WV[1 + (2 + j) * m];
      c0 /= sw;
      if (yconst) {            // a flat window: zero slopes and exactly zero residuals, as in the direct fit
        std::fill(b.begin(), b.end(), 0.0);
        c0 = x[r0] - mu;
      }
      // residuals of the window, evaluated directly (O(n k)): exact sum of squares and residual AR(1)
      e.assign(n, 0.0);
      double ss = 0.0;
      for (int r = 0; r < n; ++r) {
        const int rr = r0 + r;
        double f = x[rr] - mu - c0;
        for (int j = 0; j < p; ++j) f -= b[j] * (x[rr - j - 1] - mu);
        for (int j = 0; j < q; ++j) f -= b[p + j] * (XR[rr + (size_t)j * Tn] - xmu[j]);
        e[r] = f;
        ss += f * f;
      }
      double m1 = 0.0, m0 = 0.0;
      for (int r = 1; r < n; ++r) {
        m1 += e[r];
        m0 += e[r - 1];
      }
      m1 /= (n - 1);
      m0 /= (n - 1);
      double sxy = 0.0, sxx = 0.0;
      for (int r = 1; r < n; ++r) {
        sxy += (e[r - 1] - m0) * (e[r] - m1);
        sxx += (e[r - 1] - m0) * (e[r - 1] - m0);
      }
      const size_t cell = (size_t)t + (size_t)i * Tn;
      for (int j = 0; j < K && j < n; ++j) TL[cell + (size_t)j * Tn * N] = e[n - 1 - j];
      store_common(t, n, std::sqrt(ss / (n - 1)), sxx > 0 ? sxy / sxx : NA_REAL);
    }
  }
  tail.attr("dim") = IntegerVector::create(Tn, N, K);
  return List::create(_["tail"] = tail, _["rho"] = rho, _["alpha"] = alpha, _["sd"] = sdr, _["n"] = nobs);
}

// Momentum indicators: M+[t, i] = 1 when the last k residuals of the window ending in t are all positive, M- when all
// negative (equations 4-5); avail = the window was fitted.
// [[Rcpp::export(.ismi_momentum_cpp)]]
List ismi_momentum_cpp(NumericVector tail, int k) {
  IntegerVector d = tail.attr("dim");
  const int Tn = d[0], N = d[1], K = d[2];
  if (k > K) stop("k = %d exceeds the number of stored residuals K = %d", k, K);
  NumericMatrix pos(Tn, N), neg(Tn, N);
  LogicalMatrix avail(Tn, N);
  const size_t TN = (size_t)Tn * N;
  for (size_t c = 0; c < TN; ++c) {
    const double e0 = tail[c];
    if (!std::isfinite(e0)) {
      avail[c] = false;
      continue;
    }
    avail[c] = true;
    bool allp = true, alln = true;
    for (int j = 0; j < k; ++j) {
      const double v = tail[c + j * TN];
      if (!(v > 0)) allp = false;
      if (!(v < 0)) alln = false;
    }
    pos[c] = allp ? 1.0 : 0.0;
    neg[c] = alln ? 1.0 : 0.0;
  }
  return List::create(_["pos"] = pos, _["neg"] = neg, _["avail"] = avail);
}
