source("shared/models.R")
pub <- read.csv("reproduction/published/descriptive.csv")
summarize_cell <- function(i) {
  cell <- pub[i,]
  ph <- cell$phase
  name <- cell$outcome
  if (cell$table == 3) {
    x <- filter(panel$e, phase == ph, known)
    fit <- feols(r ~ prior, x, vcov = ~gp)
    stopifnot(abs(diff(tapply(x$r,x$prior,mean)) - coef(fit)[2]) < 1e-10)
    return(tibble(estimate = unname(coef(fit)[2]),se = unname(se(fit)[2]),n = nrow(x)))
  }
  if (cell$table == 1) {
    x <- filter(panel$e, phase == ph, eligible, distance == 0)
    z <- x[[name]]
  } else {
    x <- sample_for(if (name %in% works_names) 5 else 4, name, ph, "all")
    z <- x$value[x$r == as.integer(cell$subgroup == "reserved")]
  }
  z <- z[is.finite(z)]
  tibble(estimate = mean(z), se = if (cell$table == 1) sd(z) else sd(z)/sqrt(length(z)),n=length(z))
}
desc <- bind_cols(pub[1:4],bind_rows(lapply(seq_len(nrow(pub)),summarize_cell)))
save_table(desc,"descriptive")
key_flow <- panel$e |> summarize(councils=n(), known=sum(known), usable=sum(eligible),
                                 exact=sum(distance==0,na.rm=TRUE),
                                 retained=sum(distance==0 & eligible,na.rm=TRUE),.by=c(phase,r))
save_table(key_flow,"retention")
stopifnot(!anyDuplicated(panel$e$code), !anyNA(panel$e$eligible),sum(key_flow$retained) == 3559L)
