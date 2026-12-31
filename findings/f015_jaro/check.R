source("findings/f015_jaro/links.R")
base <- read.csv("reproduction/results/models.csv")
emp <- Reduce(function(x,y) full_join(x,y,by=c("state_key","year"),relationship="one-to-one"),
              lapply(list(raw$a1,raw$a3,raw$a5),function(x) select(x,-all_of(keys)))) |>
  mutate(men=total-women,year=as.integer(year))
pre <- arrow::read_parquet(file.path(root,"data/mnrega/mnrega_r1.parquet"),
                           col_select=c("state_key","number_of_jobcards_issued_2009")) |>
  rename(before=number_of_jobcards_issued_2009)
timing <- list()
fits <- list()
for (rule in c("legacy","mutual","clear","wide")) {
  assigned <- links |> filter(.data[[rule]]) |> select(gp,state_key) |>
    inner_join(raw$e,by="gp",relationship="one-to-one")
  attach_e <- function(x) inner_join(x,assigned,by="state_key",relationship="many-to-one")
  panel$employment <- attach_e(emp)
  panel$works <- attach_e(raw$works)
  x <- sample_for(4,"cards",1,"all","expanded") |>
    left_join(pre,by="state_key",relationship="many-to-one") |>
    group_by(gp) |> filter(n()==3,all(cards>0 & before>0)) |> ungroup()
  a <- fit_panel(x,log(x$before),"pooled")
  b <- fit_panel(x,log(x$cards),"pooled")
  delta <- fit_panel(x,log(x$cards)-log(x$before),"pooled")
  stopifnot(abs(b$estimate-a$estimate-delta$estimate)<1e-8)
  timing[[rule]] <- tibble(rule,councils=a$councils,before=a$estimate,after=b$estimate,
                          change=delta$estimate,se=delta$se)
  save_table(bind_rows(timing),"timing")
  if (!rule %in% c("legacy","clear")) next
  run <- function(i) {
    k <- base[i,1:4]
    s <- sample_for(k$table,k$outcome,k$phase,k$subgroup,"expanded")
    y <- if(k$table==6) s$value else log_positive(s$value)
    fit <- tryCatch(fit_panel(s,y),error=function(e) {
      message(i," ",conditionMessage(e))
      tibble(estimate=NA_real_,se=NA_real_,error=conditionMessage(e))
    })
    bind_cols(k,tibble(rule,baseline=base$estimate[i],baseline_se=base$se[i]),fit)
  }
  results <- parallel::mclapply(seq_len(nrow(base)),run,mc.cores=4,mc.preschedule=FALSE,mc.set.seed=FALSE)
  stopifnot(all(vapply(results,is.data.frame,logical(1))))
  fits[[rule]] <- bind_rows(results)
  save_table(bind_rows(fits),"estimates")
}
stopifnot(nrow(bind_rows(fits))==216)
x <- bind_rows(fits)
failed <- filter(x,!is.finite(estimate) | !is.finite(se))
stopifnot(nrow(failed)==2,all(failed$outcome=="men" & failed$phase==1 &
          failed$subgroup=="reserved" & grepl("singular",failed$error)))
