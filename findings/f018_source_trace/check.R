source("shared/io.R")
out <- "findings/f018_source_trace/results"
flags <- read.csv(file.path(out,"column_review.csv"))
path <- file.path(root,"data/up/mnrega_elex_up_05_10.parquet")
stopifnot(digest::digest(file=path,algo="sha256")==
  "14898f1460a0b298946e30d697f2f5f9ae6183985c4cb247e6b1056ac158f1c6")
p <- arrow::read_parquet(path,col_select=c("order_2005","page_2005","sr_no_2005","women_reserved_2005"))
active <- inner_join(flags,transmute(filter(p,grepl("^[0-9]+$",sr_no_2005)),record=order_2005,page=page_2005,
                     serial=as.integer(sr_no_2005),released=women_reserved_2005),
                     by=c("record","page","serial"),relationship="one-to-one")
stopifnot(all(c(27779,34618) %in% active$record))
save_table(active,"linked_review")
print(with(active,table(released,printed_at_locator,useNA="ifany")))
# Keep locator and assignment changes in separate fields. Only the 890
# councils already checked against the returns get analysis-ready flags.
v <- read.csv("findings/f017_returns/results/verified.csv")
k <- read.csv("data/derived/trace_keys.csv")
stopifnot(nrow(k)==42)
fixed <- v |>
  transmute(gp,year,pdf,page,stored_serial=serial,stored_code=local,
            source_serial=printed,source_code=number,
            stored_flag=returns,source_flag=seat)
stopifnot(nrow(fixed)==1780,!anyDuplicated(fixed[c("gp","year")]),
          sum(fixed$stored_flag!=fixed$source_flag)==2,
          sum(fixed$stored_serial!=fixed$source_serial | fixed$stored_code!=fixed$source_code)==42)
save_table(fixed,"source_fields")
