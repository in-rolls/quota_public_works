source("shared/io.R")
panel <- readRDS("data/derived/panel.rds")
works_names <- c("roads","land","flood","drought","water","canals","targeted")
groups <- c("all","unreserved","reserved")
sample_for <- function(table, outcome, phase_id, subgroup, link_rule = "exact") {
  x <- if (table == 4) panel$employment else filter(panel$works, category == outcome)
  x <- filter(x, phase == phase_id, eligible)
  if (link_rule == "exact") x <- filter(x, distance == 0)
  if (link_rule == "literal") x <- filter(x, exact_raw)
  if (subgroup != "all") x <- filter(x, prior == as.numeric(subgroup == "reserved"))
  if (table == 4) x$value <- x[[outcome]]
  if (table == 5) x$value <- x$projects
  if (table == 6) x$value <- ifelse(x$expense > 0, x$projects / x$expense, NA_real_)
  stopifnot(!anyDuplicated(x[c("gp","year")]))
  x
}
fit_panel <- function(x, y, method = "random", sc_var = "sc_among_females") {
  x$y <- y
  x$sc_control <- x[[sc_var]]
  s <- x |> filter(is.finite(y), is.finite(sc_control)) |>
    mutate(blk = factor(block_id), yr = factor(year)) |> arrange(gp,year)
  stopifnot(n_distinct(s$r) == 2)
  if (method == "random") {
    m <- plm::plm(y ~ r + female + sc + sc_control + caste05 + caste10 + blk + yr,
                  data = as.data.frame(s), index = c("gp","year"), model = "random", random.method = "swar")
    err <- sqrt(plm::vcovHC(m, type = "HC1", cluster = "group")["r","r"])
  } else {
    stopifnot(method == "pooled")
    m <- feols(y ~ r + female + sc + sc_control + caste05 + caste10 | blk + yr,
               s, vcov = ~gp, fixef.rm = "none", notes = FALSE)
    err <- se(m)["r"]
  }
  stopifnot(nobs(m) == nrow(s), is.finite(err), is.finite(coef(m)["r"]))
  tibble(n = nrow(s), councils = n_distinct(s$gp), estimate = unname(coef(m)["r"]),
         se = unname(err), comparison_mean = mean(s$y[s$r == 0]), reserved_mean = mean(s$y[s$r == 1]))
}
log_positive <- function(x) log(ifelse(x > 0, x, NA_real_))
