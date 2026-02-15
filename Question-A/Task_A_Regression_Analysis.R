rm(list = ls())
required_pkgs <- c(
  "ggplot2", "corrplot", "gridExtra", "car",
  "lmtest", "moments", "caret", "dplyr"
)
missing_pkgs <- required_pkgs[
  !sapply(required_pkgs, requireNamespace, quietly = TRUE)
]
if (length(missing_pkgs) > 0) {
  install.packages(missing_pkgs, dependencies = TRUE)
}
sapply(required_pkgs, library, character.only = TRUE)


script_dir <- tryCatch(
  dirname(rstudioapi::getSourceEditorContext()$path),
  error = function(e) "."
)
if (is.null(script_dir) || length(script_dir) == 0 || script_dir == "") {
  script_dir <- "."
}
setwd(script_dir)

analysis_date <- format(Sys.Date(), "%Y%m%d")
out_dir <- file.path(script_dir, paste0("Outputs_", analysis_date))
dir.create(out_dir, showWarnings = FALSE)

# =============================================================================
# RESEARCH QUESTION AND HYPOTHESES (for report: copy into Task A methodology)
# =============================================================================
# Research question: What factors are associated with hotel revenue in Sri Lanka's
# hotel sector, and can we build a statistical model to support evidence-based
# decision-making for MOFAFET?
#
# Main hypotheses (overall model):
#   H0 (Null):   Hotel revenue is not significantly associated with the set of
#                operational and financial predictors (OccupancyRate, ADR,
#                StaffCount, LoyaltyMembers, HotelQualityRank, etc.).
#   H1 (Alternative): Hotel revenue is significantly associated with at least
#                one of the predictors; a linear regression model can explain
#                a significant proportion of variance in revenue.
#
# Normality (per variable): H0 = variable is normally distributed (p >= 0.05);
#                           H1 = variable is not normally distributed (p < 0.05).
# Correlation (per predictor): H0 = no linear relationship with Revenue (rho/r = 0);
#                             H1 = significant linear relationship (rho/r != 0).
# Regression (per coefficient): H0 = predictor has no effect on Revenue (beta = 0);
#                               H1 = predictor has a significant effect (beta != 0).
# =============================================================================

cat("\n--- RESEARCH QUESTION AND HYPOTHESES ---\n")
cat("Research question: What factors are associated with hotel revenue in Sri Lanka's hotel sector?\n\n")
cat("Main hypotheses:\n")
cat("  H0 (Null):        Hotel revenue is not significantly associated with the operational and financial predictors.\n")
cat("  H1 (Alternative): Hotel revenue is significantly associated with at least one predictor; a regression model explains significant variance in revenue.\n\n")
cat("Normality tests:   H0 = normally distributed (p >= 0.05); H1 = not normal (p < 0.05).\n")
cat("Correlation tests: H0 = no relationship with Revenue (r/rho = 0); H1 = significant relationship (r/rho != 0).\n")
cat("Regression (each predictor): H0 = beta = 0 (no effect); H1 = beta != 0 (significant effect).\n\n")

csv_files <- c("HOTELS_2025.csv")
csv_file <- NULL
for (f in csv_files) {
  if (file.exists(f)) {
    csv_file <- f
    break
  }
}
if (is.null(csv_file)) {
  stop(
    "ERROR: Hotel dataset not found. ",
    "Please ensure HOTELS_2025.csv is in the working directory."
  )
}
hotels_raw <- read.csv(csv_file,
  stringsAsFactors = FALSE,
  na.strings = c("", "NA", "N/A", "NULL", "null", "-")
)

cat("\n--- DATA QUALITY REPORT ---\n")
cat("Initial observations:", nrow(hotels_raw), "\n")
cat("Initial variables:", ncol(hotels_raw), "\n")

# Check for required variables
required_vars <- c(
  "Revenue", "OccupancyRate", "ADR", "MarketingSpend",
  "StaffCount", "GuestSatisfactionScore",
  "LoyaltyMembers", "HotelQualityRank"
)
missing_vars <- setdiff(required_vars, names(hotels_raw))

