d <- Sys.getenv("D")
stopifnot(nzchar(d), dir.exists(d))
for (case in c("base", "five", "all")) {
  match_root <- file.path(d, case, "spending")
  stopifnot(file.exists(file.path(match_root, "data/up/mnrega_elex_up_05_10.parquet")))
  lines <- readLines("findings/f016_reservation_sources/check.R")
  stopifnot(grepl("valid", lines[14]), grepl("stopifnot", lines[76]))
  lines[2] <- 'out <- file.path(d, case, "public")'
  lines[1] <- 'source("shared/models.R"); root <- match_root'
  lines[14] <- 'stopifnot(file.exists(file),!anyDuplicated(arrow::read_parquet(file,col_select="key_2010")$key_2010))'
  lines[76:77] <- c("stopifnot(nrow(review)==sum(same$prior!=same$prior_alt | same$r!=same$r_alt))", "")
  eval(parse(text = lines))
  print(c(case, nrow(same), nrow(review), sum(review$prior != review$prior_alt), sum(review$r != review$r_alt)))
}
