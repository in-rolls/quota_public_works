source("shared/models.R")
out <- "findings/f015_jaro/results"
raw <- readRDS("data/derived/raw.rds")
links <- readRDS("data/derived/jaro.rds")
# A single incomplete council makes the between-council year controls
# linearly dependent. Report two alternatives separately from random effects.
checks <- lapply(c("legacy","clear"),function(rule) {
  a <- links |> filter(.data[[rule]]) |> select(gp,state_key) |>
    inner_join(raw$e,by="gp",relationship="one-to-one")
  panel <- panel
  panel$employment <- inner_join(select(raw$a5,-all_of(keys)),a,by="state_key",
                                 relationship="many-to-one") |>
    mutate(men=total-women)
  local_sample <- sample_for
  environment(local_sample) <- environment()
  s <- local_sample(4,"men",1,"reserved","expanded") |> filter(value>0,is.finite(sc_among_females))
  balanced <- s |> group_by(gp) |> filter(n()==3) |> ungroup()
  stopifnot(nrow(s)-nrow(balanced)==2,n_distinct(s$gp)-n_distinct(balanced$gp)==1)
  bind_rows(pooled=fit_panel(s,log(s$value),"pooled"),
            balanced=fit_panel(balanced,log(balanced$value)),.id="model") |> mutate(rule)
})
save_table(bind_rows(checks),"men_support")
