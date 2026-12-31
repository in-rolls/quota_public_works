source("shared/models.R")
out <- "findings/f013_matches/results"
base <- read.csv("reproduction/results/models.csv")
run <- function(i) {
  k <- base[i,1:4]
  x <- sample_for(k$table,k$outcome,k$phase,k$subgroup,"expanded")
  x$y <- if (k$table==6) x$value else log_positive(x$value)
  samples <- list(literal=filter(x,exact_raw),exact=filter(x,distance==0),
                  one_edit=filter(x,distance<=1),expanded=x)
  fits <- bind_rows(lapply(samples,function(z) fit_panel(z,z$y)),.id="rule")
  stopifnot(abs(fits$estimate[2]-base$estimate[i])<1e-8,
            abs(fits$se[2]-base$se[i])<1e-8, all(diff(fits$n)>=0))
  bind_cols(k,mutate(fits,shift_se=(estimate-estimate[2])/se[2]))
}
res <- parallel::mclapply(seq_len(nrow(base)),run,mc.cores=3,mc.preschedule=FALSE,mc.set.seed=FALSE)
stopifnot(all(vapply(res,is.data.frame,logical(1))))
save_table(bind_rows(res),"matches")
