source("shared/models.R")
out <- "findings/f007_assignment/results"
# Table 3 is a comparison of proportions. Test balance separately for each phase
# before and after restricting the sample to the reconstructed panel.
rows <- list()
for (ph in 1:2) for (frame in c("known","eligible","exact","expanded")) {
  s <- filter(panel$e,phase==ph,known)
  if (frame!="known") s <- filter(s,eligible)
  if (frame=="exact") s <- filter(s,distance==0)
  if (frame=="expanded") s <- filter(s,link!="none")
  m <- feols(r~prior,s,vcov=~gp)
  x <- tibble(phase=ph,frame, n=nrow(s),share=mean(s$r),prior_slope=coef(m)["prior"],
              se=se(m)["prior"],prior_p=pvalue(m)["prior"])
  if (frame!="known") {
    z <- feols(r~prior+log(pop)+female+sc+sc_among_females+caste05+caste10 | block_id,
               s,vcov=~gp,fixef.rm="none")
    w <- wald(z,keep="log\\(pop\\)|female|^sc",print=FALSE)
    x$population <- coef(z)["log(pop)"]
    x$population_se <- se(z)["log(pop)"]
    x$joint_demographics_p <- w$p
    x$joint_df <- w$df1
  }
  rows[[length(rows)+1]] <- x
}
tab <- bind_rows(rows)
stopifnot(sum(tab$n[tab$frame=="known"])==6942,all(tab$joint_df[tab$frame!="known"]==4),
          all(tab$prior_p[tab$frame=="known"]>.1))
save_table(tab,"balance")
checks <- bind_rows(lapply(1:2,function(ph) {
  d <- filter(panel$e,eligible,phase==ph)
  z <- feols(r~prior+log(pop)+female+sc+sc_among_females+caste05+caste10 | block_id,
             d,vcov=~block_id,fixef.rm="none")
  reduced <- feols(r~prior+log(pop)+female+sc+caste05+caste10 | block_id,
                   d,vcov=~block_id,fixef.rm="none")
  tibble(phase=ph,blocks=n_distinct(d$block_id),cor_sc=cor(d$sc,d$sc_among_females),
         block_p=wald(z,keep="log\\(pop\\)|female|^sc",print=FALSE)$p,
         reduced_p=wald(reduced,keep="log\\(pop\\)|female|^sc",print=FALSE)$p)
}))
save_table(checks,"block_inference")
