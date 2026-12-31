source("shared/models.R")
out <- "findings/f015_jaro/results"
raw <- readRDS("data/derived/raw.rds")
# Mirrors quota_spending R/utils.R and scripts/01_data/08_join_mnrega_up.R.
key <- function(d,b,p) {
  x <- stringi::stri_trans_general(paste(d,b,p),"Latin-ASCII")
  gsub("[[:punct:][:space:]]","",stringi::stri_trans_tolower(x))
}
admin <- raw$adm |> mutate(target=key(district,block,panchayat))
stopifnot(all(vapply(list(raw$a1,raw$a3,raw$a5,raw$works),
                     function(z) setequal(admin$state_key,z$state_key),logical(1))))
e <- raw$e |> mutate(origin=key(district,block,panchayat))
# Two neighbors are sufficient to diagnose both ties and the margin.
nearest <- function(m) {
  a <- max.col(-m,ties.method="first")
  pos <- cbind(seq_len(nrow(m)),a)
  best <- m[pos]
  m[pos] <- Inf
  b <- max.col(-m,ties.method="first")
  tibble(a,b,best,second=m[cbind(seq_len(nrow(m)),b)])
}
match_one <- function(d) {
  x <- filter(e,district==d)
  y <- filter(admin,district==d)
  m <- stringdist::stringdistmatrix(x$origin,y$target,method="jw",p=0,nthread=1)
  l <- nearest(m)
  r <- nearest(t(m))
  j <- l$a
  tibble(gp=x$gp,district=d,origin=x$origin,target=y$target[j],
         state_key=y$state_key[j],runner_up=y$state_key[l$b],
         distance=l$best,margin=l$second-l$best,
         reverse_gp=x$gp[r$a[j]],reverse_second=x$gp[r$b[j]],
         reverse_best=r$best[j],reverse_margin=r$second[j]-r$best[j])
}
z <- bind_rows(lapply(districts,match_one))
digits <- function(v) gsub("[^0-9]","",v)
# Keep the original two sequential duplicate filters distinct from reciprocal matching.
legacy <- z |> filter(distance<.1,margin>0) |> add_count(origin,name="left_n") |>
  filter(left_n==1) |> add_count(target,name="right_n") |> filter(right_n==1)
stopifnot(!anyDuplicated(legacy$gp),!anyDuplicated(legacy$state_key))
links <- z |> mutate(legacy=gp %in% legacy$gp,
  mutual=distance<.1 & margin>0 & reverse_gp==gp & reverse_margin>0,
  numeric_ok=digits(origin)=="" | digits(target)=="" | digits(origin)==digits(target),
  clear=mutual & numeric_ok & margin>=.01 & reverse_margin>=.01,
  wide=mutual & numeric_ok & margin>=.02 & reverse_margin>=.02) |>
  left_join(select(panel$e,gp,old=state_key,link,eligible,phase),by="gp",relationship="one-to-one")
stopifnot(nrow(links)==7012,!anyDuplicated(links$state_key[links$mutual]))
save_table(mutate(links,across(c(distance,margin,reverse_best,reverse_margin),~sprintf("%.17g",.x))),"candidates")
save_table(bind_rows(lapply(c("legacy","mutual","clear","wide"),function(method) {
  links |> filter(.data[[method]]) |> summarize(method=method,n=n(),usable=sum(eligible),
    agree=sum(old==state_key,na.rm=TRUE),redirected=sum(old!=state_key,na.rm=TRUE),
    added=sum(is.na(old)),.by=district)
})),"coverage")
saveRDS(links,"data/derived/jaro.rds")
