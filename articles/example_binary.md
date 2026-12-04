# Examples of prior data: binary outcomes

This vignette gives a simple example of expressing priors as data using
the `priordata` package.

This is done when we have substantive information about a function of
parameters, but it is hard to specify this information on the parameters
directly.

In a prior data analysis, this information is converted to a synthetic
“prior dataset”, to be analysed jointly with the observed data under a
vague prior. This would generally be done using a probabilistic
programming language such as Stan.

The prior data is any dataset that would update the vague prior to the
substantive information.

Here we illustrate the use of prior data to express judgements about the
**probability of a binary outcome**.

See
[`vignette("example_normal", package = "priordata")`](https://chjackson.github.io/priordata/articles/example_normal.md)
for an example with judgements about the expectation of a [continuous
outcome](https://chjackson.github.io/priordata/articles/example_normal.md).

## Flexible survival model

Many flexible survival models have parameters that are hard to
interpret. The generalised gamma model is an example.

Using the parameterisation as in `dgengamma` in the `flexsurv` package,
this has survivor function:

\\ S(t\|\mu,\sigma,Q) = \left\\ \begin{array}{ll}
S_G(\frac{\exp(Qw)}{Q^2} ~ \| ~ \frac{1}{Q^2}, 1) & (Q \> 0 )\\ 1 -
S_G(\frac{\exp(Qw)}{Q^2} ~ \| ~ \frac{1}{Q^2}, 1) & (Q \< 0)\\ S_L(t ~
\| ~ \mu, \sigma) & (Q = 0) \end{array} \right. \\

where \\w = (\log(t) - \mu)/\sigma\\, \\S_G(t \| a,1)\\ is the survivor
function of the gamma distribution with shape \\a\\ and scale \\1\\,
\\S_L(t \|\mu,\sigma)\\ is the survivor function of the log-normal
distribution with log-scale mean \\\mu\\ and standard deviation
\\\sigma\\, \\\mu,Q\\ have unrestricted range, and \\\sigma\\ is
positive.

The three parameters \\\mu\\, \\\sigma\\ and \\Q\\ do not have direct
interpretations.

We suppose we have “elicited” information about the 10-year survival
that we want to use as a prior in an analysis of data:

**We judge that after 10 years, the probability of survival could be as
high as 60% but is not thought to be lower than 20%**, interpreted as a
90% credible interval.

A workflow for using this information as “prior data” involves:

1.  specifying vague priors, and verifying their vagueness.

2.  deriving the prior data from the elicited information, verifying
    that when it is used to update the vague prior, it agrees with the
    elicited information.

3.  jointly analysing the prior data and observed data, under the vague
    prior.

## Specify the vague priors and verify their vagueness

First we specify vague priors \\p_v()\\ for the parameters, using the
typical normal distributions with large variances (for \\\sigma\\, this
is on the log scale).

We simulate a large sample of values from these priors.

``` r

nsim <- 10000
set.seed(2)
mu <- rnorm(nsim, 0, 10)
sigma <- exp(rnorm(nsim, 0, 10))
Q <- rnorm(nsim, 0, 10)
```

From these, we obtain samples from the vague prior for the survival
probability at a sequence of four times (`prior_surv`). The prior 95%
and 50% credible limits (`prob_summ`) are shown to span most of (0,1).

``` r

times <- c(1, 5, 10, 20)
qs <- c(0.025, 0.25, 0.5, 0.75, 0.975)
prob_summ <- matrix(nrow = length(times), ncol = length(qs))
for (i in seq_along(times)) {
  prior_surv <- flexsurv::pgengamma(times[i], mu, sigma, Q, lower.tail = FALSE)
  prob_summ[i, ] <- quantile(prior_surv, qs)
}
prob_summ <- cbind(times, as.data.frame(prob_summ)) |>
  setNames(c("years", paste0(100 * qs, "%")))
prob_summ
```

      years 2.5%        25%       50%       75% 97.5%
    1     1    0 0.00056352 0.5098391 1.0000000     1
    2     5    0 0.00000000 0.3116501 0.9815592     1
    3    10    0 0.00000000 0.2559977 0.9754200     1
    4    20    0 0.00000000 0.2013154 0.9681169     1

So these are verified to be actually vague, particularly in the context
of the elicited credible interval of (0.2, 0.6).

## Deriving the prior data

Deriving prior data needs two ingredients:

1.  the elicited information about the quantity of interest

2.  a sample from the vague prior for that quantity

Here the quantity of interest \\\phi\\ is the 10-year survival
probability. The elicited data is supplied as a data frame or list of
points on the elicited distribution (“quantiles”) and probabilities that
the elicited quantity is less than those points (“probs”). For a 90%
credible interval of 20% to 60% for the survival probability, we supply

``` r

elicited <- data.frame(quantiles = c(0.2, 0.6), probs = c(0.05, 0.95))
```

We obtain the following sample from the vague prior for \\\phi\\

``` r

sample_prior <- flexsurv::pgengamma(10, mu, sigma, Q, lower.tail = FALSE)
```

Then we seek the prior data which, when used to update the vague prior,
gives a posterior that agrees with the elicited summaries.

### Conjugate approximation

The simplest method is by a conjugate approximation: fitting a Beta
distribution to both the elicited information and the vague prior
sample. This is implemented in the function
[`priordata_conjugate_binomial()`](https://chjackson.github.io/priordata/reference/priordata_conjugate_binomial.md)
from the `priordata` package. The Beta distributions are fitted to the
elicited and sample quantiles by least squares on the CDF scale (as in
`fitdist` from the `SHELF` package). The prior data \\(y,n)\\ are
deduced as that which updates the prior \\Beta(a,b)\\ to the conjugate
posterior \\Beta(a+y, b+n-y)\\, rounding the solution to the nearest
integer.

``` r

library(priordata)
y_conj <- priordata_conjugate_binomial(sample_prior, elicited)
y_conj
```

      y  n    aprior    bprior    apost   bpost
    1 6 15 0.1123885 0.1377619 5.935194 9.22088

The conjugate prior data is (y,n) = (6,15).

### Optimised prior data

With not much more difficulty, the best-fitting prior data can be
estimated by optimisation. This is provided in
[`priordata_opt_binomial()`](https://chjackson.github.io/priordata/reference/priordata_opt_binomial.md).

This starts at the conjugate solution, and searches for the pair of
\\(y,n)\\ that gives the best fit of the resulting posterior to the
elicited information.

Fit is defined (by default) by the mean absolute deviation of the
posterior CDF probabilities compared to the elicited probabilities. A
greedy search is used, where we search within a window of the current
solution for a point that improves the loss. If a better point is found
then we repeat the search. If no better point is found then the
algorithm terminates.

``` r

y_opt <- priordata_opt_binomial(sample_prior, elicited, verbose = TRUE)
```

    Searching +-5 around: y=6, n=15, loss=0.00147769233528475
    Best in neighbourhood: y=6, n=15, loss=0.00147769233528475

In this example, the optimal prior data is (y,n) = (6,15).

## Checking agreement of prior data with elicited information

The function
[`post_cdf_binomial()`](https://chjackson.github.io/priordata/reference/post_cdf_binomial.md)
can be used to evaluate the CDF of a posterior resulting from a
combination of a vague prior with prior data for a binary outcome
probability. In this case, we evaluate the CDF for the optimised prior
data `y_opt`, at points `x`, given the sample from the vague prior.

These can be compared to the elicited points. If they agree, then we can
represent the elicited knowledge coherently in any analysis of observed
data, by jointly analysing the observed data and the prior data under
the vague prior.

To allow a check of the conjugate approximation to the prior data, the
parameters of the fitted Beta distributions are returned as components
of `y_conj`.

``` r

x <- ppoints(100)
dat <- data.frame(
  x = x,
  cdf_v = ecdf(sample_prior)(x),
  cdf_v_beta = pbeta(x, y_conj$aprior, y_conj$bprior),
  cdf_elic_beta = pbeta(x, y_conj$apost, y_conj$bpost),
  cdf_opt = post_cdf_binomial(sample_prior, y_opt, x)
)
```

Show code

``` r

library(ggplot2)
ggplot(dat, aes(x = x, y = cdf_v)) +
  geom_line() +
  geom_line(aes(x = x, y = cdf_v_beta), col = "red") +
  geom_line(aes(x = x, y = cdf_elic_beta), col = "blue") +
  geom_line(aes(x = x, y = cdf_opt), col = "darkgreen") +
  geom_point(aes(x = quantiles, y = probs), data = elicited, size = 2) +
  ## Label each fitted Beta next to its curve: the vague prior fit above
  ## its curve near x = 0.85, the elicited fit to the right of its 80% quantile
  annotate(
    "text",
    x = 0.85,
    y = pbeta(0.85, y_conj$aprior, y_conj$bprior) + 0.08,
    label = sprintf(
      "Beta(%.1f, %.1f) approximate prior",
      y_conj$aprior,
      y_conj$bprior
    ),
    col = "red",
    hjust = 0.5,
    vjust = 0
  ) +
  annotate(
    "text",
    x = 0.85,
    y = pbeta(0.85, y_conj$aprior, y_conj$bprior) + 0.04,
    label = "Empirical CDF of vague prior sample",
    col = "black",
    hjust = 0.5,
    vjust = 0
  ) +
  annotate(
    "text",
    x = qbeta(0.8, y_conj$apost, y_conj$bpost) + 0.03,
    y = 0.8,
    label = sprintf(
      "Beta(%.1f, %.1f) approximate posterior",
      y_conj$apost,
      y_conj$bpost
    ),
    col = "blue",
    hjust = 0
  ) +
  annotate(
    "text",
    x = qbeta(0.8, y_conj$apost, y_conj$bpost) + 0.03,
    y = 0.75,
    label = "Posterior under optimal prior data",
    col = "darkgreen",
    hjust = 0
  ) +
  xlab("Quantity of interest (10-year survival probability)") +
  ylab("Cumulative distribution function")
```

![](example_binary_files/figure-html/unnamed-chunk-8-1.png)

The posterior from the optimal prior data fits the two elicited points
well.

The conjugate prior data also fits well. The Beta (0.11,0.14) fits the
sample from the prior well, and the Beta (5.94,9.22) goes through the
elicited points.

### Checking the computation of the prior data

Checking and optimising the fit of the prior data relies on an
importance sampling procedure to compute the posterior given the vague
prior and prior data.

For this procedure to be reliable, a large enough sample should be
generated from the prior.

We can check the accuracy of importance sampling for a given prior
sample by examining the \\\hat{k}\\ diagnostic from
[`loo::psis()`](https://mc-stan.org/loo/reference/psis.html). If this
check succeeds, we can report the Monte Carlo standard error of the CDF
estimates.

``` r

cdf_diag <- post_cdf_binomial(
  sample_prior,
  y_opt,
  elicited$quantiles,
  mcse = "boot",
  diag = TRUE
)
cdf_diag
```

    [1] 0.05016607 0.94721069
    attr(,"mcse")
    [1] 0.003165988 0.003742984
    attr(,"psis")
    Computed from 10000 by 1 log-weights matrix.
    MCSE and ESS estimates assume independent draws (r_eff=1).

    All Pareto k estimates are good (k < 0.7).
    See help('pareto-k-diagnostic') for details.

``` r

stopifnot(attr(cdf_diag, "psis")$diagnostics$pareto_k < 0.7)
```

Here the \\\hat{k}\\ diagnostic is below 0.7, so the importance sampling
is reliable. The Monte Carlo standard errors for the CDF estimates of
(0.05,0.947) are (0.0032,0.0037) confirming that the posterior based on
the optimal prior data agrees with the nominal probabilities of 0.05 and
0.95 for the elicited quantiles, within Monte Carlo standard error.

Note that the fitted CDF for the optimal prior data in the figure above
is slightly jagged, which is the result of Monte Carlo error from 10000
samples from the prior. For a more accurate computation, a larger sample
should be drawn from the prior.

## Including the prior data in an analysis of observed data

Once the prior data have been derived, they can be included in an
analysis of observed data, by jointly analysing the prior data and
observed data under the vague prior.

This is beyond what the `priordata` package does. We suppose that the
user has already developed a model for their observed data. The user
should then add the prior data into their model as an extra outcome.
Generally this is possible using a probabilistic programming language
such as Stan.

For example, take the generalised gamma survival model described above.
We have survival times (observed or censored) for individuals
\\i=1,2,\ldots\\ that we want to model as

\\x_i \sim GenGamma(\mu, \sigma, Q)\\

and have converted the elicited 10-year survival probability to a prior
dataset \\(y,n)\\, the number of survivors \\y\\ in a synthetic sample
of \\n\\. The prior data is included in the model as

\\y \sim Binomial(n, S(10\|\mu,\sigma,Q))\\

where \\S()\\ indicates the survival probability at 10 years given the
parameters of the generalised gamma distribution.
