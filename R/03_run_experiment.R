# Script: 03_run_experiment.R
# Description: Runs the Rolling Window Backtest.

source("R/02_models_functions.R")

# 1. Load Data
data <- read.csv("data/returns_matrix.csv")
dates <- as.Date(data$date)
returns_mat <- as.matrix(data[, -1]) # Remove date column for matrix math

# 2. Parameters
window_size <- 500  # Example: 500 days lookback
mu_target <- 0.001
epsilon_val <- 0.01 # Example fixed epsilon (or calculate dynamically)
n_assets <- ncol(returns_mat)
n_days <- nrow(returns_mat)

# Storage for results
results <- data.frame(Date = dates[(window_size+1):n_days],
                      WDRO_Return = NA,
                      SAA_Return = NA,
                      EW_Return = NA)

cat("Starting Rolling Window Loop using MOSEK...\n")

# 3. Rolling Window Loop
for (i in 1:(n_days - window_size)) {
  
  # Define window indices
  idx_start <- i
  idx_end <- i + window_size - 1
  
  # Slice data (In-sample)
  X_is <- returns_mat[idx_start:idx_end, ]
  
  # Estimate Moments
  mu_hat <- colMeans(X_is)
  sigma_hat <- cov(X_is)
  
  # --- Strategy 1: WDRO CVaR ---
  # Note: You might need to adjust epsilon logic as per paper
  res_wdro <- solve_wdro_cvar(mu_hat, sigma_hat, X_is, mu_target, eps = epsilon_val)
  w_wdro <- if(res_wdro$status == "optimal") res_wdro$weights else rep(0, n_assets)
  
  # --- Strategy 2: SAA Mean-Variance ---
  res_saa <- solve_saa_var(mu_hat, sigma_hat, mu_target)
  w_saa <- if(res_saa$status == "optimal") res_saa$weights else rep(0, n_assets)
  
  # --- Strategy 3: Equal Weight ---
  w_ew <- rep(1/n_assets, n_assets)
  
  # --- Calculate Out-of-Sample Return ---
  # Next day's return vector
  r_next <- returns_mat[idx_end + 1, ]
  
  # Store results
  results$WDRO_Return[i] <- sum(w_wdro * r_next)
  results$SAA_Return[i]  <- sum(w_saa * r_next)
  results$EW_Return[i]   <- sum(w_ew * r_next)
  
  if (i %% 50 == 0) cat(sprintf("Processed day %d / %d\n", i, (n_days - window_size)))
}

# 4. Save Results
if(!dir.exists("results")) dir.create("results")
write.csv(results, "results/backtest_results.csv", row.names = FALSE)
cat("Backtest finished. Results saved.\n")