if (length(missing_vars) > 0) {
  warning("Missing variables: ", paste(missing_vars, collapse = ", "))
}

hotels <- hotels_raw[, intersect(names(hotels_raw), required_vars)]

hotels <- hotels[complete.cases(hotels$Revenue), ]

for (col in setdiff(names(hotels), "Revenue")) {
  if (any(is.na(hotels[[col]]))) {
    na_count <- sum(is.na(hotels[[col]]))
    hotels[[col]][is.na(hotels[[col]])] <- median(hotels[[col]], na.rm = TRUE)
    cat(sprintf(
      paste0(
        "Imputed %d missing values in %s with median ",
        "(Robustness check applied)\n"
      ),
      na_count, col
    ))
  }
}

# Mapping: Low = 1, Medium = 2, High = 3
if ("HotelQualityRank" %in% names(hotels)) {
  # If it's already numeric, we assume it's already mapped correctly
  if (!is.numeric(hotels$HotelQualityRank)) {
    hotels$HotelQualityRank <- as.character(hotels$HotelQualityRank)
    hotels$HotelQualityRank <- factor(hotels$HotelQualityRank,
      levels = c("Low", "Medium", "High"),
      labels = c(1, 2, 3)
    )
    hotels$HotelQualityRank <- as.numeric(
      as.character(hotels$HotelQualityRank)
    )
    cat(
      "Converted HotelQualityRank from text to numeric",
      "(1=Low, 2=Medium, 3=High)\n"
    )
  } else {
    cat(
      "HotelQualityRank is already numeric,",
      "skipping text conversion.\n"
    )
  }
}

cat(
  "\nFinal dataset:", nrow(hotels), "observations,",
  ncol(hotels), "variables\n"
)

# Comprehensive descriptive statistics
desc_stats <- function(x) {
  x_clean <- na.omit(x)
  stats <- c(
    N = length(x_clean),
    Mean = mean(x_clean),
    SD = sd(x_clean),
    Median = median(x_clean),
    Min = min(x_clean),
    Max = max(x_clean),
    Q1 = as.numeric(quantile(x_clean, 0.25)),
    Q3 = as.numeric(quantile(x_clean, 0.75)),
    IQR = IQR(x_clean),
    CV = sd(x_clean) / mean(x_clean) * 100,
    Skewness = moments::skewness(x_clean),
    Kurtosis = moments::kurtosis(x_clean)
  )
  stats
}

desc_list <- lapply(hotels, desc_stats)
desc_df <- as.data.frame(do.call(rbind, desc_list))
colnames(desc_df) <- c(
  "N", "Mean", "SD", "Median", "Min", "Max", "Q1", "Q3",
  "IQR", "CV(%)", "Skewness", "Kurtosis"
)
desc_df$Variable <- rownames(desc_df)

print(round(desc_df[, setdiff(colnames(desc_df), "Variable")], 3))
write.csv(
  desc_df,
  file.path(out_dir, "1_Descriptive_Statistics.csv"),
  row.names = FALSE
)

benchmarks <- data.frame(
  Variable = c("Revenue", "OccupancyRate", "ADR", "GuestSatisfactionScore"),
  SriLanka_Average = c(461798, 0.70, 121, 6.8),
  Target_Range = c("400k-500k", "0.65-0.75", "110-130", "6.5-7.5")
)
print(benchmarks)

p1 <- ggplot(hotels, aes(x = Revenue)) +
  geom_histogram(bins = 20, fill = "#2c3e50", color = "white", alpha = 0.8) +
  geom_density(
    aes(y = after_stat(count) * (max(hotels$Revenue, na.rm = TRUE) / 20)),
    color = "red", size = 1
  ) +
  theme_minimal() +
  labs(
    title = "Distribution of Revenue", x = "Revenue (LKR)", y = "Frequency"
  )

p2 <- ggplot(hotels, aes(x = OccupancyRate, y = Revenue)) +
  geom_point(color = "#3498db", alpha = 0.6) +
  geom_smooth(method = "lm", color = "#e74c3c") +
  theme_minimal() +
  labs(
    title = "Revenue vs Occupancy Rate", x = "Occupancy Rate", y = "Revenue"
  )

