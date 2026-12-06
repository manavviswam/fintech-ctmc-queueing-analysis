# ==============================================================================
# COURSE: 221TMT100 - PROBABILITY AND STOCHASTIC PROCESSES (M.Tech FE - KTU)
# PROJECT: Stochastic Modeling of Digital Payment Gateway Traffic:
#          Poisson Arrivals, CTMC Server Load & M/M/1 Queueing Analysis
# (100% Base R - Zero External Package Dependencies)
# ==============================================================================

# 0. Setup & Data Load ---------------------------------------------------------
base_dir <- if (dir.exists("fintech-ctmc-queueing-analysis")) "fintech-ctmc-queueing-analysis" else "."
dir.create(file.path(base_dir, "results"), showWarnings = FALSE, recursive = TRUE)
dir.create(file.path(base_dir, "figures"), showWarnings = FALSE, recursive = TRUE)

df <- read.csv(file.path(base_dir, "data", "payment_gateway_traffic.csv"))
df <- df[order(df$Time), ]

# Feature Engineering
df$InterArrival_Sec <- c(NA, diff(df$Time))
df$Hour <- floor(df$Time / 3600)
df$Period <- ifelse(df$Hour >= 8 & df$Hour <= 20, "Peak_Hours", "Off_Peak_Hours")
df$Tx_Type <- ifelse(pmax(df$Amount >= 100, df$Class == 1) == 1, "High_Value_or_Flagged", "Standard_Retail")

clean_ia <- df[!is.na(df$InterArrival_Sec) & df$InterArrival_Sec > 0, ]

# ==============================================================================
# MODULE 1: Conditional Distributions, Correlation & Central Limit Theorem (CLT)
# ==============================================================================
cat("\n--- MODULE 1: CONDITIONAL EXPECTATION, CORRELATION & CLT ---\n")

periods <- unique(df$Period)
cond_list <- lapply(periods, function(p) {
  sub <- df[df$Period == p, ]
  data.frame(
    Period = p,
    Total_Transactions = nrow(sub),
    Mean_Amount_E_X = round(mean(sub$Amount), 2),
    SD_Amount = round(sd(sub$Amount), 2),
    Median_Amount = round(median(sub$Amount), 2),
    Prob_High_Value = round(mean(sub$Tx_Type == "High_Value_or_Flagged"), 4),
    Mean_InterArrival_Sec = round(mean(sub$InterArrival_Sec, na.rm = TRUE), 3)
  )
})
cond_stats <- do.call(rbind, cond_list)
print(cond_stats)
write.csv(cond_stats, file.path(base_dir, "results", "01_conditional_stats.csv"), row.names = FALSE)

cor_val <- cor(clean_ia$InterArrival_Sec, clean_ia$Amount)
cat(sprintf("Pearson Correlation (InterArrival vs Amount): r = %.4f\n", cor_val))

# CLT Check on Hourly Transaction Volumes
hourly_counts <- as.numeric(table(df$Hour))
png(file.path(base_dir, "figures", "fig1_clt_hourly_arrivals.png"), width = 900, height = 560, res = 120)
hist(hourly_counts, probability = TRUE, breaks = 7, col = "#2C3E50", border = "white",
     main = "Module 1 (CLT): Distribution of Hourly Transaction Arrivals",
     xlab = "Transactions per Hour", ylab = "Density")
x_grid <- seq(min(hourly_counts) - 500, max(hourly_counts) + 500, length.out = 200)
lines(x_grid, dnorm(x_grid, mean = mean(hourly_counts), sd = sd(hourly_counts)), col = "#E74C3C", lwd = 3)
legend("topright", legend = c("Empirical Hourly Volume", "Normal Density (CLT)"),
       fill = c("#2C3E50", NA), border = c("white", NA), lty = c(NA, 1), lwd = c(NA, 3), col = c(NA, "#E74C3C"), bty = "n")
dev.off()

# ==============================================================================
# MODULE 3: Poisson Process, Exponential Inter-Arrivals & Thinning
# ==============================================================================
cat("\n--- MODULE 3: POISSON ARRIVALS & THINNING ---\n")

total_duration_sec <- max(df$Time) - min(df$Time)
lambda_total <- nrow(df) / total_duration_sec

p_high <- mean(df$Tx_Type == "High_Value_or_Flagged")
p_std  <- 1 - p_high

lambda_std  <- lambda_total * p_std
lambda_high <- lambda_total * p_high

