# Script: 04_plot_wealth.R
# Description: Plots Cumulative Wealth from backtest results.

library(ggplot2)
library(tidyr)
library(dplyr)

# 1. Load Results
results <- read.csv("results/backtest_results.csv")
results$Date <- as.Date(results$Date)

# 2. Calculate Cumulative Wealth
# Initial wealth = 1
wealth_df <- results %>%
  mutate(
    WDRO = cumprod(1 + WDRO_Return),
    SAA  = cumprod(1 + SAA_Return),
    EW   = cumprod(1 + EW_Return)
  ) %>%
  select(Date, WDRO, SAA, EW) %>%
  pivot_longer(cols = c("WDRO", "SAA", "EW"), names_to = "Strategy", values_to = "Wealth")

# 3. Plot
p <- ggplot(wealth_df, aes(x = Date, y = Wealth, color = Strategy)) +
  geom_line(size = 1) +
  labs(title = "Cumulative Wealth of Portfolio Strategies",
       subtitle = "Comparison: WDRO vs SAA vs Benchmark",
       y = "Wealth (Initial = 1)",
       x = "Date") +
  theme_minimal() +
  scale_color_manual(values = c("WDRO" = "blue", "SAA" = "red", "EW" = "grey"))

print(p)

# Save plot
ggsave("results/wealth_plot.png", plot = p, width = 10, height = 6)
cat("Plot saved to results/wealth_plot.png\n")