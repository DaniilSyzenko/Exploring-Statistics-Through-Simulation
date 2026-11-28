players <- read.csv("cleaned_players.csv") # clean player data
players$age <- as.numeric((as.Date("2025-01-01") - as.Date(players$date_of_birth))/365.25) # add players age variable

players_n <- nrow(players) # number of players, 698
players_band1 <- players[players$age <= 24,] # players in the first age-band, 353
players_band2 <- players[players$age > 24,] # players in the second age-band, 345
players_w1 <- nrow(players_band1) / players_n # 0.5057...
players_w2 <- nrow(players_band2) / players_n # 0.4942...
players_mean1 <- mean(players_band1$height_in_cm) # 182.6402...
players_mean2 <- mean(players_band2$height_in_cm) # 182.9942...
players_mean0 <- players_w1*players_mean1 + players_w2*players_mean2 # weighted average male height, 182.8151...

band1 <- 374 # 2024 data, HSE weighted bases, 16-24 age-band
band2 <- 595 # 2024 data, HSE weighted bases, 25-34 age-band
n <- band1 + band2 # 969
mean1 <- 177.7 # 2024 data, HSE average male height, 16-24 age-band
mean2 <- 177.6 # 2024 data, HSE average male height, 25-34 age-band
error1 <- 0.66 # 2024 data, HSE standard error for the mean, 16-24 age-band
error2 <- 0.48 # 2024 data, HSE standard error for the mean, 25-34 age-band
deviation1 <- error1 * sqrt(n) # Not provided in the HSE data, 16-24 age-band sd, 20.5449...
deviation2 <- error2 * sqrt(n) # Not provided in the HSE data, 25-34 age-band sd, 14.9418...
w1 <- band1 / n # 0.3859...
w2 <- band2 / n # 0.6140...
mean0 <- w1*mean1 + w2*mean2 # weighted average male height, 177.6385
deviation0 <- sqrt(w1*(deviation1^2 + mean1^2) + w2*(deviation2^2 + mean2^2) - mean0^2) # weighted sd, 17.3206...

num_iters = 10^6 # number of test runs
y_results <- numeric(num_iters) # preassign vector to store each run's result
set.seed(24) # set seed for reproducibility

# loop num_iters times
for (i in 1:num_iters) {
  group1 <- rnorm(players_band1, mean = mean1, sd = deviation1) # simulate football group for age-band 16-24
  group2 <- rnorm(players_band2, mean = mean2, sd = deviation2) # simulate football group for age-band 25-34
  combined <- c(group1, group2) # simulate a football sample
  y_results[i] <- mean(combined) # store the means
}

# original football sample
L <- players_mean0 - 1.96 * (deviation0 / sqrt(n)) # 95% CI LB for football dataset, 181.7246...
U <- players_mean0 + 1.96 * (deviation0 / sqrt(n)) # 95% CI UB for football dataset 183.9057...

extreme_results <- y_results[y_results < L | y_results > U] # record results outside of the 95% CI
p_value <- length(extreme_results) / length(y_results) # 0.9019...
