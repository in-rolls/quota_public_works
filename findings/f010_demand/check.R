source("shared/models.R")
out <- "findings/f010_demand/results"
desc <- read.csv("reproduction/published/descriptive.csv")
rows <- list()
for (ph in 1:2) {
  x <- sample_for(4,"demand",ph,"all")
  for (v in 0:1) {
    a <- filter(x,r==v)
    paper <- filter(desc, outcome=="demand",phase==ph, subgroup==c("unreserved","reserved")[v+1])
    rows[[length(rows)+1]] <- tibble(phase=ph,reserved=v,n=nrow(a),published=paper$published,
       household_months=mean(a$demand),employed_hh=mean(a$employed),cards=mean(a$cards),
       over_cards=sum(a$demand>a$cards), employed_over_cards=sum(a$employed>a$cards))
  }
}
x <- bind_rows(rows)
stopifnot(nrow(x)==4,all(x$household_months>2*x$published),
          all(x$over_cards>x$employed_over_cards))
save_table(x,"units")
