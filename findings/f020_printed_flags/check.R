root <- "findings/f020_printed_flags"
expected <- read.csv(file.path(root, "comparison.csv"))
columns <- c("base", "five", "all")
values <- lapply(columns, function(scenario) {
  load_table <- function(name) {
    read.csv(file.path(root, "results", scenario, paste0(name, ".csv")))
  }
  x <- load_table("same_destination")
  c(sum(x$n), sum(x$different05 + x$different10 - x$both_differ))
})
actual <- do.call(cbind, values)
stopifnot(identical(dim(actual), c(nrow(expected), 3L)),
          all(is.finite(actual)), max(abs(actual - as.matrix(expected[columns]))) < 1e-7)
print(expected, row.names = FALSE)

verified <- read.csv("findings/f017_returns/results/verified.csv")
stopifnot(nrow(verified) == 1780, !anyDuplicated(verified[c("gp", "year")]))
for (column in c("returns", "seat")) {
  differs <- verified$dunning != verified[[column]]
  count <- sum(tapply(differs, verified$gp, any))
  scenario <- if (column == "returns") "base" else "five"
  stopifnot(count == expected[[scenario]][2], length(unique(verified$gp)) == expected[[scenario]][1])
}
