source("shared/models.R")
out <- "findings/f004_targeting/results"
x <- read.csv("reproduction/results/comparison.csv") |>
  filter(outcome=="targeted") |>
  mutate(p=2*pnorm(-abs(published/paper_se)), measure=ifelse(table==5,"log count","works per lakh"))
pairs <- x |> select(table,phase,subgroup,paper_n) |>
  pivot_wider(names_from=table,values_from=paper_n,names_prefix="table")
stopifnot(nrow(x)==12,all(x$stars[x$table==5]==0),all(x$p[x$table==5]>.10),
          all(pairs$table6<pairs$table5),
          all(x$p[x$table==6 & x$subgroup=="all"]<.1))
save_table(x,"targeting")
