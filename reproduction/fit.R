source("shared/models.R")
tasks <- bind_rows(expand_grid(table = 4, outcome = c("cards","demand","men","women")),
                   expand_grid(table = 5:6, outcome = works_names)) |>
  cross_join(expand_grid(phase = 1:2, subgroup = groups))
run <- function(i) {
  row <- tasks[i,]
  s <- sample_for(row$table, row$outcome, row$phase, row$subgroup)
  y <- if (row$table == 6) s$value else log_positive(s$value)
  ans <- fit_panel(s,y)
  bind_cols(row, tibble(available = nrow(s), missing = sum(is.na(s$value)),
                        zero = sum(s$value == 0, na.rm = TRUE)),ans)
}
dir.create("data/derived/fits", showWarnings = FALSE)
for (i in seq_len(nrow(tasks))) {
  f <- sprintf("data/derived/fits/%03d.rds", i)
  message(i, " ", paste(tasks[i,], collapse = " "))
  fit <- tryCatch(run(i), error = function(e) {
    message("ERROR ", conditionMessage(e))
    NULL
  })
  saveRDS(fit, f)
}
fits <- bind_rows(lapply(seq_len(nrow(tasks)), function(i) readRDS(sprintf("data/derived/fits/%03d.rds",i))))
save_table(fits, "models")
stopifnot(nrow(fits) == 108)
