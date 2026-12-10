players <- read.csv("q2/dataCleaning/cleaned_players.csv") # clean player data
players$age <- as.numeric((as.Date("2025-01-01") - as.Date(players$date_of_birth))/365.25) # add players age variable

players_n <- nrow(players[players$age >= 16 & players$age < 35,]) # number of players in both age bands, 679
players_band1 <- players[players$age >= 16 & players$age < 25,] # players in the first age-band, 388
players_band2 <- players[players$age >= 25 & players$age < 35,] # players in the second age-band, 291

players_w1 <- nrow(players_band1) / players_n # 16-24 age ban weighted proportion, 0.5714
players_w2 <- nrow(players_band2) / players_n # 25-34 age band weighted proportion, 0.4286

players_mean1 <- mean(players_band1$height_in_cm) # mean heights for players under 25, 182.5593 cm
players_mean2 <- mean(players_band2$height_in_cm) # mean height for players 25 and older, 182.9656 cm
players_mean0 <- players_w1*players_mean1 + players_w2*players_mean2 # weighted average male height, 182.7334 cm

band1_unweighted <- 199 # 2024 data, HSE unweighted bases, 16-24 age-band
band2_unweighted <- 370 # 2024 data, HSE unweighted bases, 25-34 age-band

band1_weighted <- 374 # 2024 data, HSE weighted bases, 16-24 age-band
band2_weighted <- 595 # 2024 data, HSE weighted bases, 25-34 age-band
n <- band1_weighted + band2_weighted # 969

mean1 <- 177.7 # 2024 data, HSE average male height in cm, 16-24 age-band
mean2 <- 177.6 # 2024 data, HSE average male height in cm, 25-34 age-band
error1 <- 0.66 # 2024 data, HSE standard error for the mean in cm, 16-24 age-band
error2 <- 0.48 # 2024 data, HSE standard error for the mean in cm, 25-34 age-band
deviation1 <- error1 * sqrt(band1_unweighted) # estimated sd, 16-24 age-band sd, 9.3104 cm
deviation2 <- error2 * sqrt(band2_unweighted) # estimated sd, 25-34 age-band sd, 9.2330 cm
w1 <- band1_weighted / n # 16-24 age band weighted proportion, 0.3860
w2 <- band2_weighted / n # 25-34 age ban weighted proportion, 0.6140
mean0 <- players_w1*mean1 + players_w2*mean2 # weighted average male height, 177.6571 cm
deviation0 <- sqrt(players_w1*(deviation1^2 + mean1^2) + players_w2*(deviation2^2 + mean2^2) - mean0^2) # weighted sd, 9.2775 cm

# z-test
se0 <- deviation0 / sqrt(players_n) # standard error of the mean under H0, 0.3560 cm
z_score <- (players_mean0 - mean0) / se0 # observed statistic, 14.2578
p_z <- 2 * pnorm(-abs(z_score)) # two-tailed p-value (avoids rounding to 0), 4.01e-46
ci <- c(players_mean0 - qnorm(0.975) * se0, players_mean0 + qnorm(0.975) * se0) # 95% confidence interval, [182.0356, 183.4312]
reject_z <- abs(z_score) > qnorm(0.975) # reject H0 if the absolute z-score is greater than the critical value, true
cat("z =", round(z_score, 4), "  Analytic p-value:", signif(p_z, 4), "\n")
cat("Confidence Interval: [", round(ci[1], 4), ",", round(ci[2], 4), "]\n")
cat("Reject H0 at 5%:", reject_z, "\n")
# z = 14.2578   Analytic p-value: 4.01e-46 
# Confidence Interval: [ 182.0356 , 183.4312 ]
# Reject H0 at 5%: TRUE 

num_iters = 10^6 # number of test runs
y_results <- numeric(num_iters) # 1,000,000 simulated sample means
set.seed(24) # set seed for reproducibility

# loop num_iters times
for (i in 1:num_iters) {
  group1 <- rnorm(nrow(players_band1), mean = mean1, sd = deviation1) # 388 simulated heights for age-band 16-24
  group2 <- rnorm(nrow(players_band2), mean = mean2, sd = deviation2) # 291 simulated heights for age-band 25-34
  combined <- c(group1, group2) # 679 simulated heights in one football sample
  y_results[i] <- mean(combined) # store this sample's mean height
}

# check for what proportion of values are extreme, assuming the null hypothesis is true
deviation <- abs(mean0 - players_mean0) # difference between population and footballer means, 5.0763 cm
low_extreme <- mean0 - deviation # lower bound, 172.5809 cm
high_extreme <- mean0 + deviation # upper bound, 182.7334 cm
extreme <- (y_results <= low_extreme) | (y_results >= high_extreme)
n_extreme <- sum(extreme) # number of simulated means at least as extreme, 0
p_value <- (1 + n_extreme) / (1 + num_iters) # proportion of simulated means at least as extreme, can't be 0, 9.99e-07
mc_se <- sqrt(p_value * (1-p_value) / num_iters) # Monte Carlo standard error of the simulated p-value, 9.99e-07
cat("Simulated p-value:", p_value, "\n")
cat("Monte Carlo standard error:", mc_se, "\n")
# Simulated p-value: 9.99999e-07 
# Monte Carlo standard error: 9.99999e-07 

png("q2Hist.png", width = 16, height = 6, units = "cm", res = 300, pointsize = 10)
par(mar = c(3.2, 3.6, 0.4, 0.4), mgp = c(2.1, 0.6, 0))
h <- hist(y_results, breaks = 60, plot = FALSE) # create histogram object
bar_colours <- ifelse(h$mids <= low_extreme | h$mids >= high_extreme, "red", "grey") # decide which columns are extreme and assign colour accordingly
plot(h, col = bar_colours, main = "",
     xlab = "Average UK male height in a football team",
     ylab = "Frequency", ylim = c(0, max(h$counts) * 1.1))

# legend for colours
legend("topleft", fill = c("red", "grey"), bty = "n",
       legend = c(paste0("Extreme (Y <= ", round(low_extreme, 2), " or Y >= ", round(high_extreme, 2), ")"), "Not extreme"))

dev.off()

# normal QQ plot of player heights as a check of normality assumption
png("q2QQ.png", width = 600, height = 400)
qqnorm(c(players_band1$height_in_cm, players_band2$height_in_cm),
       main = "Normal QQ plot of footballer heights", ylab = "Height (cm)")
qqline(c(players_band1$height_in_cm, players_band2$height_in_cm), col = "red", lwd = 2)

dev.off()
