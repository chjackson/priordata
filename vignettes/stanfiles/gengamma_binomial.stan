// Generalized gamma survival model informed by binomial prior data.
//
// The prior data are y survivors out of n at time t:
//   y ~ Binomial(n, S(t | mu, sigma, Q))
// where S is the generalized gamma survivor function, parameterised as
// in flexsurv::pgengamma.  The parameters have vague normal priors,
// with sigma given a normal prior on the log scale.

functions {
  // log survivor function of the generalized gamma distribution
  real gengamma_lsurv(real t, real mu, real sigma, real Q, real Qtol) {
    real w = (log(t) - mu) / sigma;
    if (abs(Q) < Qtol) {
      // the Q -> 0 limit is the log-normal, and the gamma CDF is
      // numerically unreliable for the huge shape 1/Q^2 near there
      return normal_lccdf(w | 0, 1);
    }
    real shape = inv_square(Q);
    real x = shape * exp(Q * w);
    if (Q > 0)
      return gamma_lccdf(x | shape, 1);
    else
      return gamma_lcdf(x | shape, 1);
  }
}

data {
  int<lower=0> n;           // prior data: denominator
  int<lower=0, upper=n> y;  // prior data: number surviving
  real<lower=0> t;          // time at which survival is observed

  // vague priors: mu ~ N(0, prior_sd[1]), log(sigma) ~ N(0, prior_sd[2]),
  // Q ~ N(0, prior_sd[3])
  vector<lower=0>[3] prior_sd;

  // |Q| below which the log-normal limit is used
  real<lower=0> Qtol;

  // times at which to report the posterior survival probability
  int<lower=0> npred;
  vector<lower=0>[npred] tpred;
}

parameters {
  real mu;
  real log_sigma;
  real Q;
}

transformed parameters {
  real<lower=0> sigma = exp(log_sigma);
}

model {
  real lsurv = gengamma_lsurv(t, mu, sigma, Q, Qtol);

  mu ~ normal(0, prior_sd[1]);
  log_sigma ~ normal(0, prior_sd[2]);
  Q ~ normal(0, prior_sd[3]);

  // binomial log likelihood, written on the log scale for stability
  // when the survival probability is close to 0 or 1.  Terms with a
  // zero count are skipped, since 0 * log(0) would give NaN where the
  // survival probability underflows to exactly 0 or 1.
  if (y > 0)
    target += y * lsurv;
  if (n - y > 0)
    target += (n - y) * log1m_exp(lsurv);
}

generated quantities {
  real surv_t = exp(gengamma_lsurv(t, mu, sigma, Q, Qtol));
  vector[npred] surv_pred;
  for (i in 1:npred)
    surv_pred[i] = exp(gengamma_lsurv(tpred[i], mu, sigma, Q, Qtol));
}
