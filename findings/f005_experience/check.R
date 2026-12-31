source("shared/models.R")
out <- "findings/f005_experience/results"
x <- read.csv("reproduction/published/models.csv") |>
  filter(table==4,subgroup!="all",outcome %in% c("cards","demand")) |>
  select(outcome,phase,subgroup,published,paper_se) |>
  pivot_wider(names_from=subgroup,values_from=c(published,paper_se)) |>
  mutate(gap=published_reserved-published_unreserved,
         se=sqrt(paper_se_reserved^2+paper_se_unreserved^2),
         low=gap-1.96*se,high=gap+1.96*se,p=2*pnorm(-abs(gap/se)),
         max_z=(abs(gap)+.001)/sqrt((paper_se_reserved-.0005)^2+(paper_se_unreserved-.0005)^2))
stopifnot(all(x$max_z[x$phase==1]<1.645))
save_table(x,"differences")
