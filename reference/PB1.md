# Preece-Baines nonlinear growth model for human height

Preece-Baines nonlinear growth model for human height

## Usage

``` r
PB1(age, h0, h1, s0, s1, gamma)
```

## Arguments

- age:

  Vector of ages

- h0:

  `h0` parameter, height at age `gamma`.

- h1:

  `h1` parameter, asymptotic fully-grown height.

- s0:

  `s0` rate parameter (no simple interpretation).

- s1:

  `s1` rate parameter (no simple interpretation).

- gamma:

  "pivotal" age (no simple interpretation, but generally close to age of
  fastest growth).

## Value

Expected height at each age (vector), defined as

\$\$h(t) = h_1 - \frac{2(h_1 - h_0)}{\exp\\s_0(t - \gamma)\\ +
\exp\\s_1(t - \gamma)\\}\$\$
