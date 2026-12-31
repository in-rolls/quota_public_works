source("shared/models.R")
out <- "findings/f002_work_units/results"
rows <- list()
for (ph in 1:2) {
  s <- sample_for(4,"women",ph,"all")
  stopifnot(all(s$women >= 0),all(s$women <= s$total))
  by_hh <- ifelse(s$employed > 0,s$women/s$employed,NA_real_)
  measures <- list(days_log=log_positive(s$women),days_log1p=log1p(s$women),
                   any_days=as.numeric(s$women>0),days_level=s$women,
                   days_per_employed_hh=by_hh,log_days_per_employed_hh=log_positive(by_hh),
                   women_workers=s$female_workers)
  for (name in names(measures)) {
    rows[[length(rows)+1]] <- bind_cols(tibble(phase=ph,measure=name,zeros=sum(s$women==0)),
                                      fit_panel(s,measures[[name]]))
  }
}
tab <- bind_rows(rows)
base <- read.csv("reproduction/results/models.csv") |> filter(outcome=="women", subgroup=="all")
logs <- filter(tab,measure=="days_log")
stopifnot(all(abs(logs$estimate-base$estimate)<1e-8),
          all(logs$n+logs$zeros==filter(tab,measure=="days_level")$n))
save_table(tab,"work")
