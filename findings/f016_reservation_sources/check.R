source("shared/models.R")
out <- "findings/f016_reservation_sources/results"
path <- "data/up/mnrega_elex_up_05_10.parquet"
file <- file.path(root,path)
url <- paste0("https://raw.githubusercontent.com/in-rolls/quota_spending/",
              "a75ec79c35e063bf65736eb44f02a9d083dd7443/",path)
valid <- function(p) file.size(p)==43140543 &&
  digest::digest(file=p,algo="sha256")=="14898f1460a0b298946e30d697f2f5f9ae6183985c4cb247e6b1056ac158f1c6"
if (!file.exists(file) && !nzchar(Sys.getenv("QUOTA_SPENDING"))) {
  tmp <- paste0(file,".part")
  stopifnot(system2("curl",c("-qfsSL","--retry","3","-o",shQuote(tmp),url))==0,
            valid(tmp),file.rename(tmp,file))
}
stopifnot(valid(file))
old <- arrow::read_parquet(file,col_select=c("key_2010","state_key","match_name.x","match_name.y",
             "women_reserved_2005","women_reserved_2010","dist_mnrega_match")) |>
  transmute(key_2010,stored=state_key,origin=match_name.x,stored_name=match_name.y,
            prior_alt=women_reserved_2005,r_alt=women_reserved_2010,dist_mnrega_match)
z <- readRDS("data/derived/jaro.rds")
a <- inner_join(old,readRDS("data/derived/raw.rds")$adm,by=c("stored"="state_key"),
                relationship="one-to-one")
stopifnot(!anyDuplicated(a$origin),!anyDuplicated(a$key_2010))
save_table(count(a,district),"stored")
# Shared election spelling tests outcome linkage. Shared outcome ID tests
# agreement on treatment even when the two election spellings differ.
paired <- z |> filter(!vctrs::vec_duplicate_detect(origin)) |>
  inner_join(a,by=c("origin","district"),relationship="one-to-one")
save_table(summarize(paired,shared=n(),both=sum(legacy),same=sum(legacy & stored==state_key),
                     n_clear=sum(clear),same_clear=sum(clear & stored==state_key),.by=district),"spelling")
audit <- z |> left_join(select(panel$e,gp,r,prior),by="gp",relationship="one-to-one")
audit$exact <- audit$link %in% c("literal","normalized")
audit$expanded <- !is.na(audit$old)
compare <- function(method) {
  u <- filter(audit,.data[[method]],eligible)
  if (method %in% c("exact","expanded")) u$state_key <- u$old
  m <- inner_join(u,old,by=c("state_key"="stored"),relationship="one-to-one") |>
    filter(!is.na(prior_alt),!is.na(r_alt))
  summarize(m,method,n=n(),different_05=sum(prior!=prior_alt),different_10=sum(r!=r_alt),
            different_either=sum(prior!=prior_alt | r!=r_alt),.by=phase)
}
save_table(bind_rows(lapply(c("exact","expanded","legacy","mutual","clear","wide"),compare)),"assignment")
# Require agreement on election spelling AND the destination. This restricts
# the sample without conditioning on agreement in the reservation variable.
same <- paired |> filter(legacy,stored==state_key) |>
  select(gp,state_key,prior_alt,r_alt,key_2010) |>
  inner_join(readRDS("data/derived/raw.rds")$e,by="gp",relationship="one-to-one") |>
  filter(eligible,!is.na(prior_alt),!is.na(r_alt))
save_table(summarize(same,n=n(),different05=sum(prior!=prior_alt),different10=sum(r!=r_alt),
                     both_differ=sum(prior!=prior_alt & r!=r_alt),.by=district),"same_destination")
pre <- arrow::read_parquet(file.path(root,"data/mnrega/mnrega_r1.parquet"),
                           col_select=c("state_key","number_of_jobcards_issued_2009")) |>
  rename(before=number_of_jobcards_issued_2009)
x <- inner_join(same,select(readRDS("data/derived/raw.rds")$a1,state_key,year,cards),
                by="state_key",relationship="one-to-many") |>
  left_join(pre,by="state_key",relationship="many-to-one") |>
  group_by(gp) |> filter(n()==3,all(cards>0 & before>0)) |> ungroup()
save_table(bind_rows(lapply(1:2,function(ph) {
  bind_rows(lapply(c("Dunning","returns"),function(source) {
    s <- filter(x,phase==ph)
    if (source=="returns") s$r <- as.numeric(s$r_alt)
    first <- fit_panel(s,log(s$before),"pooled")
    last <- fit_panel(s,log(s$cards),"pooled")
    delta <- fit_panel(s,log(s$cards)-log(s$before),"pooled")
    tibble(ph,source,n=delta$councils,before=first$estimate,after=last$estimate,
           change=delta$estimate,se=delta$se)
  }))
})),"same_timing")
labels <- arrow::read_parquet(file,col_select=c("key_2010","original_filename_2010","page_2010",
          "sr_no_2010","gp_reservation_status_2010","district_name_eng_2010",
          "block_name_eng_2010","gp_name_eng_2010"))
review <- same |> inner_join(labels,by="key_2010",relationship="one-to-one") |>
  filter(prior!=prior_alt | r!=r_alt) |>
  transmute(district,block,panchayat,code,prior,prior_alt,r,r_alt,
            original_filename_2010,page_index=page_2010,sr_no_2010,gp_reservation_status_2010,
            district_name_eng_2010,block_name_eng_2010,gp_name_eng_2010)
stopifnot(nrow(same)==890,nrow(review)==159,sum(review$r!=review$r_alt)==93,
          sum(review$prior!=review$prior_alt)==90)
save_table(review,"disagreements")
