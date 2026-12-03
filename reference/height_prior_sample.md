# Draw a sample from the prior for mean height in the Preece-Baines nonlinear growth model

Draw a sample from the prior for mean height in the Preece-Baines
nonlinear growth model

## Usage

``` r
height_prior_sample(n = 1, priors = NULL, age = NULL, pred = "indiv")
```

## Arguments

- n:

  Number of draws

- priors:

  List of prior parameters:

  `mh1`, `sh1` mean and standard deviation of `log(h1)`, where `h1` is
  the asymptotic fully-grown height

  `ph0a`, `ph0b` shape parameters for beta distribution of `h0`, the
  height at age `gamma`, expressed as a proportion of `h1`.

  `ms0`, `ss0` mean and standard deviation of `log(s0)`

  `mds`, `sds` mean and standard deviation of `log(s1)`

  `mingamma`, `maxgamma` minimum and maximum values for uniform
  distribution of `gamma`

  `msd`, `ssd` mean and standard deviation of error SD

- age:

  Vector of ages ?? or scalar

- pred:

  If `"indiv"`, then the individual-level height is sampled, including
  the error. If `"mean"` then the average height is sampled.

## Value

Data frame in long format with columns for age, height and draw
