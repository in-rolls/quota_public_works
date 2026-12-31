source("shared/models.R")
out <- "findings/f001_card_timing/results"
pre <- arrow::read_parquet(file.path(root,"data/mnrega/mnrega_r1.parquet"),
                           col_select = c("state_key","number_of_jobcards_issued_2009")) |>
  rename(before = number_of_jobcards_issued_2009)
stopifnot(!anyDuplicated(pre$state_key))
rows <- list()
for (rule in c("exact","expanded")) for (ph in 1:2) for (g in groups) {
  x <- sample_for(4,"cards",ph,g,rule) |>
    left_join(pre, by = "state_key", relationship = "many-to-one") |>
    group_by(gp) |> filter(n() == 3, all(cards > 0 & before > 0)) |> ungroup()
  for (window in c("2010-2012","2011-2012")) {
    s <- if (window == "2010-2012") x else filter(x,year > 2010)
    first <- fit_panel(s, log(s$before), "pooled")
    later <- fit_panel(s, log(s$cards), "pooled")
    change <- fit_panel(s, log(s$cards) - log(s$before), "pooled")
    # Collapsing a balanced panel to one change per GP gives the same slope.
    one <- s |> summarize(d = mean(log(cards)) - log(first(before)),
                          .by = c(gp,block_id,r,female,sc,sc_among_females,caste05,caste10))
    m <- lm(d ~ r + female + sc + sc_among_females + caste05 + caste10 + factor(block_id),one)
    stopifnot(abs(coef(m)["r"] - change$estimate) < 1e-8,
              abs(later$estimate - first$estimate - change$estimate) < 1e-8)
    rows[[length(rows)+1]] <- tibble(rule,phase=ph,subgroup=g,window,gps=nrow(one),
      pre=first$estimate,pre_se=first$se,post=later$estimate,post_se=later$se,
      difference=change$estimate,se=change$se,pre_unreserved=mean(s$before[s$r==0]),
      post_unreserved=mean(s$cards[s$r==0]))
  }
}
tab <- bind_rows(rows)
z <- filter(tab,phase==1,subgroup=="all",window=="2010-2012",rule=="exact")
stopifnot(nrow(z)==1,z$pre > .025,z$post > .025,abs(z$difference)<.005)
save_table(tab,"timing")
# Stress the phase I comparison with separate unadjusted block comparisons and
# with each district left out. Keep the same positive balanced sample.
a <- sample_for(4,"cards",1,"all") |>
  left_join(pre, by="state_key",relationship="many-to-one") |>
  group_by(gp) |> filter(n()==3,all(cards>0 & before>0)) |> ungroup() |>
  mutate(change=log(cards)-log(before))
omit <- bind_rows(lapply(c("none",phase1),function(id) {
  s <- filter(a,district!=id)
  m <- feols(change ~ r+female+sc+sc_among_females+caste05+caste10 | block_id+year,
             s,vcov=~block_id,fixef.rm="none")
  tibble(omitted=id,b=coef(m)["r"],block_se=se(m)["r"],n=nrow(s))
}))
block <- a |> group_by(block_id) |> filter(n_distinct(r)==2) |>
  summarize(gap=mean(change[r==1])-mean(change[r==0]),gps=n_distinct(gp))
stopifnot(abs(omit$b[1]-z$difference)<1e-9)
save_table(omit,"district_omissions")
save_table(summarize(block,blocks=n(),equal_block_gap=mean(gap),median=median(gap),
                     negative=sum(gap<0),positive=sum(gap>0)),"block_gaps")
flow <- filter(panel$e,eligible,distance==0) |>
  left_join(pre,by="state_key",relationship="many-to-one") |>
  summarize(councils=n(),missing=sum(is.na(before)),zero=sum(before==0,na.rm=TRUE),
            positive=sum(before>0,na.rm=TRUE),.by=c(phase,district))
save_table(flow,"baseline_coverage")
# Retain zero reports only in a separate levels comparison. All-zero districts
# may reflect missing coverage, so do not treat this as a corrected estimate.
full <- sample_for(4,"cards",1,"all") |>
  left_join(pre,by="state_key",relationship="many-to-one")
level <- bind_rows(lapply(c("all","positive_districts"), function(case) {
  s <- if (case=="all") full else filter(full,district!="CHITRAKOOT")
  bind_cols(tibble(sample=case),fit_panel(s,s$cards-s$before,"pooled"))
}))
save_table(level,"levels")
