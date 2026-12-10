players <- read.csv("q4/cleaned_players.csv")
set.seed(1)

gk <- players$height_in_cm[players$position == "Goalkeeper"]
def <- players$height_in_cm[players$position == "Defender"]
pooled <- c(gk, def)

m <- length(gk)
n <- length(def)
get_D <- function(group1, group2) {
  F1 <- ecdf(group1)
  F2 <- ecdf(group2)
  x_values <- sort(unique(c(group1, group2)))
  max(abs(F1(x_values) - F2(x_values)))
}

D_obs <- get_D(gk, def)
cat("D_obs =", D_obs, "\n")

M <- 1e6
D_sim <- numeric(M)
for (k in 1:M) {
  shuffled <- sample(pooled)
  fake_gk  <- shuffled[1:m]
  fake_def <- shuffled[(m + 1):(m + n)]
  D_sim[k] <- get_D(fake_gk, fake_def)
}

gt_obs <- sum(D_sim >= D_obs)
p <- (1+gt_obs) / (M+1)
se <- sqrt(p*(1-p)/M)

cat("gt_obs =", gt_obs, "\n")
cat("p =", p, "\n")
cat("se =", se, "\n")