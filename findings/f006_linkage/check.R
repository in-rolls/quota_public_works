source("shared/models.R")
out <- "findings/f006_linkage/results"
rows <- list()
for (rule in c("literal","exact","expanded")) for (ph in 1:2) {
  for (name in c("women","cards","demand","water","targeted")) {
    t <- if (name %in% works_names) 5 else 4
    g <- if (name=="water") "unreserved" else "all"
    s <- sample_for(t,name,ph,g,rule)
    rows[[length(rows)+1]] <- bind_cols(tibble(rule,phase=ph,outcome=name,subgroup=g),
                                       fit_panel(s,log_positive(s$value)))
  }
}
tab <- bind_rows(rows)
base <- read.csv("reproduction/results/models.csv")
same <- inner_join(filter(tab,rule=="exact"),base,by=c("phase","outcome","subgroup"),relationship="one-to-many") |>
  filter(table!=6)
stopifnot(nrow(same)==10,all(abs(same$estimate.x-same$estimate.y)<1e-8))
e <- panel$e |> filter(link!="none")
stopifnot(!anyDuplicated(e$state_key),!anyDuplicated(e$gp),all(e$margin[e$distance>0]>=1))
balance <- panel$e |> filter(known) |>
  summarize(n=n(),exact=mean(distance %in% 0),expanded=mean(link!="none"),.by=c(phase,r))
save_table(tab,"sensitivity")
save_table(balance,"coverage")
