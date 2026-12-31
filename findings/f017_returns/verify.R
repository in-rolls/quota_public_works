pages <- readRDS("data/derived/printed.rds") |>
  mutate(name=gsub("æ+","æ",name),token=gsub("æ+","æ",token),
    seat=case_when(token %in% c("ò®âû™ù½â«â","ò®âåºâçù¥â«â§âûù«â","ù¯â’æ•ã§âûù«â") ~ 0L,
                   token %in% c("³âùš¶âû","ò®âåºâçù¥â«â§âûù«â-³âùš¶âû","ù¯â’æ•ã§âûù«â-³âùš¶âû") ~ 1L))
now <- filter(targets,year==2010) |>
  left_join(pages,by=c("pdf","page","serial"="printed"),relationship="one-to-one")
then <- filter(targets,year==2005) |>
  left_join(select(now,gp,name),by="gp") |>
  left_join(pages,by=c("pdf","page"),relationship="many-to-many",suffix=c("_10","_05")) |>
  mutate(exact=name_10==name_05 & name_05!="",
         near=serial==printed & local==number &
           stringdist::stringdist(name_10,name_05,method="lv",nthread=1)<=1) |>
  group_by(gp) |> filter(if(any(exact)) exact else near) |> filter(n()==1) |> ungroup()
manual <- read.csv("findings/f017_returns/manual.csv")
extra <- filter(targets,year==2005,!gp %in% then$gp) |>
  inner_join(rename(manual,visual=seat),by=c("gp","page"),relationship="one-to-one") |>
  inner_join(pages,by=c("pdf","page","printed","number"),relationship="one-to-one")
stopifnot(nrow(extra)==6,all(extra$seat==extra$visual))
then <- bind_rows(then,mutate(extra,exact=FALSE))
# Keep the stored row locator and printed identifiers separate.
verified <- bind_rows(
  mutate(now,printed=serial,exact=NA),
  then) |>
  select(gp,district,year,pdf,page,serial,printed,local,number,dunning,returns,seat,exact) |>
  left_join(select(d,gp,block,panchayat),by="gp",relationship="many-to-one")
stopifnot(!anyDuplicated(verified[c("pdf","page","printed")]),
          !anyNA(verified$seat),all(now$seat==now$returns))
disputed <- filter(verified,dunning!=returns)
stopifnot(nrow(disputed)==183,sum(disputed$seat==disputed$returns)==181,
          all(filter(now,dunning!=returns,local!=number)$gp %in% then$gp[then$exact]))
save_table(disputed,"disputed")
stopifnot(nrow(verified)==1780,all(now$returns==now$seat))
save_table(filter(verified,local!=number | serial!=printed),"locators")
save_table(select(verified,-exact),"verified")
save_table(summarize(verified,read=n(),conflicts=sum(dunning!=returns),
                     supports_returns=sum(dunning!=returns & seat==returns),
                     supports_dunning=sum(dunning!=returns & seat==dunning),
                     changed_serial=sum(serial!=printed),.by=c(year,district)),"coverage")
# Change only the documented flags. Keep caste, demographics and job cards fixed.
updated <- disputed |> select(gp,year,seat) |>
  pivot_wider(names_from=year,values_from=seat,names_prefix="seat")
z <- left_join(x,updated,by="gp",relationship="many-to-one") |>
  mutate(new_r=coalesce(seat2010,r),new_prior=coalesce(seat2005,prior))
fits <- list()
for (ph in 1:2) for (method in c("Dunning","PDF")) for (group in c("all","reserved","open")) {
  s <- filter(z,phase==ph)
  if (method=="PDF") s <- mutate(s,r=new_r,prior=new_prior)
  if (group!="all") s <- filter(s,prior==as.integer(group=="reserved"))
  if (ph==2 && group!="all") next
  first <- fit_panel(s,log(s$before),"pooled")
  last <- fit_panel(s,log(s$cards),"pooled")
  delta <- fit_panel(s,log(s$cards)-log(s$before),"pooled")
  stopifnot(abs(last$estimate-first$estimate-delta$estimate)<1e-8)
  fits[[length(fits)+1]] <- tibble(ph,method,group,n=delta$councils,before=first$estimate,
             after=last$estimate,change=delta$estimate,se=delta$se)
}
save_table(bind_rows(fits),"timing")
