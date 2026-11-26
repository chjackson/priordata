# Package index

## Computing prior data

- [`priordata_conjugate_binomial()`](https://chjackson.github.io/priordata/reference/priordata_conjugate_binomial.md)
  : Obtain binomial prior data by conjugacy given elicited quantiles and
  a sample from the vague prior
- [`priordata_conjugate_normal()`](https://chjackson.github.io/priordata/reference/priordata_conjugate_normal.md)
  : Obtain normal prior data by conjugacy given elicited quantiles and a
  sample from the vague prior
- [`mle_fit_beta()`](https://chjackson.github.io/priordata/reference/mle_fit_beta.md)
  : Fit a Beta distribution to a Monte Carlo sample
- [`mle_fit_normal()`](https://chjackson.github.io/priordata/reference/mle_fit_normal.md)
  : Fit a Normal distribution to a Monte Carlo sample
- [`binomial_opt_greedy()`](https://chjackson.github.io/priordata/reference/binomial_opt_greedy.md)
  : Greedy optimisation procedure to find optimal binomially-distributed
  prior data representing elicited judgements about a probability
- [`pdata_to_sam_binomial()`](https://chjackson.github.io/priordata/reference/pdata_to_sam_binomial.md)
  : Calculate loss for a range of proposed binomial data y, n
- [`normal_objective()`](https://chjackson.github.io/priordata/reference/normal_objective.md)
  : Objective function for searching for optimal prior data that
  minimises loss between posterior and elicited information
- [`loss_post()`](https://chjackson.github.io/priordata/reference/loss_post.md)
  : Loss representing disagreement between elicited information about an
  arbitrary quantity and a sample from a posterior resulting from a
  "prior data" representation.
- [`mcse_loss()`](https://chjackson.github.io/priordata/reference/mcse_loss.md)
  : Monte Carlo standard error for loss estimate in loss_post

## Human height model

- [`PB1()`](https://chjackson.github.io/priordata/reference/PB1.md) :
  Preece-Baines nonlinear growth model for human height
- [`height_standat()`](https://chjackson.github.io/priordata/reference/height_standat.md)
  : Construct data for Stan implementation of Preece-Baines height model
- [`height_model_fn()`](https://chjackson.github.io/priordata/reference/height_model_fn.md)
  : Posterior given prior data and no observed data in the Preece-Baines
  height model

## Package overview

- [`priordata-package`](https://chjackson.github.io/priordata/reference/priordata-package.md)
  [`priordata`](https://chjackson.github.io/priordata/reference/priordata-package.md)
  : The 'priordata' package.
