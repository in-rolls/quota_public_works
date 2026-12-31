suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(fixest)
})
setFixest_nthreads(1)
options(dplyr.summarise.inform = FALSE)
root <- Sys.getenv("QUOTA_SPENDING", "data/external/quota_spending")
out <- "reproduction/results"
save_table <- function(x, name) {
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  tmp <- tempfile(tmpdir = out)
  write.csv(x, tmp, row.names = FALSE, na = "")
  stopifnot(nrow(x) > 0L, nrow(read.csv(tmp)) == nrow(x),
            file.rename(tmp, file.path(out, paste0(name, ".csv"))))
}
phase1 <- c("BARABANKI", "CHITRAKOOT", "FATEHPUR", "HARDOI", "KHERI")
districts <- c(phase1, "AMBEDKAR NAGAR", "BASTI", "ETAH", "JHANSI")
norm <- function(x) gsub("[^A-Z0-9]", "", toupper(trimws(x)))
keys <- c("district", "block", "panchayat")
