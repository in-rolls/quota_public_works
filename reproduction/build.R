source("shared/io.R")
e <- bind_rows(lapply(districts, function(d) {
  path <- file.path(root, "data/up/dunning/by_district", paste0("Uttar Pradesh_panchayats_", d, ".dta"))
  x <- haven::read_dta(path)
  stopifnot(all(x$Districtname == d))
  transmute(x, district = Districtname, block = BlockName, panchayat = VillagePanchayatname,
            code = VillagePanchayatcode, r = female_reserved_10, prior = female_reserved_05,
            caste05 = caste_reserved_05, caste10 = caste_reserved_10, pop = Total_Population,
            female = Tot__population_Female / pop, sc = Scheduled_Caste_Population / pop,
            scf = Scheduled_Caste_Population_Femal / pop,
            sc_among_females = Scheduled_Caste_Population_Femal / Tot__population_Female)
})) |>
  mutate(gp = row_number(), phase = ifelse(district %in% phase1, 1, 2),
         block_id = paste(district, block), known = r %in% 0:1 & prior %in% 0:1,
         eligible = !is.na(sc) & !is.na(scf) & !is.na(female) & known & caste05 %in% 0:1 & caste10 %in% 0:1 & pop > 99 &
           between(female, 0, 1) & between(sc, 0, 1) & between(scf, 0, sc))
stopifnot(nrow(e) == 7012, !anyNA(e$gp))
read_admin <- function(i, columns) {
  file <- file.path(root, "data/mnrega", paste0("mnrega_r", i, ".parquet"))
  a <- arrow::open_dataset(file) |>
    filter(state == "UTTAR PRADESH", district %in% districts) |>
    select(state_key, all_of(keys), all_of(columns)) |> collect() |> arrange(state_key)
  stopifnot(!anyDuplicated(a$state_key))
  a
}
cols <- c(cards = "number_of_jobcards_issued", demand = "yearly_household",
          total = "x5_d_no_of_persondays_generated_total", women = "x5_e_no_of_persondays_generated_women",
          employed = "x4_d_no_of_hh_provided_employment_total", female_workers = "x4_e_emp_provided_no_of_women")
panel <- function(i, fields) {
  nm <- unlist(lapply(fields, function(x) paste0(x, "_", 2010:2012)), use.names = FALSE)
  x <- read_admin(i, nm)
  names(x)[match(nm, names(x))] <- unlist(lapply(names(fields), function(x) paste0(x, "_", 2010:2012)))
  x |> pivot_longer(-c(state_key, all_of(keys)), names_to = c(".value", "year"), names_pattern = "(.*)_(....)")
}
a1 <- panel(1, cols[1])
a3 <- panel(3, cols[2])
a5 <- panel(5, cols[3:6])
categories <- c(roads = "rural_connectivity", land = "land_development", flood = "flood_control_and_protection",
                drought = "drought_proofing", water = "water_conservation_and_water_harvesting",
                canals = "micro_irrigation_works",
                targeted = "provision_of_irrigation_facility_to_land_owned_by_sc_st_lr_or_iay_beneficiaries_small_or_marginal_farmers",
                drinking = "rural_drinking_water")
fields <- expand_grid(category = names(categories), stage = c("completed", "ongoing_suspended", "approved_not_in_progress"), year = 2011:2013) |>
  mutate(field = paste(categories[category], "in_lakhs", stage, year, sep = "_"))
a6 <- read_admin(6, fields$field)
# R6 stores a project count and lakh expenditure together in each raw cell.
works <- a6 |> pivot_longer(all_of(fields$field), names_to = "field", values_to = "cell") |>
  left_join(fields, by = "field", relationship = "many-to-one")
parts <- strsplit(trimws(works$cell), "[[:space:]]+")
stopifnot(all(is.na(works$cell) | lengths(parts) == 2L))
works$count <- as.numeric(vapply(parts, "[", character(1), 1))
works$cost <- as.numeric(vapply(parts, "[", character(1), 2))
stopifnot(all(is.na(works$cell) | (is.finite(works$count) & is.finite(works$cost))),
          all(works$count %% 1 == 0, na.rm = TRUE))
works <- works |> select(-field, -cell) |> pivot_wider(names_from = stage, values_from = c(count, cost)) |>
  mutate(projects = count_completed + count_ongoing_suspended, expense = cost_completed + cost_ongoing_suspended,
         all_projects = projects + count_approved_not_in_progress,
         all_cost = expense + cost_approved_not_in_progress)
base_keys <- c("state_key", keys)
adm <- bind_rows(lapply(list(a1, a3, a5, a6), function(x) distinct(x, across(all_of(base_keys))))) |>
  distinct() |> arrange(state_key)
stopifnot(!anyDuplicated(adm$state_key))
dir.create("data/derived", recursive = TRUE, showWarnings = FALSE)
saveRDS(list(e=e, a1=a1, a3=a3, a5=a5, works=works, adm=adm), "data/derived/raw.rds")
