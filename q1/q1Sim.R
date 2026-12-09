n <- 22 # number of households
p <- 0.27 # probability of success
expectation <- n * p # expectation = n * p = 22 * 0.27 = 5.94
num_iters <- 10^6 # number of test runs
y_results <- numeric(num_iters) # preassign vector to store each run's result.
set.seed(24) # set seed for reproducibility

obs_freq <- 10

# loop num_iters times
for (i in 1:num_iters) {
    household_rand_nums <- runif(n) # vector of n random numbers from uniform distribution between 0 and 1
    Y <- sum(household_rand_nums < p) # sum number of true values (i.e. those < p)
    # note because the random numbers are uniform they are continuous,
    # and so the chance x < p = x <= p as P(x=p)=0 by the nature of the continuity of the random number.

    # store final result
    y_results[i] <- Y
}

# expected to be close to np = 22 * 0.27 = 5.94
sample_mean <- mean(y_results)

deviation    <- abs(obs_freq - expectation) # 4.06
low_extreme  <- floor(expectation - deviation) # floor(1.88) = 1
high_extreme <- ceiling(expectation + deviation) # ceiling(10) = 10
extreme      <- (0:n <= low_extreme) | (0:n >= high_extreme)

# table containing counts of each value of Y from 0 to n
counts <- table(factor(y_results, levels = 0:n))
print(counts)
p_value <- sum(counts[extreme]) / num_iters # probability that Y is extreme
print(p_value) # 0.057753

# decide which columns are extreme and assign colour accordingly
bar_colours <- ifelse(extreme, "red", "grey")

png("q1Hist.png", width = 16, height = 6, units = "cm", res = 300, pointsize = 10)
par(mar = c(3.2, 3.6, 0.4, 0.4), mgp = c(2.1, 0.6, 0))
hist(y_results, breaks = seq(-0.5, n + 0.5, by = 1), col = bar_colours,
    main = "",
    xlab = expression("Number of Households with a cat, " * italic(Y)),
    ylab = "Frequency (thousands)",
    ylim = c(0, max(counts) * 1.1), yaxt = "n")

y_ticks <- pretty(c(0, max(counts)))
axis(2, at = y_ticks, labels = y_ticks / 1000)

# legend for colours
legend("topright", fill = c("red", "grey"), bty = "n",
    legend = c(as.expression(bquote("Extreme (" * italic(Y) <= .(low_extreme) ~ "or" ~ italic(Y) >= .(high_extreme) * ")")),
               "Not extreme"))

dev.off()