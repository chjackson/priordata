
# Prior data 

This is an alternative way to include priors in Bayesian models.   In an analysis with prior data:

1. Prior probability judgements for some quantity of interest are converted to a synthetic dataset known as **prior data**.

2. The prior data and the observed data are analysed jointly under a prior that excludes the judgements specified in step 1.  Typically this will be a vague prior.

This technique is particularly useful when we cannot easily elicit priors for the model parameters, but we can elicit a prior for some function of those parameters.  For example, in a parametric survival model, where we can obtain a prior for the survival probability, but not the parameters of the model.

# priordata

The `priordata` package includes tools to aid with constructing and using prior data. 

The methods will be explained fully in a paper, to be made available soon as a preprint.


# Functions provided

In a prior data analysis we have two inputs:

(a) elicited information for a quantity of interest (called $\phi$ in the paper) that is a function of the model parameters.   This is provided as a set of quantiles and probabilities (e.g. a median and 95\% credible interval). 

(b) a sample from a prior for $\phi$ which excludes that elicited information.  That is produced by defining a vague prior $p_v()$ for the model parameters (typically vague) and using Monte Carlo simulation to deduce the prior for $\phi$.

The package provides two methods of obtaining the prior data. 

(1) approximating inputs (a) and (b) with Beta or Normal conjugate distributions: `priordata_conjugate_binomial` and `priordata_conjugate_normal`.   These call intermediate functions `beta_mle_fit` and `normal_mle_fit` NAMING to do the approximation.  The conjugate reasoning is simple, and examining the code of the functions see 

(2) using optimisation to find prior data that optimally fits the elicited quantiles. This uses MCMC to deduce the true posterior given the prior $p_v()$ and a proposed $y$, and chooses $y$ to minimises the loss between the posterior and the elicited information.

    * Where the quantity $\phi$ is a probability, so the prior data is Binomial, the function `binomial_opt_greedy`.  This is a 2D optimisation over a discrete space of counts and denominators defining $y$. 
	
	* Where $\phi$ is an expectation, so the prior data is a mean and standard error, an example script is provided that does a 2D Bayesian optimisation over this mean and standard error, using the `mlrMBO` package.

For the optimisation methods, the user should either 

* supply a function `model_fn` that takes the prior data $y$ and produces a sample from the exact posterior given $y$, or 

* use a mixture of normals to approximate to the prior for $\phi$ implied by $p_v()$.  The package then provides Stan-based code to deduce the posterior given by this mixture prior and the prior data $y$.   This is intended for use if `model_fn` would be too expensive to evaluate.

The package also provides functions for the Preece-Baines height model, that are used as an example here and in the paper.
