source("shared/io.R")
get_data <- function(folder) bind_rows(lapply(c("descriptive","models"),function(name) {
  read.csv(file.path("reproduction", folder, paste0(name, ".csv")))
}))
pub <- get_data("published")
result <- get_data("results")
key <- c("table","outcome","phase","subgroup")
x <- inner_join(pub,result,by=key,relationship="one-to-one")
stopifnot(nrow(pub)==152,nrow(x)==152,nrow(result)==152,all(is.finite(x$estimate)),all(x$se>0))
x <- mutate(x, id=paste0("t",table,"_",outcome,"_",phase,"_",subgroup),
            estimate_matches = round(estimate,digits)==published, uncertainty_matches = round(se,3)==paper_se,
            sample_matches = n==paper_n,
            uncertainty_type = case_when(table==1 ~ "SD", table==2 ~ "descriptive SE", TRUE ~ "council-clustered SE"))
save_table(x,"comparison")
base <- x |> transmute(target_id=id, paper_location=paste("Table",table),
  claim_or_series=paste(outcome,"phase",phase,subgroup),method="independent",release="rde_2018",
  source_script=ifelse(table<=3,"reproduction/describe.R","reproduction/fit.R"),
  command="./reproduction/run.sh",output_path="reproduction/results/comparison.csv",
  sample=ifelse(table %in% c(1,3),"one row per council","council-years"),
  units=case_when(table==1 ~ "share",table==3 ~ "difference in probability",table==6 ~ "projects per lakh",
                  table>=4 ~ "log points",TRUE ~ "levels"),
  published=paste(published,uncertainty_type,paper_se,"N",paper_n),
  observed=paste(signif(estimate,8),uncertainty_type,signif(se,8),"N",n),
  tolerance=paste(digits,"decimals for estimate, 3 for dispersion, exact N"),
  status=ifelse(estimate_matches & uncertainty_matches & sample_matches,"match","differs"),
  evidence=output_path,
  notes=case_when(table==1 ~ "Printed N may count repeated observations. One independent council here.",
                  table==3 ~ "All councils with both assignments, before linkage. Published repetition weights unknown.",
                  outcome=="demand" ~ "Household-month proxy. Annual distinct requests unavailable.",
                  table>=5 ~ "Completed plus ongoing/suspended. See category qualifications.",
                  TRUE ~ "Independently linked sample. See definitions."))
appendix <- tibble(target_id=c("appendix_A","appendix_B"),paper_location=c("Appendix A","Appendix B"),
                   claim_or_series=c("Full work taxonomy","Full district list"),method="independent",release="rde_2018",
                   status="not_attempted",notes="Only study districts and selected categories mapped in build.R and shared/io.R.")
base <- bind_rows(base,appendix)
original <- base |> mutate(method="as_deposited",source_script="",command="",output_path="",observed="",
                           status="blocked",evidence="reproduction/environment/native.txt",
                           notes="No original code or merged file located.")
ledger <- bind_rows(original,base) |> arrange(target_id,method)
out <- "reproduction"
save_table(ledger,"exhibits")