p3 <- ggplot(hotels, aes(x = ADR, y = Revenue)) +
  geom_point(color = "#27ae60", alpha = 0.6) +
  geom_smooth(method = "lm", color = "#e74c3c") +
  theme_minimal() +
  labs(title = "Revenue vs ADR", x = "ADR (LKR)", y = "Revenue")

p4 <- ggplot(hotels, aes(x = GuestSatisfactionScore, y = Revenue)) +
  geom_point(color = "#f1c40f", alpha = 0.6) +
  geom_smooth(method = "lm", color = "#e74c3c") +
  theme_minimal() +
  labs(
    title = "Revenue vs Satisfaction", x = "Satisfaction Score", y = "Revenue"
  )

# Combine and display plots
gridExtra::grid.arrange(p1, p2, p3, p4, ncol = 2)

# Create grid for saving
exploratory_grid <- gridExtra::arrangeGrob(p1, p2, p3, p4, ncol = 2)
ggsave(
  file.path(out_dir, "1b_Exploratory_Analysis.png"),
  exploratory_grid,
  width = 10,
  height = 8
)

cat("\n--- NORMALITY TESTING (Hypothesis: H0 = normal, p >= 0.05; H1 = not normal, p < 0.05) ---\n")
normality_results <- data.frame()
for (var in names(hotels)) {
  sw_test <- shapiro.test(hotels[[var]])

  normality_results <- rbind(normality_results, data.frame(
    Variable = var,
    Shapiro_W = round(sw_test$statistic, 4),
    Shapiro_p = round(sw_test$p.value, 4),
    Normal_05 = ifelse(sw_test$p.value >= 0.05, "Yes", "No"),
    Test_Recommendation = ifelse(sw_test$p.value >= 0.05,
      "Parametric tests", "Non-parametric tests"
    )
  ))
}

print(normality_results)
write.csv(
  normality_results,
  file.path(out_dir, "2_Normality_Tests.csv"),
  row.names = FALSE
)

par(mfrow = c(2, 4))
for (var in names(hotels)) {
  qqnorm(hotels[[var]], main = paste("Q-Q Plot:", var))
  qqline(hotels[[var]], col = "red")
}
par(mfrow = c(1, 1))

dev.copy(
  png,
  file.path(out_dir, "3_QQ_Plots_All_Variables.png"),
  width = 1200,
  height = 800,
  res = 120
)
dev.off()


y_var <- "Revenue"
predictors <- setdiff(names(hotels), y_var)

cor_results <- data.frame()

for (pred in predictors) {
  method <- ifelse(
    normality_results$Shapiro_p[normality_results$Variable == pred] >= 0.05,
    "pearson", "spearman"
  )

  ct <- cor.test(
    hotels[[y_var]], hotels[[pred]],method = method, exact = FALSE)

  cor_results <- rbind(cor_results, data.frame(
    Predictor = pred,
    Method = method,
    Correlation = round(ct$estimate, 4),
    P_value = round(ct$p.value, 4),
    Significant_05 = ifelse(ct$p.value < 0.05, "Yes", "No"),
    Effect_Size = cut(abs(ct$estimate),
      breaks = c(0, 0.3, 0.5, 0.7, 1),
      labels = c("Small", "Medium", "Large", "Very Large"),
      include.lowest = TRUE
    )
  ))
}

cor_results <- cor_results[order(-abs(cor_results$Correlation)), ]
cat("\n--- CORRELATION ANALYSIS (Hypothesis: H0 = no relationship, r/rho = 0; H1 = significant relationship, p < 0.05) ---\n")
print(cor_results)
write.csv(
  cor_results,
  file.path(out_dir, "4_Correlation_Analysis.csv"),
  row.names = FALSE
)

