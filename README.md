# From SAA to Distributionally Robust Portfolio Optimization in R

This repository contains the source code and data replication scripts for the paper:

**"From SAA to Distributionally Robust Portfolio Optimization in R: Markowitz and CVaR in practice"**  

## Overview

This project provides a complete, reproducible pipeline in **R** to implement **Wasserstein Distributionally Robust Optimization (WDRO)** models for portfolio selection. It specifically implements the Second-Order Cone Programming (SOCP) reformulations for:

- **WDRO Mean-CVaR**
- **WDRO Mean-Variance (Markowitz)**

We compare these robust strategies against standard Sample Average Approximation (SAA) and classic industry benchmarks (MinVar, MaxSharpe, EqualWeight) using real market data from the S&P 500 (2008–2021).

The implementation leverages:

- **`CVXR`**: For disciplined convex optimization modeling.  
- **`MOSEK`**: High-performance conic solver (essential for solving SOCPs efficiently).  
- **`tidyquant`**: For financial data acquisition and processing.

## Repository Structure

- `README.md`: This file.  
- `data/`: Directory where downloaded and processed data will be stored.  
- `results/`: Directory where experiment results and plots will be saved.  
- `R/`: Contains all R scripts:
  - `01_data_download.R`: Downloads historical prices for 23 S&P 500 assets from Yahoo Finance.
  - `02_models_functions.R`: Defines the optimization functions (WDRO-CVaR, SAA, benchmarks) using `CVXR`.
  - `03_run_experiment.R`: Executes the rolling-window backtest experiment.
  - `04_plot_wealth.R`: Generates the cumulative wealth comparison plot.

## Prerequisites and Installation

To reproduce the results, you need a working R environment with specific packages and the MOSEK solver installed.

### R Packages

Run the following command in R to install the necessary dependencies:

```r
install.packages(c("CVXR", "Rmosek", "tidyquant", "tidyverse", "ggplot2"))
```

### MOSEK Solver Requirement (Crucial)

This project uses SOCP (Second-Order Cone Programming) formulations. While `CVXR` supports open-source solvers (like ECOS or SCS), we strongly recommend and use **MOSEK** for its stability and speed in rolling-window backtests.

To use MOSEK:

1. **Install the MOSEK Optimization Suite**  
   Download the installer for your operating system from the MOSEK website:  
   `https://www.mosek.com/downloads/`

2. **Obtain a License**
   - **Academic Use**: MOSEK provides a free Personal Academic License for research and teaching. You can request it at:  
     `https://www.mosek.com/products/academic-licenses/`
   - **Commercial Use**: A paid license is required.

3. **Install the License File**  
   Place the `mosek.lic` file in the default directory:

   - **Windows**: `C:\Users\YourUser\mosek\mosek.lic`  
   - **Linux/Mac**: `/home/YourUser/mosek/mosek.lic`

4. **Verify R Link**  
   The R package **`Rmosek`** acts as the interface. If installed correctly, `CVXR` will automatically detect MOSEK as an available solver.

## Usage Instructions

Follow these steps to replicate the full study:

### Step 1: Download Data

Execute the first script to download daily adjusted prices from Yahoo Finance for the assets specified in the paper.

```r
source("R/01_data_download.R")
```

**Output:** creates `data/returns_matrix.csv`.

### Step 2: Run the Rolling-Window Experiment

This script loads the data, defines the WDRO and benchmark models, and runs the backtest loop.  
*Note*: This process solves hundreds of optimization problems and may take several minutes depending on your hardware.

```r
source("R/03_run_experiment.R")
```

**Output:** generates `results/backtest_results.csv`.

### Step 3: Visualize Results

Generate the cumulative wealth plot comparing WDRO strategies against SAA and benchmarks.

```r
source("R/04_plot_wealth.R")
```

**Output:** saves the figure to `results/wealth_plot.png`.

## License

This project is open-source and available for academic and educational purposes.
