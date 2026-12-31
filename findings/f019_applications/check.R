source("shared/models.R")
out <- "findings/f019_applications/results"
path <- file.path(root, "data/mnrega/mnrega_r1.parquet")
stopifnot(digest::digest(file = path, algo = "sha256") == "76557bc34e496a08b9a026e2dee28851b36dad6da7bdc894e374c306739afd64")
z <- arrow::read_parquet(path, col_select = c("state_key", matches("^number_of_jobcards_(issued|applied_for)_(2009|201[012])$"))) |>
  filter(state_key %in% panel$employment$state_key | state_key %in% readRDS("data/derived/jaro.rds")$state_key) |>
  pivot_longer(-state_key, names_pattern = "number_of_jobcards_(.*)_([0-9]+)", names_to = c(".value", "year"), names_transform = list(year = as.integer))
stopifnot(!anyDuplicated(z[c("state_key", "year")]))
base <- filter(z, year == 2009) |> select(state_key, pre_cards = issued, pre_apps = applied_for)
verified <- read.csv("findings/f017_returns/results/verified.csv") |>
  filter(year == 2010) |>
  select(gp, seat, dunning) |>
  inner_join(select(readRDS("data/derived/jaro.rds"), gp, state_key), by = "gp", relationship = "one-to-one") |>
  inner_join(readRDS("data/derived/raw.rds")$e, by = "gp", relationship = "one-to-one") |>
  inner_join(select(readRDS("data/derived/raw.rds")$a1, state_key, year, cards), by = "state_key", relationship = "one-to-many")
stopifnot(all(verified$dunning == verified$r), n_distinct(verified$gp) == 890)
rows <- counts <- list()
for (rule in c("exact", "expanded", "common", "printed")) {
  x <- if (rule %in% c("common", "printed")) filter(verified, phase == 1) else sample_for(4, "cards", 1, "all", rule)
  if (rule == "printed") x$r <- x$seat
  x$year <- as.integer(x$year)
  x <- x |>
    left_join(z, by = c("state_key", "year"), relationship = "one-to-one") |>
    left_join(base, by = "state_key", relationship = "many-to-one")
  stopifnot(all(x$cards == x$issued), all(x$issued <= x$applied_for), all(x$pre_cards <= x$pre_apps))
  s <- x |>
    group_by(gp) |>
    filter(n() == 3, all(issued > 0 & pre_cards > 0)) |>
    ungroup()
  counts[[rule]] <- s |> summarise(rule = rule, n = n(), equal = sum(issued == applied_for), applications = sum(applied_for), cards = sum(issued), ratio = mean(issued / applied_for), .by = c(year, r))
  for (group in c("all", "reserved", "unreserved")) {
    d <- if (group == "all") s else filter(s, prior == as.integer(group == "reserved"))
    if (rule %in% c("common", "printed") && group != "all") next
    for (period in c("2010-12", "2011-12")) {
      a <- if (period == "2010-12") d else filter(d, year >= 2011)
      for (window in c("before", "after", "change")) {
        v <- switch(window,
          before = c(1, 0),
          after = c(0, 1),
          change = c(-1, 1)
        )
        cards <- v[1] * log(a$pre_cards) + v[2] * log(a$issued)
        apps <- v[1] * log(a$pre_apps) + v[2] * log(a$applied_for)
        ratio <- v[1] * log(a$pre_cards / a$pre_apps) + v[2] * log(a$issued / a$applied_for)
        stopifnot(max(abs(cards - apps - ratio)) < 1e-10)
        res <- bind_rows(lapply(list(cards, apps, ratio), function(y) fit_panel(a, y, "pooled")))
        stopifnot(abs(res$estimate[1] - sum(res$estimate[2:3])) < 1e-8)
        rows[[length(rows) + 1]] <- mutate(res, rule = rule, group = group, period = period, window = window, outcome = c("cards", "applications", "ratio"))
      }
    }
  }
}
results <- bind_rows(rows)
save_table(results, "decomposition")
save_table(bind_rows(counts), "counts")
# Keep all positive Table 4 observations, even without a 2009 record.
# Random effects re-estimate variance weights by outcome. Only the pooled
# slopes are required to add up.
full <- bind_rows(lapply(c("all", "reserved"), function(g) {
  a <- sample_for(4, "cards", 1, g) |>
    filter(cards > 0) |>
    left_join(z, by = c("state_key", "year"), relationship = "one-to-one")
  stopifnot(all(a$cards == a$issued), all(a$applied_for >= a$issued))
  targets <- list(log(a$issued), log(a$applied_for), log(a$issued / a$applied_for))
  bind_rows(lapply(c("pooled", "random"), function(method) {
    f <- bind_rows(lapply(targets, function(y) fit_panel(a, y, method)))
    if (method == "pooled") stopifnot(abs(f$estimate[1] - sum(f$estimate[2:3])) < 1e-9)
    if (method == "random") {
      b <- read.csv("reproduction/results/comparison.csv") |>
        filter(table == 4, phase == 1, subgroup == g, outcome == "cards")
      stopifnot(nrow(b) == 1, b$n == f$n[1], abs(b$estimate - f$estimate[1]) < 1e-8)
    }
    mutate(f, group = g, method = method, outcome = c("cards", "applications", "ratio"))
  }))
}))
save_table(full, "full")
# Check the ratio comparison directly, with one record per council.
s <- sample_for(4, "cards", 1, "all") |>
  left_join(z, by = c("state_key", "year"), relationship = "one-to-one") |>
  left_join(base, by = "state_key", relationship = "many-to-one") |>
  group_by(gp) |>
  filter(n() == 3, all(issued > 0 & pre_cards > 0)) |>
  ungroup() |>
  summarise(rate = mean(log(cards / applied_for)), .by = c(gp, r, block_id, female, sc, sc_among_females, caste05, caste10))
m <- lm(rate ~ r + female + sc + sc_among_females + caste05 + caste10 + factor(block_id), s)
ref <- results |> filter(rule == "exact", group == "all", period == "2010-12", window == "after", outcome == "ratio")
stopifnot(nrow(ref) == 1, nobs(m) == 2184, abs(coef(m)["r"] - ref$estimate) < 1e-9)
