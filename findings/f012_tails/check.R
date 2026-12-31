source("shared/models.R")
out <- "findings/f012_tails/results"
base <- read.csv("reproduction/results/models.csv")
diagnose <- function(v) {
  v <- sort(v[is.finite(v)], decreasing=TRUE)
  tibble(n=length(v), zero=sum(v==0), minimum=min(v), median=median(v),
         p99=unname(quantile(v,.99)), maximum=max(v),
         max_over_median=if (median(v)>0) max(v)/median(v) else NA_real_,
         skew=e1071::skewness(v,type=1), excess=e1071::kurtosis(v,type=1),
         top_share=sum(head(v,ceiling(length(v)/100)))/sum(v))
}
run <- function(i) {
  k <- base[i,1:4]
  x <- sample_for(k$table,k$outcome,k$phase,k$subgroup)
  ratio <- k$table==6
  x$y <- if (ratio) x$value else log_positive(x$value)
  s <- filter(x,is.finite(y),is.finite(sc_among_females))
  stopifnot(nrow(s)==base$n[i])
  stats <- bind_rows(raw=diagnose(x$value), included=diagnose(s$value),
                     expense=if (ratio) diagnose(s$expense), .id="measure")
  fit <- function(rule,z,y=z$y,threshold=NA_real_,affected=0L) {
    bind_cols(tibble(rule,threshold,affected),fit_panel(z,y))
  }
  rows <- list(fit("baseline",s))
  for (p in c(.995,.99,.95)) {
    q <- unname(quantile(s$y,p))
    a <- sum(s$y>q)
    rows[[length(rows)+1]] <- fit(paste0("cap",100*p),s,pmin(s$y,q),q,a)
    if (p==.99) rows[[length(rows)+1]] <- fit("drop99",filter(s,y<=q),threshold=q,affected=a)
  }
  if (ratio) {
    q <- unname(quantile(s$expense,.01))
    rows[[6]] <- fit("drop_low_spend",filter(s,expense>=q),threshold=q,affected=sum(s$expense<q))
  } else {
    rows[[6]] <- fit("log1p",x,log1p(x$value),affected=sum(x$value==0,na.rm=TRUE))
  }
  fits <- bind_rows(rows) |> mutate(delta=estimate-first(estimate), shift_se=delta/first(se))
  stopifnot(abs(fits$estimate[1]-base$estimate[i])<1e-8,abs(fits$se[1]-base$se[i])<1e-8)
  list(stats=bind_cols(k,stats),fits=bind_cols(k,fits))
}
res <- parallel::mclapply(seq_len(nrow(base)),run,mc.cores=4,mc.preschedule=FALSE,mc.set.seed=FALSE)
stopifnot(all(vapply(res,function(x) is.list(x) && length(x)==2,logical(1))))
save_table(bind_rows(lapply(res, "[[", "stats")),"tails")
save_table(bind_rows(lapply(res, "[[", "fits")),"sensitivity")
