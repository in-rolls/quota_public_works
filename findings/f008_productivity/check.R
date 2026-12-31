source("shared/models.R")
out <- "findings/f008_productivity/results"
rows <- list()
for (case in c("targeted_1","targeted_2","water_2")) {
  name <- sub("_.*","",case)
  ph <- as.integer(sub(".*_","",case))
  s <- sample_for(6,name,ph,if (name=="water") "reserved" else "all") |> filter(expense>0)
  cuts <- c(0,.01,.05,.1)
  for (cut in cuts) {
    a <- filter(s,expense>cut)
    rows[[length(rows)+1]] <- bind_cols(tibble(case,cut,removed=nrow(s)-nrow(a),
      max_ratio=max(a$value),mean_ratio=mean(a$value),ratio_of_sums=sum(a$projects)/sum(a$expense)),
      fit_panel(a,a$value))
  }
}
tab <- bind_rows(rows)
stopifnot(all(tab$n>0),all(tab$removed[tab$cut==.1]>0), all(tab$removed[tab$cut==0]==0),
          all(tab$mean_ratio[tab$cut==0]>tab$ratio_of_sums[tab$cut==0]))
save_table(tab,"denominators")
