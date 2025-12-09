# Script: 01_data_download.R
# Description: Downloads daily data for the selected S&P 500 assets from Yahoo Finance.

library(tidyquant)
library(dplyr)

# 1. Define the asset universe (from the paper)
# Note: Tickers must match Yahoo Finance format (e.g., BRK-B instead of BRKA if needed)
tickers <- c("AAPL", "AMZN", "BAC", "CVX", "DIS", "HD", "PFE", 
             "INTC", "JNJ", "JPM", "KO", "MA", "MRK", "XOM", 
             "GOOG", "PG", "T", "UNH", "VZ", "WFC", "WMT", "MSFT")

# Note: Berkshire Hathaway usually requires 'BRK-B' on Yahoo Finance
tickers <- c(tickers, "BRK-B") 

# 2. Define the time window
start_date <- "2008-01-01"
end_date   <- "2021-06-30"

# 3. Download data
cat("Downloading data from Yahoo Finance...\n")
stock_data <- tq_get(tickers, 
                     get  = "stock.prices",
                     from = start_date,
                     to   = end_date)

# 4. Calculate Daily Returns (Simple Returns)
# We pivot to a wide format (Date x Ticker) which is easier for optimization
returns_matrix <- stock_data %>%
  group_by(symbol) %>%
  tq_transmute(select     = adjusted, 
               mutate_fun = periodReturn, 
               period     = "daily", 
               type       = "arithmetic") %>%
  ungroup() %>%
  tidyr::pivot_wider(names_from = symbol, values_from = daily.returns) %>%
  na.omit() # Remove rows with NAs

# 5. Save to CSV
if(!dir.exists("data")) dir.create("data")
write.csv(returns_matrix, "data/returns_matrix.csv", row.names = FALSE)

cat("Data saved to data/returns_matrix.csv\n")