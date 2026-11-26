# Construct data for Stan implementation of Preece-Baines height model

Construct data for Stan implementation of Preece-Baines height model

## Usage

``` r
height_standat(
  obsdata,
  priors = NULL,
  pdata = NULL,
  age_pred = seq(0, 25, by = 0.5),
  pred = TRUE
)
```

## Arguments

- obsdata:

  Observed data: list or data frame with components age and height

- priors:

  List of prior parameters (TODO DOC)

- pdata:

  Prior data: data frame or list with components `age` `ybar` and `se`,
  giving empirical mean and standard error of height at each age.

- age_pred:

  Ages at which to produce predictions.

- pred:

  Produce predictions (`TRUE` or `FALSE`).
