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

## ----define-ingredients-------------------------------------------------------
glp1_names <- c(
  "semaglutide",
  "exenatide",
  "liraglutide",
  "lixisenatide",
  "dulaglutide",
  "albiglutide",
  "tirzepatide"
)

glp1_names

## ----identify-ingredients, eval = FALSE---------------------------------------
# glp1_ingredients <- find_ingredients(glp1_names) |>
#   filter(tty == "IN") |>
#   distinct(
#     input,
#     ingredient_rxcui = rxcui,
#     ingredient_name = name,
#     ingredient_tty = tty
#   )
# 
# glp1_ingredients

## ----identify-ingredients-data, include = FALSE-------------------------------
glp1_ingredients <- read_rxref_example("glp1_ings.rds")

## ----identify-ingredients-output, echo = FALSE--------------------------------
glp1_ingredients

## ----show-product-ttys--------------------------------------------------------
product_ttys("default")

## ----expand-products, eval = FALSE--------------------------------------------
# glp1_products <- products_for_ingredients(
#   glp1_ingredients$ingredient_rxcui,
#   ttys = product_ttys("default"),
#   include_combos = TRUE,
#   concept_status = "active"
# )
# 
# glp1_products

## ----expand-products-data, include = FALSE------------------------------------
glp1_products <- read_rxref_example("glp1_prods.rds")

## ----expand-products-output, echo = FALSE-------------------------------------
glp1_products |>
  arrange(ingredient_rxcui, tty, name) |>
  head(30)

## ----inspect-product-ttys-----------------------------------------------------
glp1_products |>
  count(tty, sort = TRUE)

## ----inspect-combinations-----------------------------------------------------
glp1_products |>
  filter(n_ingredients > 1) |>
  select(ingredient_rxcui, product_rxcui, name, tty, n_ingredients) |>
  arrange(name) |>
  head(20)

## ----map-ndcs, eval = FALSE---------------------------------------------------
# glp1_ndc_map <- map_rxcui_to_ndc(
#   unique(glp1_products$product_rxcui),
#   history = "active",
#   status = "ACTIVE"
# )

## ----map-ndcs-data, include = FALSE-------------------------------------------
glp1_ndc_map <- read_rxref_example("glp1_ndc_map.rds")

## ----build-ndc-list-----------------------------------------------------------
glp1_ndcs <- glp1_ndc_map |>
  left_join(
    glp1_products,
    by = c("rxcui" = "product_rxcui")
  ) |>
  left_join(
    glp1_ingredients |>
      select(ingredient_rxcui, ingredient_name),
    by = "ingredient_rxcui"
  ) |>
  distinct(
    ingredient_rxcui,
    ingredient_name,
    product_rxcui = rxcui,
    ndc11,
    ndc_status,
    product_name = name,
    tty
  ) |>
  arrange(ingredient_name, product_rxcui, ndc11)

glp1_ndcs |>
  head(30)

## ----qc-counts----------------------------------------------------------------
glp1_ndcs |>
  group_by(ingredient_name) |>
  summarise(
    n_products = n_distinct(product_rxcui),
    n_ndcs = n_distinct(ndc11, na.rm = TRUE),
    .groups = "drop"
  ) |>
  arrange(ingredient_name)

## ----qc-unmapped--------------------------------------------------------------
glp1_products |>
  anti_join(
    glp1_ndcs |>
      filter(!is.na(ndc11)) |>
      distinct(product_rxcui),
    by = "product_rxcui"
  ) |>
  select(ingredient_rxcui, product_rxcui, name, tty, n_ingredients) |>
  arrange(name)

## ----shortcut-search, eval = FALSE--------------------------------------------
# glp1_ndcs_shortcut <- search_drug(
#   term = glp1_names,
#   return = "ndc",
#   ndc_status = "ACTIVE",
#   concept_status = "active"
# )
# 
# glp1_ndcs_shortcut

## ----shortcut-search-data, include = FALSE------------------------------------
glp1_ndcs_shortcut <- read_rxref_example("glp1_ndcs_search.rds") |>
  filter(ndc_status == "ACTIVE")

## ----shortcut-search-output, echo = FALSE-------------------------------------
glp1_ndcs_shortcut |>
  arrange(product_rxcui, ndc11) |>
  head(30)

## ----no-combinations, eval = FALSE--------------------------------------------
# glp1_products_single <- products_for_ingredients(
#   glp1_ingredients$ingredient_rxcui,
#   ttys = product_ttys("default"),
#   include_combos = FALSE,
#   concept_status = "active"
# )

## ----broader-ttys, eval = FALSE-----------------------------------------------
# glp1_products_extended <- products_for_ingredients(
#   glp1_ingredients$ingredient_rxcui,
#   ttys = product_ttys("extended_product"),
#   include_combos = TRUE,
#   concept_status = "active"
# )

## ----historical-products, eval = FALSE----------------------------------------
# glp1_products_historical <- products_for_ingredients(
#   glp1_ingredients$ingredient_rxcui,
#   ttys = product_ttys("default"),
#   include_combos = TRUE,
#   concept_status = "active_and_historical"
# )

## ----historical-ndcs, eval = FALSE--------------------------------------------
# glp1_ndcs_historical <- map_rxcui_to_ndc(
#   unique(glp1_products_historical$product_rxcui),
#   history = "all"
# )

