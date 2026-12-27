# Exercise only RunModelGD and its seven public specifications. No data files.
suppressPackageStartupMessages({
  library(dplyr)
  library(pROC)
  library(sandwich)
})

tables_dir <- tempfile("synthetic-tables-")
dir.create(tables_dir)

# Parse rather than source the top-level driver. The full script loads real data.
load_gd <- function(filename) {
  exprs <- parse(filename, encoding = "UTF-8")
  definitions <- Filter(function(x) {
    is.call(x) && identical(x[[1]], as.name("<-")) && identical(x[[2]], as.name("RunModelGD"))
  }, as.list(exprs))
  stopifnot(length(definitions) == 1)
  calls <- list()
  walk <- function(x) {
    if (!is.call(x) || identical(x[[1]], as.name("function"))) return(invisible(NULL))
    if (identical(x[[1]], as.name("RunModelGD"))) {
      values <- as.list(x)[c("model_id", "lhs", "rhs")]
      stopifnot(is.numeric(values$model_id), is.character(values$lhs), is.character(values$rhs))
      calls[[as.character(values$model_id)]] <<- values
    } else {
      for (i in seq_along(x)[-1]) if (is.call(x[[i]])) walk(x[[i]])
    }
  }
  for (x in exprs) {
    if (is.call(x) && as.character(x[[1]])[1] %in% c("<-", "if")) walk(x)
  }
  stopifnot(identical(names(calls), c("1", "2", "3", "4", "5", "7", "8")))
  list(fn = eval(definitions[[1]][[3]], envir = globalenv()), specs = calls)
}
fixture <- function() {
  set.seed(618)
  d <- expand.grid(bank_id = seq_len(32L), year = 1880:1934)
  n <- nrow(d)
  for (v in c("surplus_ratio", "profit_shortfall", "loan_ratio", "leverage",
              "log_age", "emergency_borrowing", "gdp_growth_3years", "inf_cpi_3years")) {
    d[[v]] <- rnorm(n)
  }
  d$growth_cat <- factor(rep(c("low", "medium", "high"), length.out = n))
  d$quarters_to_failure <- NA_integer_
  for (v in c("F1_failure", "F1_failure_run", "F3_failure", "F5_failure")) {
    p <- plogis(-1 + .65*d$emergency_borrowing - .45*d$surplus_ratio)
    d[[v]] <- rbinom(n, 1, p)
    d[[v]][d$bank_id == 1 & d$year >= 1929] <- NA_integer_
  }
  d$log_age[d$bank_id == 2 & d$year >= 1929] <- NA_real_
  # Shuffled row order catches accidental positional joins.
  d[sample.int(n), ]
}

run <- function(fn, data, spec, extra = list()) {
  console <- capture.output(
    result <- do.call(fn, c(list(data = data), spec, extra))
  )
  years <- grep("Year [0-9]+: [0-9]+ predictions", console, value = TRUE)
  result$log <- console
  result$logged_years <- as.integer(sub(".*Year ([0-9]+):.*", "\\1", years))
  result
}

# Rank-based AUC with average ranks for ties. No dependency on pROC's result.
rank_auc <- function(y, scores) {
  stopifnot(all(y %in% c(0L, 1L)), all(is.finite(scores)))
  wins <- sum(y == 1L)
  losses <- sum(y == 0L)
  (sum(rank(scores)[y == 1L]) - wins * (wins + 1) / 2) / (wins * losses)
}

gd <- load_gd("code/51_auc.R")
d <- fixture()
targets <- 1929:1934
hold <- 1:12
held <- d$bank_id %in% hold
stopifnot(length(intersect(unique(d$bank_id[d$year <= 1928]),
                           unique(d$bank_id[d$year >= 1929]))) == 32L)

# The in-sample regression remains descriptive. Only OOS scores are assessed.
# Each explicit holdout is tested against an independently filtered annual fit.
for (spec in gd$specs) {
  horizon <- as.integer(substr(spec$lhs, 2, 2))
  for (mode in c("fixed", "expanding")) for (gap in c(0L, horizon)) {
    opts <- list(training_mode = mode, gap_years = gap, holdout_bank_ids = hold)
    r <- run(gd$fn, d, spec, opts)
    pred <- r$pred_data
    observed <- is.finite(pred$pred_oos) & !is.na(pred$outcome)
    stopifnot(identical(r$logged_years, targets),
              all(pred$bank_id[is.finite(pred$pred_oos)] %in% hold),
              all(r$oos_coverage$rows == length(hold)),
              all(r$oos_coverage$predicted == 11L), all(r$oos_coverage$eligible == 10L))
    y <- pred$outcome[observed]
    score <- pred$pred_oos[observed]
    auc <- rank_auc(y, score)
    stopifnot(abs(auc - r$summary_stats$auc_oos) < 1e-12)
    # Unclipped linear scores are not probabilities. Report mean calibration error.
    calibration <- mean(score - y)
    residuals <- numeric()
    for (yr in targets) {
      cutoff <- (if (mode == "fixed") 1928L else yr - 1L) - gap
      train <- d[!held & d$year <= cutoff, ]
      test <- d[held & d$year == yr, ]
      stopifnot(!length(intersect(train$bank_id, test$bank_id)))
      fit <- lm(as.formula(paste(spec$lhs, "~", spec$rhs)), data = train)
      reference <- unname(predict(fit, newdata = test))
      annual <- pred[pred$year == yr, ]
      actual <- annual$pred_oos[match(test$bank_id, annual$bank_id)]
      stopifnot(isTRUE(all.equal(reference, actual, tolerance = 1e-10)),
                r$oos_coverage$train_used[r$oos_coverage$year == yr] == nobs(fit))
      residuals <- c(residuals, reference - test[[spec$lhs]])
    }
    stopifnot(abs(calibration - mean(residuals, na.rm = TRUE)) < 1e-10)
    cat(sprintf("%s,%s,%s,%.9f,%.9f\n", spec$model_id, mode, gap, auc, calibration))
  }
}

# Changing held-out bank labels (including their pre-1929 history) must not
# alter the expanding predictor. The ordinary time-only split should move.
spec <- gd$specs[[1L]]
changed <- d
changed[[spec$lhs]][held] <- 1 - changed[[spec$lhs]][held]
scores <- function(data, ids) {
  r <- run(gd$fn, data, spec, list(training_mode = "expanding", holdout_bank_ids = ids))
  p <- r$pred_data
  p$pred_oos[p$bank_id %in% hold]
}
stopifnot(identical(scores(d, hold), scores(changed, hold)),
          !identical(scores(d, NULL), scores(changed, NULL)))
for (bad in list(integer(), NA_integer_, 999, 1:32, c(1, 999))) {
  err <- tryCatch(run(gd$fn, d, spec, list(holdout_bank_ids = bad)), error = identity)
  stopifnot(inherits(err, "error"), grepl("holdout_bank_ids", conditionMessage(err)))
}
cat("PASS: 28 synthetic comparisons, 168 annual fits, no OOS bank overlap\n")
