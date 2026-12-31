source("shared/models.R")
out <- "findings/f003_water/results"
x <- read.csv("reproduction/published/models.csv") |>
  filter(table==5) |>
  mutate(p=2*pnorm(-abs(published/paper_se)), holm_table=p.adjust(p,"holm"))
w <- filter(x,outcome=="water") |>
  mutate(holm_water=p.adjust(p,"holm"),pct=100*expm1(published),
         low=100*expm1(published-1.96*paper_se),high=100*expm1(published+1.96*paper_se))
s <- sample_for(5,"water",1,"unreserved")
both <- list(positive=log_positive(s$projects),log1p=log1p(s$projects),any=as.numeric(s$projects>0),
             completed_only=log_positive(s$count_completed),with_approvals=log_positive(s$all_projects))
tab <- bind_rows(lapply(names(both), function(n) bind_cols(tibble(measure=n),fit_panel(s,both[[n]]))))
base <- filter(read.csv("reproduction/results/models.csv"),table==5,phase==1,outcome=="water",subgroup=="unreserved")
stopifnot(sum(w$stars>0)==1,all(w$p>.05),all(w$holm_water>.1),
          abs(tab$estimate[1]-base$estimate)<1e-8, all(w$stars==as.integer(w$p<.1)))
save_table(w,"published_water")
save_table(tab,"definitions")
