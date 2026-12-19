// Rolling-window autoregressive benchmarks for every category (equation 3 of Lansing and Shapiro, 2026).
//
// For category i and window end t, the AR(p) with a constant (and optional common regressors) is fitted by least
// squares on the inflation outcomes t - window + 1 + p, ..., t (rolling window), or first_i + p, ..., t (expanding
// window, first_i the first inflation observation of category i, once t - first_i + 1 >= min_window). The fit uses the centred normal equations solved by a
// Cholesky factor of the (p + q) x (p + q) cross-product, which is exact for these small systems. Stored per (t, i):
// the last K residuals of the window (newest first), the sum of the AR coefficients (rho), the AR(1) slope of the
// window's residuals with a constant (alpha), the residual standard deviation (denominator n - 1) and the number of
// outcomes. Categories run in parallel.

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
                      int nthreads, int expanding, IntegerVector first, int min_window) {
  const int Tn = pi.nrow();
  const int N = pi.ncol();
  const int q = xreg.ncol();
  const int nt = t_idx.size();
  const int k = p + q;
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
#ifdef _OPENMP
  if (nthreads < 1) nthreads = 1;
#pragma omp parallel for num_threads(nthreads) schedule(dynamic)
#endif
  for (int i = 0; i < N; ++i) {
    const double* x = P + (size_t)i * Tn;
    std::vector<double> A(k * k), b(k), xm(k), e;
    std::vector<double> Z;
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
      bool ok = true;
      for (int r = r0 - p; r <= t && ok; ++r) if (!std::isfinite(x[r])) ok = false;
      for (int j = 0; j < q && ok; ++j) for (int r = r0; r <= t; ++r) if (!std::isfinite(XR[r + (size_t)j * Tn])) { ok = false; break; }
      if (!ok) continue;
      // regressors: lags 1..p, then the common regressors
      Z.assign((size_t)n * k, 0.0);
      double ym = 0.0;
      for (int r = 0; r < n; ++r) ym += x[r0 + r];
      ym /= n;
      for (int j = 0; j < k; ++j) {
        double m = 0.0;
        for (int r = 0; r < n; ++r) {
          double v = j < p ? x[r0 + r - j - 1] : XR[r0 + r + (size_t)(j - p) * Tn];
          Z[r + (size_t)j * n] = v;
          m += v;
        }
        xm[j] = m / n;
      }
      for (int j = 0; j < k; ++j) {
        for (int l = 0; l <= j; ++l) {
          double s2 = 0.0;
          for (int r = 0; r < n; ++r) s2 += (Z[r + (size_t)j * n] - xm[j]) * (Z[r + (size_t)l * n] - xm[l]);
          A[j + l * k] = s2;
          A[l + j * k] = s2;
        }
        double sy = 0.0;
        for (int r = 0; r < n; ++r) sy += (Z[r + (size_t)j * n] - xm[j]) * (x[r0 + r] - ym);
        b[j] = sy;
      }
      if (!chol_solve(A, b, k)) continue;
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
      double rs = 0.0;
      for (int j = 0; j < p; ++j) rs += b[j];
      RH[cell] = rs;
      SD[cell] = std::sqrt(ss / (n - 1));
      NO[cell] = n;
      // AR(1) of the residuals with a constant: slope = cov(e_t, e_t-1) / var(e_t-1) over r = 1..n-1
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
      AL[cell] = sxx > 0 ? sxy / sxx : NA_REAL;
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
