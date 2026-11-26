# Prior data

An alternative way to include prior information in Bayesian models.

In an analysis with prior data:

1.  Prior probability judgements for some quantity of interest are
    converted to a synthetic dataset known as **prior data**.

2.  The prior data and the observed data are analysed jointly under a
    prior that excludes the judgements specified in step 1. Typically
    this will be a vague prior.

This technique is particularly useful when we cannot easily elicit
priors for the model parameters, but we can elicit a prior for some
function of those parameters. For example, in a parametric survival
model, where we can obtain a prior for the survival probability, but not
the parameters of the model.

The `priordata` package includes tools to aid with constructing and
using prior data.

The methods will be explained fully in a paper, to be made available
soon as a preprint.

## What we need to use prior data

In a prior data analysis, we supply information about a quantity of
interest $`\phi`$ that is a function of the model parameters.

To construct the prior data, we need to supply:

1.  elicited information for $`\phi`$, provided as a set of quantiles
    and probabilities (e.g. a median and 95% credible interval).

2.  a sample from a prior distribution for $`\phi`$ which *excludes*
    that elicited information. That is produced by defining a prior
    $`p_v()`$ for the model parameters (typically vague) and using Monte
    Carlo simulation to deduce the prior for $`\phi`$.

## Functions provided in the priordata package

The package provides two methods of obtaining the prior data from these
inputs.

1.  approximating inputs (a) and (b) with Beta or Normal conjugate
    distributions:
    [`priordata_conjugate_binomial()`](https://chjackson.github.io/priordata/reference/priordata_conjugate_binomial.md)
    and
    [`priordata_conjugate_normal()`](https://chjackson.github.io/priordata/reference/priordata_conjugate_normal.md).
    These call intermediate functions
    [`mle_fit_beta()`](https://chjackson.github.io/priordata/reference/mle_fit_beta.md)
    and
    [`mle_fit_normal()`](https://chjackson.github.io/priordata/reference/mle_fit_normal.md)
    to do the approximation.

2.  using optimisation to find prior data that optimally fits the
    elicited quantiles. This uses MCMC to deduce the true posterior
    given the prior $`p_v()`$ and a proposed $`y`$, and chooses $`y`$ to
    minimises the loss between the posterior and the elicited
    information.

    - Where the quantity $`\phi`$ is a probability, so the prior data is
      Binomial, the function
      [`binomial_opt_greedy()`](https://chjackson.github.io/priordata/reference/binomial_opt_greedy.md)
      can be used. This is a 2D optimisation over a discrete space of
      counts and denominators defining $`y`$.

    - Where $`\phi`$ is an expectation, so the prior data is a mean and
      standard error, an example script is provided that does a 2D
      Bayesian optimisation over this mean and standard error, using the
      `mlrMBO` package.

For the optimisation methods, the user should either

- supply a function `model_fn` that takes the prior data $`y`$ and
  produces a sample from the exact posterior given $`y`$, or

- use a mixture of normals to approximate to the prior for $`\phi`$
  implied by $`p_v()`$. The package then provides Stan-based code to
  deduce the posterior given by this mixture prior and the prior data
  $`y`$. This is intended for use if `model_fn` would be too expensive
  to evaluate.

The package also provides functions for the Preece-Baines height model,
that are used as an example here and in the paper.
