## ----setup, include = FALSE---------------------------------------------------
knitr::opts_chunk$set(
  collapse = TRUE,
  comment = "#>"
)

library(rxref)
library(dplyr)

read_rxref_example <- function(file) {
  path <- system.file("extdata", file, package = "rxref")

  if (!nzchar(path)) {
    stop(
      "The example data file '", file, "' was not found. ",
      "You may need to reinstall rxref to restore the bundled vignette data."
    )
  }

  readRDS(path)
}

## ----define-------------------------------------------------------------------
beta_blocker_names <- c(
  "acebutolol",
  "atenolol",
  "betaxolol",
  "bisoprolol",
  "carvedilol",
  "labetalol",
  "metoprolol",
  "nadolol",
  "nebivolol",
  "penbutolol",
  "pindolol",
  "propranolol",
  "sotalol",
  "timolol"
)

beta_blocker_names

## ----resolve, eval = FALSE----------------------------------------------------
# bb_ingredients <- find_ingredients(beta_blocker_names) |>
#   filter(tty == "IN") |>
#   distinct(
#     input,
#     ingredient_rxcui = rxcui,
#     ingredient_name = name,
#     ingredient_tty = tty
#   )
# 
# bb_ingredients

## ----resolve-data, include = FALSE--------------------------------------------
bb_ingredients <- read_rxref_example("bb_ingredients.rds")

## ----resolve-output, echo = FALSE---------------------------------------------
bb_ingredients

## ----expand, eval = FALSE-----------------------------------------------------
# bb_products <- products_for_ingredients(
#   bb_ingredients$ingredient_rxcui,
#   ttys = product_ttys("default"),
#   include_combos = TRUE,
#   concept_status = "active"
# ) |>
#   # rejoin the ingredients list so you know what maps to what
#   left_join(bb_ingredients, by = "ingredient_rxcui")
# 
# bb_products

## ----expand-data, include = FALSE---------------------------------------------
bb_products <- read_rxref_example("bb_products.rds")

## ----expand-output, echo = FALSE----------------------------------------------
bb_products |>
  arrange(ingredient_name, tty, name) |>
  head(30)

## ----inspect-routes, eval = FALSE---------------------------------------------
# bb_attributes <- get_clinical_attributes(
#   unique(bb_products$product_rxcui)
# ) |>
#   rename(product_rxcui = rxcui)
# 
# bb_attributes

## ----inspect-routes-data, include = FALSE-------------------------------------
bb_attributes <- read_rxref_example("bb_attrs.rds")

## ----inspect-routes-output----------------------------------------------------
bb_attributes |>
  count(route, dose_form_group, sort = TRUE)

## ----inspect-nonoral----------------------------------------------------------
bb_products |>
  left_join(
    bb_attributes |>
      select(product_rxcui, route, dose_form, dose_form_group),
    by = "product_rxcui"
  ) |>
  filter(is.na(route) | route != "ORAL") |>
  select(
    ingredient_name,
    product_rxcui,
    name,
    tty,
    route,
    dose_form,
    dose_form_group
  ) |>
  arrange(ingredient_name, route, name) |>
  head(30)

## ----filter, eval = FALSE-----------------------------------------------------
# bb_oral_products <- bb_products |>
#   filter_products_by_route(route = "ORAL")
# 
# bb_oral_products

## ----filter-data, include = FALSE---------------------------------------------
bb_oral_products <- read_rxref_example("bb_oral_products.rds")

## ----filter-output, echo = FALSE----------------------------------------------
bb_oral_products |>
  arrange(ingredient_name, tty, name) |>
  head(30)

## ----filter-summary-----------------------------------------------------------
bb_oral_products |>
  count(route, dose_form_group, sort = TRUE)

## ----map, eval = FALSE--------------------------------------------------------
# bb_oral_ndc_map <- map_rxcui_to_ndc(
#   unique(bb_oral_products$product_rxcui),
#   history = "active",
#   status = "ACTIVE"
# )
# 
# bb_oral_ndcs <- bb_oral_ndc_map |>
#   left_join(
#     bb_oral_products,
#     by = c("rxcui" = "product_rxcui")
#   ) |>
#   rename(product_rxcui = rxcui) |>
#   distinct()
# 
# bb_oral_ndcs

