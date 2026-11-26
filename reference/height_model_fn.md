# Posterior given prior data and no observed data in the Preece-Baines height model

Posterior given prior data and no observed data in the Preece-Baines
height model

## Usage

``` r
height_model_fn(pdata, agei, ...)
```

## Arguments

- pdata:

  Prior data: data frame or list with components `age` `ybar` and `se`,
  giving empirical mean and standard error of height at each age.

- agei:

  Vector of ages at which to sample the posterior predictive
  distribution of height

- ...:

  Passed to
  [`rstan::sampling`](https://mc-stan.org/rstan/reference/stanmodel-method-sampling.html).

## Value

A sample from the posterior. The R-hat convergence diagnostics and HMC
sampling diagnostics are included in an attribute `"diags"`.
