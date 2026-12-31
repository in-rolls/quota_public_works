source("shared/models.R")
out <- "findings/f013_matches/results"
tab <- read.csv(file.path(out,"matches.csv"))
# Follow up every ratio with a shift larger than one baseline standard error.
keys <- filter(tab,table==6,rule=="expanded",abs(shift_se)>1)
run_joint <- function(i) {
  k <- keys[i,1:4]
  s <- sample_for(6,k$outcome,k$phase,k$subgroup,"expanded") |>
    filter(is.finite(value),is.finite(sc_among_females))
  q <- unname(quantile(s$value[s$distance==0],.99))
  bind_rows(lapply(c("exact","expanded"),function(rule) {
    z <- if (rule=="exact") filter(s,distance==0) else s
    m <- fit_panel(z,pmin(z$value,q))
    raw <- tab$estimate[tab$table==6 & tab$outcome==k$outcome & tab$phase==k$phase &
                        tab$subgroup==k$subgroup & tab$rule==rule]
    stopifnot(length(raw)==1)
    bind_cols(k,tibble(rule,q,raw,affected=sum(z$value>q),added_above=sum(z$value>q & z$distance>0)),m)
  }))
}
stopifnot(nrow(keys)==8)
save_table(bind_rows(lapply(seq_len(nrow(keys)),run_joint)),"joint")