## ----map-data, include = FALSE------------------------------------------------
bb_oral_ndcs <- read_rxref_example("bb_oral_ndcs.rds")

## ----map-output, echo = FALSE-------------------------------------------------
bb_oral_ndcs |>
  select(
    ingredient_name,
    product_rxcui,
    name,
    tty,
    route,
    dose_form,
    ndc11,
    ndc_status
  ) |>
  arrange(ingredient_name, product_rxcui, ndc11) |>
  head(30)

## ----qc-routes----------------------------------------------------------------
bb_oral_products |>
  count(route, dose_form_group, sort = TRUE)

## ----qc-nonoral-names---------------------------------------------------------
bb_oral_products |>
  filter(grepl(
    "Injection|Injectable|Ophthalmic|Topical|Transdermal|Nasal|Inhalation",
    name,
    ignore.case = TRUE
  )) |>
  select(
    ingredient_name,
    product_rxcui,
    name,
    tty,
    route,
    dose_form
  )

## ----qc-combinations----------------------------------------------------------
bb_oral_products |>
  filter(n_ingredients > 1) |>
  select(
    ingredient_name,
    product_rxcui,
    name,
    tty,
    n_ingredients,
    route,
    dose_form
  ) |>
  arrange(ingredient_name, name)

## ----qc-without-ndcs----------------------------------------------------------
bb_oral_products |>
  anti_join(
    bb_oral_ndcs |>
      filter(!is.na(ndc11)) |>
      distinct(product_rxcui),
    by = "product_rxcui"
  ) |>
  select(
    ingredient_name,
    product_rxcui,
    name,
    tty,
    route,
    dose_form
  ) |>
  arrange(ingredient_name, name)

## ----qc-counts----------------------------------------------------------------
bb_oral_ndcs |>
  group_by(ingredient_name) |>
  summarise(
    n_products = n_distinct(product_rxcui),
    n_ndcs = n_distinct(ndc11, na.rm = TRUE),
    .groups = "drop"
  ) |>
  arrange(ingredient_name)

## ----shortcut, eval = FALSE---------------------------------------------------
# bb_oral <- search_drug(
#   beta_blocker_names,
#   return = "both",
#   route = "ORAL",
#   ndc_status = "ACTIVE",
#   include_combos = TRUE,
#   concept_status = "active"
# )
# 
# bb_oral$products
# bb_oral$ndcs

## ----shortcut-data, include = FALSE-------------------------------------------
bb_oral <- read_rxref_example("bb_oral_both_search.rds")

## ----shortcut-names-----------------------------------------------------------
names(bb_oral)

## ----shortcut-products--------------------------------------------------------
bb_oral$products |>
  arrange(ingredient_rxcui, tty, name) |>
  head(20)

## ----shortcut-ndcs------------------------------------------------------------
bb_oral$ndcs |>
  arrange(ingredient_rxcui, product_rxcui, ndc11) |>
  head(20)

## ----direct-route-filter, eval = FALSE----------------------------------------
# bb_oral_products_direct <- products_for_ingredients(
#   bb_ingredients$ingredient_rxcui,
#   ttys = product_ttys("default"),
#   route = "ORAL",
#   include_combos = TRUE,
#   concept_status = "active"
# )

## ----exclude-combinations, eval = FALSE---------------------------------------
# bb_oral_single_products <- products_for_ingredients(
#   bb_ingredients$ingredient_rxcui,
#   ttys = product_ttys("default"),
#   route = "ORAL",
#   include_combos = FALSE,
#   concept_status = "active"
# )

## ----historical-products, eval = FALSE----------------------------------------
# bb_products_historical <- products_for_ingredients(
#   bb_ingredients$ingredient_rxcui,
#   ttys = product_ttys("default"),
#   include_combos = TRUE,
#   concept_status = "active_and_historical"
# )
# 
# bb_oral_products_historical <- bb_products_historical |>
#   filter_products_by_route(route = "ORAL")

## ----historical-ndcs, eval = FALSE--------------------------------------------
# bb_oral_ndcs_historical <- map_rxcui_to_ndc(
#   unique(bb_oral_products_historical$product_rxcui),
#   history = "all"
# )

