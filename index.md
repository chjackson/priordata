# Prior data

An alternative way to include prior information in Bayesian models.

In an analysis with prior data:

1.  Prior probability judgements for some quantity of interest are
    converted to a synthetic dataset known as **prior data**.

2.  The prior data and the observed data are analysed jointly under a
    prior that excludes the judgements specified in step 1. Typically
    this will be a vague prior.

Thus we can interpret the prior data as what the expert observed to
update their judgements from the vague prior to the informed judgement.

This technique is particularly useful when we cannot easily elicit
priors for the model parameters, but we can elicit a prior for some
function of those parameters.

For example, in very flexible or nonlinear models, such as flexible
parametric survival models, the parameters generally do not have applied
meanings. On the other hand, in most applications, we know a little
beforehand about what we are studying. In survival analysis, we might be
able to make judgements about survival probabilities at some time, or
the survival time.

The `priordata` package provides tools to construct prior data.

This allows the user to jointly model the prior data with their observed
data, for example in a probabilistic programming language such as Stan
(the `priordata` package does not do this part).

The methods are explained fully in [Jackson and Goudie (arXiV
preprint)](https://arxiv.org/abs/2612.32211).

## What we need to use prior data

To construct prior data for a quantity of interest \\\phi\\, a function
of the model parameters, we need to supply:

1.  elicited information for \\\phi\\, as a set of quantiles and
    probabilities (e.g. a median and 95% credible interval).

2.  a sample from a prior distribution for \\\phi\\ which *excludes*
    that elicited information. This is produced by defining a prior
    \\p_v()\\ for the model parameters (typically vague), sampling from
    it and transforming to a sample for \\\phi\\.

## Functions provided in the priordata package

The main functions are:

- `priordata_opt_binomial(sample_prior, elicited)` used when \\\phi\\ is
  a binary outcome probability,

- `priordata_opt_normal(sample_prior, elicited)` used when \\\phi\\ is
  the expectation of a continuous quantity.

These return the prior data that best fit the elicited information.

In each of these, `sample_prior` is a sample from the prior of \\\phi\\,
and `elicited` is a data frame or list with components `probs` and
`quantiles`.

The vignettes give worked examples of constructing, checking and using
prior data:

- [`vignette("example_binary", package = "priordata")`](https://chjackson.github.io/priordata/articles/example_binary.md)
  for a [binary
  outcome](https://chjackson.github.io/priordata/articles/example_binary.html)
  probability.

- [`vignette("example_normal", package = "priordata")`](https://chjackson.github.io/priordata/articles/example_normal.md)
  for a [continuous
  outcome](https://chjackson.github.io/priordata/articles/example_normal.html)
  expectation.
