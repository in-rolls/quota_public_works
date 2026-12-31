source("shared/models.R")
out <- "findings/f011_leader_identity/results"
# Even perfect classification of assignment would not identify leader continuity.
u <- arrow::read_parquet(file.path(root,"data/up/up_05_10.parquet"),
     col_select=c("district_name_eng_2010","block_name_eng_2010","gp_name_eng_2010",
                  "women_reserved_2010","women_reserved_2005","winner_woman_2010",
                  "winner_woman_2005","elected_sarpanch_name_eng_2010","elected_sarpanch_name_eng_2005"))
a <- transmute(u,di=norm(district_name_eng_2010),bl=norm(block_name_eng_2010),gpname=norm(gp_name_eng_2010),
               alt=women_reserved_2010,prev=women_reserved_2005,w=winner_woman_2010,w0=winner_woman_2005,
               current=norm(elected_sarpanch_name_eng_2010),old=norm(elected_sarpanch_name_eng_2005))
b <- panel$e |> mutate(di=norm(district),bl=norm(block),gpname=norm(panchayat))
k <- c("di","bl","gpname")
unique_key <- function(d) filter(d, di!="",bl!="",gpname!="",!vctrs::vec_duplicate_detect(pick(all_of(k))))
matched <- inner_join(filter(unique_key(b),known),unique_key(a),by=k,relationship="one-to-one")
audit <- matched |> summarize(n=n(),disagree05=sum(prior!=prev),disagree10=sum(r!=alt),
                             agreed_twice=sum(r==1 & prior==1 & alt==1 & prev==1),
                             open_both_sources=sum(r==0 & alt==0 & !is.na(w)),
                             women_in_open=sum(r==0 & alt==0 & w==1,na.rm=TRUE),.by=phase)
names_check <- matched |> filter(r==1,prior==1,alt==1,prev==1, current!="",old!="") |>
  summarize(n=n(),same=sum(current==old),near=sum(stringdist::stringdist(current,old,method="lv")<=2),.by=phase)
stopifnot(sum(audit$women_in_open)>0,all(names_check$near < names_check$n))
save_table(audit,"assignments")
save_table(names_check,"name_comparison")