poisson_summary <- data.frame(
  Stream = c("Total Gateway Traffic N(t)", "Thinned Stream 1: Standard Retail N1(t)", "Thinned Stream 2: High-Value/Flagged N2(t)"),
  Thinning_Prob_p = round(c(1.0, p_std, p_high), 4),
  Arrival_Rate_Per_Sec = round(c(lambda_total, lambda_std, lambda_high), 4),
  Arrival_Rate_Per_Min = round(c(lambda_total, lambda_std, lambda_high) * 60, 2),
  Mean_InterArrival_Sec = round(1 / c(lambda_total, lambda_std, lambda_high), 3)
)
print(poisson_summary)
write.csv(poisson_summary, file.path(base_dir, "results", "02_poisson_thinning.csv"), row.names = FALSE)

# Figure 2: Exponential Inter-Arrival Fit
ia_sub <- clean_ia$InterArrival_Sec[clean_ia$InterArrival_Sec <= 15]
rate_est <- 1 / mean(clean_ia$InterArrival_Sec)
png(file.path(base_dir, "figures", "fig2_exponential_interarrival.png"), width = 900, height = 560, res = 120)
hist(ia_sub, probability = TRUE, breaks = 25, col = "#2980B9", border = "white",
     main = "Module 3: Exponential Inter-Arrival Time Fit",
     xlab = "Inter-Arrival Time (Seconds)", ylab = "Probability Density")
t_grid <- seq(0, 15, length.out = 200)
lines(t_grid, dexp(t_grid, rate = rate_est), col = "#C0392B", lwd = 3)
legend("topright", legend = c("Empirical Inter-Arrivals", sprintf("Theoretical Exp(lambda = %.3f)", rate_est)),
       fill = c("#2980B9", NA), border = c("white", NA), lty = c(NA, 1), lwd = c(NA, 3), col = c(NA, "#C0392B"), bty = "n")
dev.off()

# Figure 3: Thinned Poisson Counting Processes
mins <- df$Time / 60
cum_tot <- seq_len(nrow(df))
cum_std <- cumsum(df$Tx_Type == "Standard_Retail")
cum_hi  <- cumsum(df$Tx_Type == "High_Value_or_Flagged")

png(file.path(base_dir, "figures", "fig3_poisson_thinning.png"), width = 900, height = 560, res = 120)
plot(mins, cum_tot, type = "l", col = "#2C3E50", lwd = 2.5,
     main = "Module 3: Poisson Process Thinning Over Time N(t) = N1(t) + N2(t)",
     xlab = "Elapsed Time (Minutes)", ylab = "Cumulative Transactions")
lines(mins, cum_std, col = "#27AE60", lwd = 2.5)
lines(mins, cum_hi,  col = "#E67E22", lwd = 2.5)
legend("topleft", legend = c("Total Arrivals N(t)", "Standard Retail N1(t)", "High-Value/Flagged N2(t)"),
       col = c("#2C3E50", "#27AE60", "#E67E22"), lwd = 2.5, bty = "n")
dev.off()

# ==============================================================================
# MODULE 4A: Continuous-Time Markov Chain (CTMC) Server Load States
# ==============================================================================
cat("\n--- MODULE 4A: CTMC GENERATOR MATRIX & STEADY-STATE DISTRIBUTION ---\n")

min_bins <- floor(df$Time / 60)
arrivals_per_min <- as.numeric(table(min_bins))

# State 1: Low (< 30 tx/min), State 2: Moderate (30 - 55 tx/min), State 3: Congested (> 55 tx/min)
states <- ifelse(arrivals_per_min < 30, 1, ifelse(arrivals_per_min <= 55, 2, 3))

rle_st <- rle(states)
mean_holding <- tapply(rle_st$lengths, rle_st$values, mean)
v <- 1 / as.numeric(mean_holding)

trans_counts <- matrix(0, nrow = 3, ncol = 3)
seq_st <- rle_st$values
for (k in seq_len(length(seq_st) - 1)) {
  trans_counts[seq_st[k], seq_st[k + 1]] <- trans_counts[seq_st[k], seq_st[k + 1]] + 1
}
P_embedded <- prop.table(trans_counts, margin = 1)

Q <- matrix(0, nrow = 3, ncol = 3)
for (i in 1:3) {
  for (j in 1:3) {
    Q[i, j] <- if (i == j) -v[i] else v[i] * P_embedded[i, j]
  }
}
rownames(Q) <- colnames(Q) <- c("State1_Low", "State2_Moderate", "State3_Congested")
cat("Generator Matrix Q (transitions per minute):\n")
print(round(Q, 4))

