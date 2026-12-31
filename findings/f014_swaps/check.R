source("shared/models.R")
out <- "findings/f014_swaps/results"
base <- read.csv("reproduction/results/models.csv")
# Adjacent pairs in a random within-block ordering are disjoint. Sample pairs
# globally so small blocks need not contribute at every error rate.
run <- function(i,custom=NULL) {
  set.seed(30100+i)
  k <- base[i,1:4]
  x <- sample_for(k$table,k$outcome,k$phase,k$subgroup)
  x$y <- if(k$table==6) x$value else log_positive(x$value)
  if (!is.null(custom)) x <- custom
  s <- x |> filter(is.finite(y),is.finite(sc_among_females)) |>
    group_by(gp) |> mutate(y=mean(y), early=mean(year==min(x$year)), late=mean(year==max(x$year))) |> slice_head(n=1) |>
    ungroup() |> arrange(block_id,gp)
  m <- lm(y ~ r + early + late + female + sc + sc_among_females + caste05 + caste10 + factor(block_id),s)
  b <- unname(coef(m)["r"])
  w <- resid(update(m,r ~ . - r))
  w <- w/sum(w^2)
  y <- s$y
  stopifnot(abs(sum(w*y)-b)<1e-7)
  n <- nrow(s)
  block <- as.integer(factor(s$block_id))
  sizes <- tabulate(block)
  left <- which(sequence(sizes)%%2==1 & sequence(sizes)<sizes[block])
  counts <- pmax(1,round(n*c(.01,.05,.10)/2))
  stopifnot(max(counts)<=length(left))
  draw <- function(j) {
    perm <- order(block,runif(n))
    l <- left[sample.int(length(left),max(counts))]
    a <- perm[l]
    z <- perm[l+1]
    if (j==1) {
      check <- s
      check$y[c(a,z)] <- y[c(z,a)]
      stopifnot(all(block[a]==block[z]),
                abs(coef(update(m,data=check))["r"]-b-sum((w[a]-w[z])*(y[z]-y[a])))<1e-7)
    }
    b+cumsum((w[a]-w[z])*(y[z]-y[a]))[counts]
  }
  draws <- vapply(1:500,draw,numeric(3))
  # A singleton block has zero identifying variation. Its deletion cannot
  # change the slope, even though its own dummy becomes unidentified.
  changes <- dfbeta(m)[,"r"]
  changes[sizes[block]==1] <- 0
  worst <- which.max(abs(changes))
  deleted <- unname(coef(update(m,data=s[-worst,]))["r"])
  stopifnot(all(is.finite(changes)),abs(deleted-b+changes[worst])<1e-6)
  bounds <- t(apply(draws,1,quantile,c(.025,.5,.975)))
  bind_cols(k,tibble(n,baseline=b,drop_min=b-max(changes),drop_max=b-min(changes),
                     target=c(.01,.05,.10),swapped=2*counts,
                     low=bounds[,1],middle=bounds[,2],high=bounds[,3],
                     sign_change=rowMeans(sign(draws)!=sign(b))))
}
res <- lapply(seq_len(nrow(base)),function(i) {message(i);run(i)})
save_table(bind_rows(res),"swaps")
pre <- arrow::read_parquet(file.path(root,"data/mnrega/mnrega_r1.parquet"),
                           col_select=c("state_key","number_of_jobcards_issued_2009")) |>
  rename(before=number_of_jobcards_issued_2009)
timing <- function(rule) {
  x <- sample_for(4,"cards",1,"all",rule) |>
    left_join(pre,by="state_key",relationship="many-to-one") |>
    group_by(gp) |> filter(n()==3,all(cards>0 & before>0)) |>
    mutate(y=log(cards)-log(before),growth=mean(y)) |> ungroup()
  q <- quantile(distinct(x,gp,growth)$growth,c(.01,.99))
  cases <- list(full=x,trim=filter(x,between(growth,q[1],q[2])),
                cap=mutate(x,y=pmin(q[2],pmax(q[1],growth))))
  bind_rows(lapply(cases,function(z) {
    fit <- fit_panel(z,z$y,"pooled")
    a <- run(1,z)
    stopifnot(abs(a$baseline-fit$estimate)<1e-7)
    mutate(a,rule,se=fit$se)
  }),.id="treatment")
}
t <- bind_rows(lapply(c("literal","exact","expanded"),timing))
stopifnot(all(t$n[t$rule=="exact" & t$treatment=="full"]==2184))
save_table(t,"timing")
