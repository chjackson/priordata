# Examples of prior data: normal outcomes

``` math
\newcommand{\btheta}{\boldsymbol{\theta}}
```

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
**expectation of a continuous outcome**, where this is a complex
function of the parameters of a nonlinear model.

See
[`vignette("example_binary", package = "priordata")`](https://chjackson.github.io/priordata/articles/example_binary.md)
for an example with judgements about the probability of a [binary
outcome](https://chjackson.github.io/priordata/articles/example_binary.md).

## Preece-Baines human growth model

A commmonly-used nonlinear model for height $`y`$ at age $`t`$
(originally from Preece and Baines ([1978](#ref-preece1978new))) is
$`y = h(t) + \epsilon`$, with $`\epsilon \sim N(0,\sigma^2)`$ and

``` math
h(t) = h_1 - \frac{2(h_1 - h_0)}{\exp\{s_0(t - \gamma)\} + \exp\{s_1(t-\gamma)\}}
```

$`h_1`$ is the (asymptotically) fully-grown height, where $`h_0`$ is the
height at some age $`\gamma`$ before reaching $`h_1`$, $`\gamma`$ is
close to (but not equal to) the age of fastest growth, and $`s_0,s_1`$
are related to the rates of growth in early childhood and in
adolescence.

The parameters are re-expressed as \$\btheta = (h_1, p_h, s_0, \delta_s,
\gamma, \sigma)\$, with $`h_0=h_1 p_h`$, $`0< p_h < 1`$,
$`s_1 = s_0 + \delta_s`$, $`\delta_s > 0`$, to enforce the constraints
$`0 < h_0 < h_1`$ and $`s_1 > s_0`$. $`\gamma`$ is constrained to be
between age 0 and 30 years.

## Elicited information for height

We have the following elicited mean and standard deviation for height at
ages 2, 8, 13, 18 and 30 years:

> Note: The quantity of interest $`\phi`$ here that we have elicited is
> a prediction for an individual, not an average. So the elicited mean
> and SD encapsulate all of: expectations about an individual’s height,
> beliefs about the variation between individuals in height, and
> uncertainty about the parameters of the height model. We want to
> convert it into a prior dataset $`\overline{y},se`$, which we conceive
> as a summarised synthetic dataset that the expert has oberved to come
> up with their belief.

``` r

height_elic <- data.frame(
  age = c(2, 8, 13, 18, 30),
  mean = c(88, 130, 160, 172, 172),
  sd = c(3.5, 5.5, 8, 9.5, 5)
) |>
  dplyr::mutate(lower = mean - 1.96 * sd, upper = mean + 1.96 * sd)
```

For the `priordata` package, we need the elicited information in the
form of probabilities and quantiles for an elicited distribution. This
is produced here for each age, with the results stacked into a single
data frame. The value in `probs` is the elicited probability that the
quantity of interest (here individual height) is less than the value in
`quantiles`. The elicited mean and SD are used to produce the quantiles,
assuming a normal distribution.

``` r

height_elic_summ <- height_elic |>
  slice(rep(1:nrow(height_elic), each = 3)) |>
  mutate(probs = rep(c(0.025, 0.5, 0.975), nrow(height_elic))) |>
  mutate(quantiles = qnorm(probs, mean, sd)) |>
  select(age, probs, quantiles)
height_elic_summ
```

       age probs quantiles
    1    2 0.025  81.14013
    2    2 0.500  88.00000
    3    2 0.975  94.85987
    4    8 0.025 119.22020
    5    8 0.500 130.00000
    6    8 0.975 140.77980
    7   13 0.025 144.32029
    8   13 0.500 160.00000
    9   13 0.975 175.67971
    10  18 0.025 153.38034
    11  18 0.500 172.00000
    12  18 0.975 190.61966
    13  30 0.025 162.20018
    14  30 0.500 172.00000
    15  30 0.975 181.79982

## Vague priors for the nonlinear model parameters

``` r

dp <- list(
  ms0 = 0, ss0 = 0.5,
  mds = 0, sds = 0.5,
  mh1 = log(100), sh1 = 0.7,
  ph0a = 1, ph0b = 1,
  mingamma = 0, maxgamma = 20,
  msd = 0, ssd = 0.2
)
```

We specify the following vague priors for the parameters \$\btheta\$:
log-normal$`(\log(100), 0.7)`$ for $`h_1`$, log-normal$`(0, 0.5)`$ for
$`s_0`$, log-normal$`(0, 0.5)`$ for $`\delta_s`$, Beta$`(1, 1)`$ for
$`p_h`$, and U$`(0, 20)`$ for $`\gamma`$. These were designed to be as
weak as possible while avoiding computational overflow. We also suppose
the measurement error $`\sigma`$ is expected to be low, with a
log-normal(0, 0.2) prior.

We draw a sample from these priors, and convert them to priors for an
individual’s height at ages 0 to 30 years. A function for this is
provided in the `priordata` package,
[`height_prior_sample()`](https://chjackson.github.io/priordata/reference/height_prior_sample.md).

``` r

priorsample_ht_age <- height_prior_sample(n = 10000, priors = dp, age = 0:30)
```

We visualise 20 random draws from the prior trajectory for an
individual, with 50% and 95% credible intervals around the age-specific
values, to check that the prior is vague.

The elicited information at five ages is superimposed, showing that it
is informative in the context of the vague prior.

Show code

``` r

plot_height_vague_priors <- function(priorsample_ht_age){
  brks <- labs <- c(20, 50, 100, 150, 200)

  sla <- priorsample_ht_age |> group_by(age) 
  interval95 <- sla |> median_qi(height)
  interval50 <- sla |> median_qi(height, .width=0.5)

  ggplot(priorsample_ht_age |>
         filter(draw <= 20, height < max(brks), height > min(brks)), 
         aes(x=age, y=height, group=draw)) + 
    geom_ribbon(data=interval95, aes(x=age, ymin=.lower, ymax=.upper), 
                fill="gray90", alpha=0.5, inherit.aes = FALSE) +
    geom_ribbon(data=interval50, aes(x=age, ymin=.lower, ymax=.upper), 
                fill="gray70", alpha=0.5, inherit.aes = FALSE) +
    geom_line(lwd=0.7, col="purple", alpha=0.3) + 
    theme_bw() +
  scale_y_continuous(limits = c(50, 200), oob = scales::squish,
                     breaks = brks, labels = labs) + 
    xlab("Age (years)") + ylab("Height (cm)") +
    geom_pointrange(aes(x=age, y=mean, ymin=lower, ymax=upper),
                    data=height_elic,
                    col="blue", size=0.4, lwd=1, 
                    inherit.aes = FALSE)
}
plot_height_vague_priors(priorsample_ht_age)
```

![](example_normal_files/figure-html/unnamed-chunk-4-1.png)

## Deriving prior data

For each of the five ages in the elicited information, the prior data is
derived given two sources of information about individual height in that
age:

- a sample from the vague prior, `sample_prior`

- the elicited median and 95% credible interval, `elicited`.

This is done using optimisation, inside the function
[`priordata_opt_normal()`](https://chjackson.github.io/priordata/reference/priordata_opt_normal.md).

> Internally, this uses the R function
> [`optim()`](https://rdrr.io/r/stats/optim.html) to search over the
> two-dimensional space of potential prior datasets
> $`\overline{y},\log(se)`$. The search finds the data for which the
> posterior best matches the elicited summaries when combined in a
> Bayesian update with the vague prior.

``` r

pdata_opt <- data.frame(age = numeric(), ybar = numeric(), se = numeric())
for (i in 1:5) {
  agei <- height_elic$age[i]
  elicited <- height_elic_summ |> filter(age == agei)
  sample_prior <- priorsample_ht_age |> filter(age == agei) |> pull(height)
  y_opt <- priordata_opt_normal(sample_prior, elicited)
  pdata_opt <- rbind(pdata_opt, cbind(age = agei, y_opt))
}
pdata_opt
```

      age      ybar       se
    1   2  87.43713 3.214556
    2   8 130.61176 5.594570
    3  13 160.87328 7.800656
    4  18 172.46111 9.170449
    5  30 171.92337 4.968611

## Checking the fit of the prior data

Similarly to the [binomial
example](https://chjackson.github.io/priordata/articles/example_binary.md),
the function
[`post_cdf_normal()`](https://chjackson.github.io/priordata/reference/post_cdf_normal.md)
can be used to evaluate the CDF of a posterior resulting from a
combination of a vague prior with prior data for a normal expectation.

This is used below to construct a plot checking that the prior data
reproduces the elicited median and credible intervals (when combined
with the vague prior).

Show code

``` r

nx <- 100
x <- matrix(nrow=nx, ncol=5) 
cdfs <- matrix(nrow=nx, ncol=5)
for (i in 1:nrow(height_elic)){
    agei <- height_elic$age[i]
    pdatai <- pdata_opt |> filter(age==agei)
    elicited <- height_elic_summ |>  filter(age==agei)
    sample_prior <- priorsample_ht_age |> filter(age==agei) |> pull(height)
    x[,i] <- seq(height_elic$mean[i] - 3*height_elic$sd[i],
                 height_elic$mean[i] + 3*height_elic$sd[i], length=nx)
    cdfs[,i] <- post_cdf_normal(sample_prior, pdatai, x[,i])
}
cdfs <- as.data.frame(cdfs) |> 
    pivot_longer(cols=V1:V5, names_to="age", names_prefix="V", values_to="cdf") |>
    mutate(age = height_elic$age[as.numeric(age)],
           age = ordered(age),
           x = as.numeric(t(x)))
ggplot(cdfs, aes(x=x, y=cdf, group=age, col=age)) + 
  geom_line(lwd=1.2) +
  xlab("Height (cm)") + ylab("CDF for height at age") +
  geom_point(data=height_elic_summ |> mutate(age=ordered(age)), 
             aes(x=quantiles, y=probs, col=age),
             size=3)
```

![](example_normal_files/figure-html/unnamed-chunk-6-1.png)

Note the slightly jagged lines due to Monte Carlo error. Smoother
estimates could be produced with a larger sample from the vague prior.
As explained in the [binomial
example](https://chjackson.github.io/priordata/articles/example_binary.md),
we can also pass `diag=TRUE` to `post_cdf_normal` for a more thorough
check, that is, of the importance sampling procedure used to derive
these posterior CDFs.

## Including the prior data in an analysis of observed data

Once the prior data have been derived, they can be included in an
analysis of observed data, by jointly analysing the prior data and
observed data under the vague prior. Suppose we want to analyse
individual observations of height $`x_m`$ at ages $`t_m`$, from data
points $`m=1,2,\ldots`$ taken from one or more individuals, ignoring
heterogeneity between individuals for the purpose of this illustration.

In a prior data analysis, the individual observations are modelled
jointly with the prior data, under shared parameters \$\btheta\$.

The individual data are modelled here using the nonlinear growth model
with normal error.

\$x_m \sim N(h(t_m; \btheta), \sigma^2)\$

The contribution of the prior data for a normal outcome will look
slightly different depending on whether the elicited quantity is an
*average* or an *individual-level* outcome.

In both cases, $`\overline{y}`$ is modelled as normal with a mean given
by the elicited quantity, and SD of $`se`$. The $`(\overline{y},se)`$
are conceived as the mean (with associated standard error) of a sample
of imagined observations of a quantity of interest, where a larger
sample gives a more confident elicitation, with a lower standard error
$`se`$.

- In the example above, the elicited quantity of interest was an
  *individual-level* outcome, so there is a two-level model for the
  prior data at ages $`a_n: n=1,\ldots,5`$. First

  $`\overline{y}_n \sim N(\alpha_n, se_n)`$,

  where $`\alpha_n`$ is the actual height of an as-yet unobserved
  individual, which follows the model

  \$\alpha_n \sim N(h(a_n, \btheta), \sigma)\$.

- If the quantity of interest was an *average*, this would collapse to a
  one-level model

  \$\overline{y}\_n \sim N(h(a_n, \btheta), se_n)\$

  Note the observational-level error term $`\sigma`$ from the parameters
  does not come into the one-level model.

The $`x_m`$ and $`\overline{y}_n`$ can then be specified in Stan (or
similar) using a model with shared parameters \$\btheta\$.

Preece, MA, and MJ Baines. 1978. “A New Family of Mathematical Models
Describing the Human Growth Curve.” *Annals of Human Biology* 5 (1):
1–24.
