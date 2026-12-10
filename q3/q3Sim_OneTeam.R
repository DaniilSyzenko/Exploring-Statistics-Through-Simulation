players <- read.csv("q3/cleaned_players.csv") # clean player data
players$age <- as.numeric((as.Date("2025-01-01") - as.Date(players$date_of_birth))/365.25) # add players age variable
players <- players[players$current_club_name == "Arsenal FC", ] # keep one team only

players_n <- nrow(players[players$age >= 16 & players$age < 35,]) # number of players in both age bands
players_band1 <- players[players$age >= 16 & players$age < 25,] # players in the first age-band
players_band2 <- players[players$age >= 25 & players$age < 35,] # players in the second age-band

players_w1 <- nrow(players_band1) / players_n # 16-24 age ban weighted proportion
players_w2 <- nrow(players_band2) / players_n # 25-34 age band weighted proportion

players_mean1 <- mean(players_band1$height_in_cm) # mean heights for players under 25
players_mean2 <- mean(players_band2$height_in_cm) # mean height for players 25 and older
players_mean0 <- players_w1*players_mean1 + players_w2*players_mean2 # weighted average male height

band1_unweighted <- 199 # 2024 data, HSE unweighted bases, 16-24 age-band
band2_unweighted <- 370 # 2024 data, HSE unweighted bases, 25-34 age-band

band1_weighted <- 374 # 2024 data, HSE weighted bases, 16-24 age-band
band2_weighted <- 595 # 2024 data, HSE weighted bases, 25-34 age-band
n <- band1_weighted + band2_weighted 

mean1 <- 177.7 # 2024 data, HSE average male height in cm, 16-24 age-band
mean2 <- 177.6 # 2024 data, HSE average male height in cm, 25-34 age-band
error1 <- 0.66 # 2024 data, HSE standard error for the mean in cm, 16-24 age-band
error2 <- 0.48 # 2024 data, HSE standard error for the mean in cm, 25-34 age-band
deviation1 <- error1 * sqrt(band1_unweighted) # estimated sd, 16-24 age-band sd
deviation2 <- error2 * sqrt(band2_unweighted) # estimated sd, 25-34 age-band sd
w1 <- band1_weighted / n # 16-24 age band weighted proportion
w2 <- band2_weighted / n # 25-34 age ban weighted proportion
mean0 <- players_w1*mean1 + players_w2*mean2 # weighted average male height
deviation0 <- sqrt(players_w1*(deviation1^2 + mean1^2) + players_w2*(deviation2^2 + mean2^2) - mean0^2) # weighted sd

# z-test
se0 <- deviation0 / sqrt(players_n) # standard error of the mean under H0
z_score <- (players_mean0 - mean0) / se0 # observed statistic
p_z <- 2 * pnorm(-abs(z_score)) # two-tailed p-value (avoids rounding to 0)
ci <- c(players_mean0 - qnorm(0.975) * se0, players_mean0 + qnorm(0.975) * se0) # 95% confidence interval
reject_z <- abs(z_score) > qnorm(0.975) # reject H0 if the absolute z-score is greater than the critical value
cat("z =", round(z_score, 4), "  Analytic p-value:", signif(p_z, 4), "\n")
cat("Confidence Interval: [", round(ci[1], 4), ",", round(ci[2], 4), "]\n")
cat("Reject H0 at 5%:", reject_z, "\n")
# z = 1.8921   Analytic p-value: 0.05847 
# Confidence Interval: [ 177.4931 , 188.0069 ]
# Reject H0 at 5%: FALSE 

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
deviation <- abs(mean0 - players_mean0) # difference between population and footballer means, 5.0948 cm
low_extreme <- mean0 - deviation # lower bound
high_extreme <- mean0 + deviation # upper bound
extreme <- (y_results <= low_extreme) | (y_results >= high_extreme)
n_extreme <- sum(extreme) # number of simulated means at least as extreme
p_value <- (1 + n_extreme) / (1 + num_iters) # proportion of simulated means at least as extreme, can't be 0
mc_se <- sqrt(p_value * (1-p_value) / num_iters) # Monte Carlo standard error of the simulated p-value
cat("Simulated p-value:", p_value, "\n")
cat("Monte Carlo standard error:", mc_se, "\n")
# Simulated p-value: 0.05866394 
# Monte Carlo standard error: 0.0002349946 


png("q3Hist_OneTeam.png", width = 16, height = 6, units = "cm", res = 300, pointsize = 10)
par(mar = c(3.2, 3.6, 0.4, 0.4), mgp = c(2.1, 0.6, 0))
h <- hist(y_results, breaks = 60, plot = FALSE) # create histogram object
bar_colours <- ifelse(h$mids <= low_extreme | h$mids >= high_extreme, "red", "grey") # decide which columns are extreme and assign colour accordingly
plot(h, col = bar_colours,
     main = "",
     xlab = "Mean height of a squad under H0 (cm)",
     ylab = "Frequency", ylim = c(0, max(h$counts) * 1.1))

# normal distribution N(mean0, se0^2), scaled from density to counts to match the histogram
x_grid <- seq(min(h$breaks), max(h$breaks), length.out = 500) # points across the histogram
bin_width <- h$breaks[2] - h$breaks[1] # width of each histogram bar
lines(x_grid, dnorm(x_grid, mean = mean0, sd = se0) * num_iters * bin_width, lwd = 2)

# observed mean height of the team
abline(v = players_mean0, col = "darkgreen", lwd = 2)

# legend for colours and lines
legend("topleft", bty = "n", cex = 0.9,
       fill = c("red", "grey", NA, NA), border = c("black", "black", NA, NA),
       lty = c(NA, NA, 1, 1), lwd = c(NA, NA, 2, 2), col = c(NA, NA, "black", "darkgreen"),
       legend = c(
          as.expression(bquote("Extreme (" * italic(Y) <= .(round(low_extreme, 2)) ~ "or" ~ italic(Y) >= .(round(high_extreme, 2)) * ")")),
          "Not extreme",
          paste0("Normal distribution, SD = ", round(se0, 2), " cm"),
          paste0("Observed mean = ", round(players_mean0, 2), " cm")
        )
      )

dev.off()