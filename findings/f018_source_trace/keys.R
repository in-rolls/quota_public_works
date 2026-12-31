source("findings/f016_reservation_sources/check.R")
out <- "data/derived"
orders <- arrow::read_parquet(file,col_select=c("key_2010","order_2005","order_2010"))
cross <- inner_join(select(same,gp,key_2010),orders,by="key_2010",relationship="one-to-one")
loc <- read.csv("findings/f017_returns/results/locators.csv")
k <- inner_join(loc,cross,by="gp",relationship="many-to-one") |>
  mutate(record=ifelse(year==2005,order_2005,order_2010)) |>
  select(year,record,gp,serial,local,printed,number)
stopifnot(nrow(k)==42,!anyNA(k),!anyDuplicated(k[c("year","record")]))
save_table(k,"trace_keys")
