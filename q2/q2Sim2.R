players <- read.csv("dataCleaning/cleaned_players.csv") # clean player data
players$age <- as.numeric((as.Date("2025-01-01") - as.Date(players$date_of_birth))/365.25) # add players age variable

players_n <- nrow(players) # number of players, 698
players_band1 <- players[players$age < 25,] # players in the first age-band, 396
players_band2 <- players[players$age >= 25,] # players in the second age-band, 302

players_w1 <- nrow(players_band1) / players_n # 0.5673352...
players_w2 <- nrow(players_band2) / players_n # 0.4326648...

players_mean1 <- mean(players_band1$height_in_cm) # mean height for players under 25, 182.5783 cm
players_mean2 <- mean(players_band2$height_in_cm) # mean height for players 25 and older, 183.1258 cm

players_mean0 <- players_w1*players_mean1 + players_w2*players_mean2 # weighted average male height, 182.8152 cm

band1_unweighted <- 199 # 2024 data, HSE unweighted bases, 16-24 age-band
band2_unweighted <- 370 # 2024 data, HSE unweighted bases, 25-34 age-band

band1_weighted <- 374 # 2024 data, HSE weighted bases, 16-24 age-band
band2_weighted <- 595 # 2024 data, HSE weighted bases, 25-34 age-band
n <- band1_weighted + band2_weighted # 969

mean1 <- 177.7 # 2024 data, HSE average male height, 16-24 age-band
mean2 <- 177.6 # 2024 data, HSE average male height, 25-34 age-band
error1 <- 0.66 # 2024 data, HSE standard error for the mean, 16-24 age-band
error2 <- 0.48 # 2024 data, HSE standard error for the mean, 25-34 age-band
deviation1 <- error1 * sqrt(band1_unweighted) # estimated sd, 16-24 age-band, 9.310446 cm
deviation2 <- error2 * sqrt(band2_unweighted) # estimated sd, 25-34 age-band, 9.232984 cm
w1 <- band1_weighted / n # 16-24 weighted proportion, 0.3859649
w2 <- band2_weighted / n # 25-34 weighted proportion, 0.6140351
mean0 <- w1*mean1 + w2*mean2 # weighted average male height, 177.6386 cm
deviation0 <- sqrt(w1*(deviation1^2 + mean1^2) + w2*(deviation2^2 + mean2^2) - mean0^2) # weighted sd, 9.263086 cm

num_iters = 10^6 # number of test runs
y_results <- numeric(num_iters) # 1,000,000 simulated sample means
set.seed(24) # set seed for reproducibility

# loop num_iters times
for (i in 1:num_iters) {
  group1 <- rnorm(nrow(players_band1), mean = mean1, sd = deviation1) # 396 simulated heights, age-band 16-24
  group2 <- rnorm(nrow(players_band2), mean = mean2, sd = deviation2) # 302 simulated heights, age-band 25-34
  combined <- c(group1, group2) # 698 simulated heights in one football sample
  y_results[i] <- mean(combined) # store this sample's mean height
}

# check for what proportion of values are extreme (i.e. outside of the 95% CI for the original football sample)
deviation <- abs(mean0 - players_mean0) # difference between population and footballer means, 5.1766 cm
low_extreme <- mean0 - deviation # lower bound, 172.4620 cm
high_extreme <- mean0 + deviation # upper bound, 182.8152 cm
extreme <- (y_results <= low_extreme) | (y_results >= high_extreme)
p_value <- mean(extreme)
print(p_value) # proportion of simulated means outside the bounds, 0

