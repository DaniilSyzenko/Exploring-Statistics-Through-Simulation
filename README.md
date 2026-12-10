# Exploring-Statistics-Through-Simulation

This repository contains all code required to get the results used within our lab report.

## How to run code

Open a terminal in the root folder of this repository. You also will need R installed on your computer, with Rscript working in the terminal. Check this with `Rscript --version`.


### Question 1

Run the command `Rscript q1/q1Sim.R`. This prints a table containing occurrence counts for different values of our simulated samples of `Y ~ Bin(22, 0.27)`. It also saves a histogram, `q1Hist.png`, in the `q1` folder.

### Question 2

Run the command `Rscript q2/q2Sim.R`. This reads the cleaned data from `q2/dataCleaning/cleaned_players.csv`. It then prints the z-score, analytic p-value, confidence interval, and whether we reject H0 at a 5% significance level. Finally, it gives the simulated p-value and the Monte Carlo standard error of this. It also saves a histogram of the simulated means, `q2Hist.png`, and a normal QQ plot of the player heights, `q2QQ.png`, in the `q2` folder.

### Question 3

### Question 4

Run the command `Rscript q4/ks_test.R`. This reads the cleaned data from `q4/cleaned_players.csv` and selects the goalkeepers and defenders. It then prints the observed two-sample Kolmogorov-Smirnov statistic `D_obs`, the number of simulated statistics at least as large as `D_obs`, and the simulated p-value with its Monte Carlo SE. It runs 10^6 permutations of the pooled heights, and hence may take several minutes to execute