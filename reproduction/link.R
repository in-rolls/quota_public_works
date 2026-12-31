source("shared/io.R")
raw <- readRDS("data/derived/raw.rds")
e <- raw$e
a <- raw$adm
# Block spelling variants are accepted only if at least five council names
# unique within their respective districts independently point to that pair.
bk <- function(x) {
  x |> transmute(district, b = norm(block), p = norm(panchayat)) |>
    filter(p != "", !vctrs::vec_duplicate_detect(pick(district, p)))
}
anchors <- inner_join(bk(e), bk(a), by = c("district","p"), relationship = "one-to-one") |>
  count(district, b.x, b.y, name = "anchors")
best <- anchors |> group_by(district, b.x) |> filter(anchors == max(anchors)) |> ungroup() |>
  filter(anchors >= 5, !vctrs::vec_duplicate_detect(pick(district,b.x)),
         !vctrs::vec_duplicate_detect(pick(district,b.y)))
blocks <- distinct(e, district, b.x = norm(block)) |>
  left_join(best, by = c("district","b.x")) |>
  mutate(b.y = ifelse(is.na(b.y), b.x, b.y))
stopifnot(!anyDuplicated(blocks[c("district","b.y")]))
save_table(blocks, "blocks")
e <- left_join(mutate(e,b.x=norm(block)), blocks, by=c("district","b.x"),relationship="many-to-one") |>
  mutate(bid = paste(district,b.y), p=norm(panchayat))
a <- mutate(a,bid=paste(district,norm(block)),p=norm(panchayat))
# Explicitly exclude duplicate names instead of allowing first-match tie breaking.
unique_names <- function(x) filter(x, p != "", !vctrs::vec_duplicate_detect(pick(bid,p)))
eu <- unique_names(e)
au <- unique_names(a)
pairs <- bind_rows(lapply(sort(intersect(eu$bid,au$bid)), function(k) {
  x <- eu[eu$bid == k,]
  y <- au[au$bid == k,]
  d <- as.matrix(stringdist::stringdistmatrix(x$p,y$p, method="lv",nthread=1))
  close <- which(d <= 2, arr.ind=TRUE)
  if (!nrow(close)) return(NULL)
  i <- close[,1]
  j <- close[,2]
  best <- d[close]
  row_second <- apply(d, 1, function(z) sort(z)[2])
  col_second <- apply(d, 2, function(z) sort(z)[2])
  tibble(gp=x$gp[i],state_key=y$state_key[j],distance=best,
         letters=pmin(nchar(x$p[i]),nchar(y$p[j])),
         margin=pmin(row_second[i],col_second[j])-best,
         exact_raw=toupper(trimws(x$block[i]))==toupper(trimws(y$block[j])) &
           toupper(trimws(x$panchayat[i]))==toupper(trimws(y$panchayat[j]))) |>
    filter(distance == 0 | (distance > 0 & margin >= 1 & letters >= 5 * distance))
}))
stopifnot(!anyDuplicated(pairs$gp),!anyDuplicated(pairs$state_key))
linked <- left_join(e,pairs,by="gp",relationship="one-to-one") |>
  mutate(link = case_when(exact_raw ~ "literal", distance==0 ~ "normalized",
                           distance==1 ~ "one_edit", distance==2 ~ "two_edits", TRUE ~ "none"))
flow <- linked |> summarize(n=n(), known2010=sum(r %in% 0:1), known_both=sum(known),
                            literal=sum(link=="literal" & r %in% 0:1),
                            exact=sum(distance==0,na.rm=TRUE),expanded=sum(!is.na(distance)),
                            usable=sum(distance==0 & eligible,na.rm=TRUE),
                            .by=c(phase,district))
save_table(flow,"linkage")
print(flow,width=120)
stopifnot(sum(flow$n)==7012)
# Do not link unmatched elections to each other via missing administrative IDs.
emp <- Reduce(function(x,y) full_join(x,y,by=c("state_key","year"),relationship="one-to-one"),
              lapply(list(raw$a1,raw$a3,raw$a5), function(x) select(x,-all_of(keys)))) |>
  mutate(men=total-women, year=as.integer(year))
stopifnot(!anyDuplicated(emp[c("state_key","year")]), !anyDuplicated(raw$works[c("state_key","year","category")]))
attach_e <- function(x) inner_join(x, linked, by="state_key",relationship="many-to-one",na_matches="never")
panel <- list(e=linked, employment=attach_e(emp), works=attach_e(raw$works))
saveRDS(panel,"data/derived/panel.rds")
