# Script: 02_models_functions.R
# Description: Defines the optimization models using CVXR.

library(CVXR)

# --- Helper: Solver Check ---
# Ensures MOSEK is used.
check_solver <- function() {
  if (!"MOSEK" %in% installed_solvers()) {
    stop("MOSEK solver not found. Please install Rmosek and a valid license.")
  }
}

# --- Model 1: WDRO-CVaR (The core contribution) ---
solve_wdro_cvar <- function(mu_hat, sigma_hat, returns_data, mu_target, eps, alpha=0.05) {
  check_solver()
  
  n <- nrow(returns_data)
  m <- ncol(returns_data)
  
  # Variables
  w <- Variable(m)
  tau <- Variable(1)
  lambda <- Variable(1, nonneg = TRUE)
  s <- Variable(n)
  
  # Constants for CVaR
  a1 <- -1.0 / alpha
  b1 <- 1.0 - (1.0 / alpha)
  a2 <- 0.0
  b2 <- 1.0
  
  # Objective (1-WDRO formulation for simplicity, can be adapted for p=2)
  # Mimics Eq (10) in the paper draft
  obj <- lambda * eps + (1/n) * sum(s)
  
  # Constraints
  constraints <- list(
    sum(w) == 1,
    w >= 0,
    # Robust Return Constraint
    t(mu_hat) %*% w - eps * norm2(w) >= mu_target,
    # Epigraph constraints
    (returns_data %*% w) * a1 + b1 * tau <= s,
    (returns_data %*% w) * a2 + b2 * tau <= s,
    # Dual norm constraints
    abs(a1) * norm2(w) <= lambda,
    abs(a2) * norm2(w) <= lambda
  )
  
  prob <- Problem(Minimize(obj), constraints)
  result <- solve(prob, solver = "MOSEK")
  
  return(list(weights = result$getValue(w), status = result$status))
}

# --- Model 2: SAA Mean-Variance (Benchmark) ---
solve_saa_var <- function(mu_hat, sigma_hat, mu_target) {
  check_solver()
  m <- length(mu_hat)
  w <- Variable(m)
  
  obj <- Minimize(quad_form(w, sigma_hat))
  
  constraints <- list(
    sum(w) == 1,
    w >= 0,
    t(mu_hat) %*% w >= mu_target
  )
  
  prob <- Problem(obj, constraints)
  result <- solve(prob, solver = "MOSEK")
  
  return(list(weights = result$getValue(w), status = result$status))
}

# --- Model 3: Equal Weight (Benchmark) ---
solve_ew <- function(m) {
  w <- rep(1/m, m)
  return(list(weights = w, status = "optimal"))
}

# You can add solve_min_var, solve_max_sr here following the same pattern.