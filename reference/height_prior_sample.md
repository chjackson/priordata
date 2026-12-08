# Sample heights from the prior predictive distribution of the Preece-Baines growth model

Draws parameters of the Preece-Baines model
([`PB1()`](https://chjackson.github.io/priordata/reference/PB1.md)) from
their priors, and returns the implied height at each age, either for an
individual (including the error) or the expected height.

## Usage

``` r
height_prior_sample(n = 1, priors = NULL, age = NULL, dist = c("pred", "mean"))
```

## Arguments

- n:

  Number of draws.

- priors:

  List of prior parameters. Any that are omitted take the default value
  given in brackets.

  `mh1`, `sh1` (`log(100)`, 0.7): mean and standard deviation of
  `log(h1)`, where `h1` is the asymptotic fully-grown height.

  `ph0a`, `ph0b` (1, 1): shape parameters of the Beta distribution of
  `h0 / h1`, the height at age `gamma` expressed as a proportion of
  `h1`.

  `ms0`, `ss0` (0, 0.5): mean and standard deviation of `log(s0)`.

  `mds`, `sds` (0, 0.5): mean and standard deviation of `log(s1 - s0)`.

  `mingamma`, `maxgamma` (0, 20): minimum and maximum of the uniform
  distribution of `gamma`.

  `msd`, `ssd` (0, 0.2): mean and standard deviation of the log of the
  error standard deviation.

- age:

  Vector of ages. By default, `0:30`.

- dist:

  If `"pred"` (the default), this samples from the predictive
  distribution of individual-level height, including the error. If
  `"mean"` then the expected height is sampled.

## Value

Data frame in long format with columns `age`, `height` and `draw`.
