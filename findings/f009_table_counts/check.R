source("shared/models.R")
out <- "findings/f009_table_counts/results"
x <- read.csv("reproduction/published/models.csv") |>
  select(table,outcome,phase,subgroup,paper_n) |>
  pivot_wider(names_from=subgroup,values_from=paper_n) |>
  mutate(sum_groups=unreserved+reserved,excess=sum_groups-all)
diff <- filter(x,excess!=0)
stopifnot(nrow(x)==36,nrow(diff)==1,diff$outcome=="drought",diff$phase==1,
          diff$table==5,diff$excess==27)
save_table(x,"partitions")