# Correlation Plot
corrplot(cor(hotels),
  method = "color",
  type = "upper",
  addCoef.col = "black",
  tl.col = "black",
  tl.srt = 35,
  title = "Correlation Matrix: Sri Lanka Hotel Sector",
  mar = c(0, 0, 2, 0)
)

# Save to file
dev.copy(
  png,
  file.path(out_dir, "5_Correlation_Matrix.png"),
  width = 1000,
  height = 800,
  res = 120
)
dev.off()


sig_predictors <- cor_results$Predictor[
  cor_results$P_value < 0.05 & abs(cor_results$Correlation) > 0.2
]

if (length(sig_predictors) == 0) {
  sig_predictors <- head(cor_results$Predictor, 3)
}

formula_str <- paste("Revenue ~",paste(sig_predictors, collapse = " + ")
)
model <- lm(as.formula(formula_str), data = hotels)


cat("\n--- REGRESSION (Hypothesis per predictor: H0 = beta = 0 no effect; H1 = beta != 0 significant effect; reject H0 if p < 0.05) ---\n")
cat("Regression Model:", formula_str, "\n\n")
print(summary(model))
vif_values <- car::vif(model)
cat("Variance Inflation Factors (VIF):\n")
print(vif_values)
dw_test <- lmtest::dwtest(model)
cat(sprintf(
  "\nDurbin-Watson test: DW = %.3f, p = %.4f\n",
  dw_test$statistic,
  dw_test$p.value
))
bp_test <- lmtest::bptest(model)
cat(sprintf(
  "Breusch-Pagan test: BP = %.3f, p = %.4f\n",
  bp_test$statistic,
  bp_test$p.value
))
resid_norm <- shapiro.test(residuals(model))
cat(sprintf(
  "Residual Normality (Shapiro-Wilk): W = %.3f, p = %.4f\n",
  resid_norm$statistic,
  resid_norm$p.value
))
par(mfrow = c(2, 3))
plot(model, which = 1, main = "Residuals vs Fitted")
plot(model, which = 2, main = "Q-Q Plot")
plot(model, which = 3, main = "Scale-Location")
plot(model, which = 4, main = "Cook's Distance")
plot(model, which = 5, main = "Leverage")
hist(
  residuals(model),
  main = "Residual Distribution",
  xlab = "Residuals",
  col = "steelblue"
)
par(mfrow = c(1, 1))

# Save to file
dev.copy(
  png,
  file.path(out_dir, "6_Regression_Diagnostics.png"),
  width = 1200,
  height = 900,
  res = 120
)
dev.off()

set.seed(123)
train_idx <- createDataPartition(hotels$Revenue, p = 0.7, list = FALSE)
train_data <- hotels[train_idx, ]
test_data <- hotels[-train_idx, ]

model_train <- lm(as.formula(formula_str), data = train_data)
predictions <- predict(model_train, newdata = test_data)

rmse <- sqrt(mean((test_data$Revenue - predictions)^2))
r2_test <- cor(test_data$Revenue, predictions)^2

performance <- data.frame(
  Metric = c("RMSE", "R-squared (test)", "R-squared (train)"),
  Value = c(rmse, r2_test, summary(model)$r.squared)
)
print(performance)
write.csv(
  performance,
  file.path(out_dir, "7_Model_Performance.csv"),
  row.names = FALSE
)

#PREDICTION VISUALIZATION
plot_data <- data.frame(Actual = test_data$Revenue, Predicted = predictions)
p_pred <- ggplot(plot_data, aes(x = Actual, y = Predicted)) +
  geom_point(color = "#8e44ad", alpha = 0.7, size = 2) +
  geom_abline(
    intercept = 0,
    slope = 1,
    linetype = "dashed",
    color = "red",
    size = 1
  ) +
  theme_minimal() +
  labs(
    title = "Actual vs. Predicted Revenue",
    subtitle = sprintf("R² = %.3f", r2_test),
    x = "Actual Revenue (LKR)",
    y = "Predicted Revenue (LKR)"
  )

print(p_pred)
ggsave(
  file.path(out_dir, "7b_Actual_vs_Predicted.png"),
  p_pred,
  width = 8,
  height = 6
)