# Solve Flow Balance Equations: pi * Q = 0, sum(pi) = 1
A_mat <- rbind(t(Q)[1:2, ], c(1, 1, 1))
pi_steady <- solve(A_mat, c(0, 0, 1))

ctmc_results <- data.frame(
  Server_State = c("State 1: Low (<30 tx/min)", "State 2: Moderate (30-55 tx/min)", "State 3: Congested (>55 tx/min)"),
  Exit_Rate_v_per_min = round(v, 4),
  Mean_Holding_Min = round(as.numeric(mean_holding), 2),
  Steady_State_Prob_pi = round(pi_steady, 4),
  Long_Run_Minutes_Per_Hour = round(pi_steady * 60, 2)
)
print(ctmc_results)
write.csv(ctmc_results, file.path(base_dir, "results", "03_ctmc_generator_steady_state.csv"), row.names = FALSE)

# Figure 4: CTMC Steady-State Occupancy
png(file.path(base_dir, "figures", "fig4_ctmc_steady_state.png"), width = 900, height = 560, res = 120)
bp <- barplot(ctmc_results$Steady_State_Prob_pi, names.arg = c("Low Load", "Moderate Load", "Congested"),
              col = c("#27AE60", "#F39C12", "#C0392B"), ylim = c(0, max(pi_steady) * 1.22),
              main = "Module 4: CTMC Long-Run Steady-State Server Load Distribution",
              ylab = "Stationary Probability (pi)")
text(bp, ctmc_results$Steady_State_Prob_pi, labels = paste0(round(ctmc_results$Steady_State_Prob_pi * 100, 1), "%"), pos = 3, font = 2)
dev.off()

# ==============================================================================
# MODULE 4B: M/M/1 Queueing System Analysis (Peak vs Off-Peak)
# ==============================================================================
cat("\n--- MODULE 4B: M/M/1 QUEUEING PERFORMANCE METRICS ---\n")

mu <- 1.60  # Server capacity: 1.60 tx/sec (~625 ms verification speed)
mm1_list <- lapply(periods, function(p) {
  sub <- df[df$Period == p, ]
  dur <- max(sub$Time) - min(sub$Time)
  lam <- nrow(sub) / dur
  rho <- lam / mu
  data.frame(
    Period = p,
    Tx_Count = nrow(sub),
    Lambda_per_sec = round(lam, 4),
    Service_Rate_mu = mu,
    Utilization_rho = round(rho, 4),
    Prob_Idle_P0 = round(1 - rho, 4),
    Mean_System_Size_L = round(rho / (1 - rho), 3),
    Mean_Queue_Length_Lq = round((rho^2) / (1 - rho), 3),
    Mean_Wait_System_W_ms = round((1 / (mu - lam)) * 1000, 2),
    Mean_Wait_Queue_Wq_ms = round((rho / (mu - lam)) * 1000, 2)
  )
})
mm1_metrics <- do.call(rbind, mm1_list)
print(mm1_metrics)
write.csv(mm1_metrics, file.path(base_dir, "results", "04_mm1_queue_metrics.csv"), row.names = FALSE)

# Figure 5: M/M/1 Queueing Delay Curve
rho_grid <- seq(0.05, 0.92, by = 0.01)
wq_curve <- (rho_grid / (mu * (1 - rho_grid))) * 1000

png(file.path(base_dir, "figures", "fig5_mm1_queue_delay.png"), width = 900, height = 560, res = 120)
plot(rho_grid, wq_curve, type = "l", col = "#2C3E50", lwd = 2.5,
     main = "Module 4: M/M/1 Queueing Delay Curve & Operating Regimes",
     xlab = "Server Utilization Intensity (rho = lambda / mu)",
     ylab = "Expected Queue Waiting Time Wq (milliseconds)")
points(mm1_metrics$Utilization_rho, mm1_metrics$Mean_Wait_Queue_Wq_ms,
       col = c("#27AE60", "#E74C3C"), pch = 19, cex = 1.8)
text(mm1_metrics$Utilization_rho, mm1_metrics$Mean_Wait_Queue_Wq_ms,
     labels = sprintf("%s (rho=%.2f, Wq=%.0f ms)", mm1_metrics$Period, mm1_metrics$Utilization_rho, mm1_metrics$Mean_Wait_Queue_Wq_ms),
     pos = 3, font = 2, cex = 0.85)
dev.off()

cat("\nALL MODULES EXECUTED SUCCESSFULLY! Check 'results/' and 'figures/' folders.\n")