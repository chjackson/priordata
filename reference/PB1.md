# Preece-Baines nonlinear growth model for human height

Model 1 of Preece and Baines (1978) for expected height as a function of
age. All arguments are vectorised, with the usual R recycling rules, so
this can be evaluated at one age for a vector of parameter values, or at
a vector of ages for one set of parameter values.

## Usage

``` r
PB1(age, h0, h1, s0, s1, gamma)
```

## Arguments

- age:

  Vector of ages, \\t\\ in the formula below.

- h0:

  Height at age `gamma`.

- h1:

  Asymptotic fully-grown height.

- s0:

  Rate parameter related to growth in early childhood (no simple
  interpretation).

- s1:

  Rate parameter related to growth in adolescence (no simple
  interpretation).

- gamma:

  "Pivotal" age (no simple interpretation, but generally close to the
  age of fastest growth).

## Value

Expected height at each age (vector), defined as

\$\$h(t) = h_1 - \frac{2(h_1 - h_0)}{\exp\\s_0(t - \gamma)\\ +
\exp\\s_1(t - \gamma)\\}\$\$

## References

Preece, M. A. and Baines, M. J. (1978). A new family of mathematical
models describing the human growth curve. Annals of Human Biology, 5(1),
1-24.
