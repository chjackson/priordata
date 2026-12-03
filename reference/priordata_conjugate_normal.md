# Obtain normal prior data by conjugacy given elicited quantiles and a sample from the vague prior.

The normal is fitted to the vague prior sample by setting the mean to
the median, and setting the SD to the difference between the 2.5% and
97.5% quantiles divided by `qnorm(0.975)`.

The normal is fitted to the elicited quantiles by least squares on the
CDF scale (as in `fitdist` from the `SHELF` package).

## Usage

``` r
priordata_conjugate_normal(sample_prior, elicited)
```

## Arguments

- sample_prior:

  Vector of samples of the quantity of interest from the vague prior.

- elicited:

  Data frame with columns `quantiles` and `probs`, giving points on the
  elicited CDF. The quantiles must include at least one credible limit
  below 0.4 (40%) and at least one above 0.6 (60%).

## Value

A data frame with components `ybar` and `se`, the empirical mean and
standard error comprising the prior data.
