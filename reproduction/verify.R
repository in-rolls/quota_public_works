source("shared/io.R")
read <- function(name) read.csv(file.path(out,paste0(name,".csv")))
x <- read("comparison")
flow <- read("linkage")
m <- read("models")
stopifnot(identical(as.integer(table(x$table)),c(10L,32L,2L,24L,42L,42L)),
          !anyDuplicated(x$id), all(m$n <= m$available), all(m$councils <= m$n),
          all(m$n[m$table!=6]==with(filter(m,table!=6),available-missing-zero)),
          all(m$n[m$table==6]==with(filter(m,table==6),available-missing)),
          sum(flow$n)==7012, sum(flow$known_both)==6942, sum(flow$exact)==3608,
          sum(flow$usable)==3559, sum(flow$expanded)==5529,
          all(flow$usable<=flow$exact & flow$exact<=flow$expanded & flow$expanded<=flow$n))
ledger <- read.csv("reproduction/exhibits.csv")
stopifnot(nrow(ledger)==308,all(table(ledger$target_id,ledger$method)==1),
          sum(ledger$status=="blocked")==154,sum(ledger$status=="not_attempted")==2)
# Compare published transcription anchors and independent estimates separately.
at <- function(id) x[x$id==id,]
stopifnot(at("t4_cards_1_all")$published==.039,at("t5_water_1_unreserved")$published==.069,
          at("t6_targeted_1_all")$published== -41.790,
          abs(at("t4_cards_1_all")$estimate-.03447950)<1e-5,
          abs(at("t4_women_1_all")$estimate+.0127924)<1e-5,
          abs(at("t5_water_1_unreserved")$estimate-.05310144)<1e-5,
          abs(at("t6_targeted_2_all")$estimate+17.93535)<1e-4)
message("Passed: 152 independent estimates, six tables, intact assignment and linkage counts.")
