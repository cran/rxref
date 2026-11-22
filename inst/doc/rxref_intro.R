## ----setup, include = FALSE---------------------------------------------------
knitr::opts_chunk$set(
  collapse = TRUE,
  comment = "#>",
  eval = FALSE
)

## ----install-cran-------------------------------------------------------------
# install.packages("rxref")

## ----install-dev--------------------------------------------------------------
# # install.packages("pak")
# # pak::pak("ssmithm/rxref")

## ----pkg-load-----------------------------------------------------------------
# library(rxref)
# library(dplyr)

## ----resolve------------------------------------------------------------------
# resolve(c(
#   "metformin 500 mg tablet",
#   "00093-1048-01",
#   "860975"
# ))

## ----get-props----------------------------------------------------------------
# ids <- c("860975", "860976")
# 
# get_properties(ids)

## ----find-ings----------------------------------------------------------------
# find_ingredients(c("metformin", "semaglutide", "lisinopril"))

## ----ingredient-table---------------------------------------------------------
# ingredients <- find_ingredients(c("metformin", "semaglutide")) |>
#   filter(tty == "IN") |>
#   distinct(
#     ingredient_rxcui = rxcui,
#     ingredient_name = name
#   )
# 
# ingredients

## ----products-for-ingredients-------------------------------------------------
# products <- products_for_ingredients(
#   ingredients$ingredient_rxcui
# )
# 
# products

## ----product-ttys-------------------------------------------------------------
# product_ttys("default")
# product_ttys("extended_product")
# product_ttys("extended")

## ----tty-catalogue------------------------------------------------------------
# tty_catalogue()

## ----extended-products--------------------------------------------------------
# products_extended <- products_for_ingredients(
#   ingredients$ingredient_rxcui,
#   ttys = product_ttys("extended_product")
# )
# 
# products_extended

## ----clinical-attributes------------------------------------------------------
# attrs <- get_clinical_attributes(products$product_rxcui)
# 
# attrs

## ----summarize-routes---------------------------------------------------------
# attrs |>
#   count(route, dose_form_group, sort = TRUE)

## ----inspect-combinations-----------------------------------------------------
# attrs |>
#   filter(ingredient_count > 1)

## ----filter-route-------------------------------------------------------------
# oral_products <- products |>
#   filter_products_by_route(route = "ORAL")
# 
# oral_products

## ----products-route-direct----------------------------------------------------
# oral_products <- products_for_ingredients(
#   ingredients$ingredient_rxcui,
#   route = "ORAL"
# )

## ----ndc-to-rxcui-------------------------------------------------------------
# map_ndc_to_rxcui(c(
#   "00093-1048-01",
#   "00093-1048-10"
# ))

## ----rxcui-to-ndc-------------------------------------------------------------
# ndcs <- map_rxcui_to_ndc(
#   oral_products$product_rxcui,
#   status = "ACTIVE"
# )
# 
# ndcs

## ----search-products----------------------------------------------------------
# search_drug(
#   term = "metformin",
#   return = "rxcui",
#   route = "ORAL"
# )

## ----search-ndcs--------------------------------------------------------------
# search_drug(
#   term = "metformin",
#   return = "ndc",
#   route = "ORAL",
#   ndc_status = "ACTIVE"
# )

## ----search-both--------------------------------------------------------------
# metformin <- search_drug(
#   term = "metformin",
#   return = "both",
#   route = "ORAL",
#   ndc_status = "ACTIVE"
# )
# 
# metformin$products
# metformin$ndcs

## ----historical-products------------------------------------------------------
# products_historical <- products_for_ingredients(
#   ingredients$ingredient_rxcui,
#   concept_status = "active_and_historical"
# )
# 
# products_historical

## ----historical-ndcs----------------------------------------------------------
# ndcs_historical <- map_rxcui_to_ndc(
#   products_historical$product_rxcui,
#   history = "all"
# )
# 
# ndcs_historical

## ----rxclass-source-specific--------------------------------------------------
# get_atc("metformin", by = "name")
# get_epc("metformin", by = "name")

## ----drug-classes-------------------------------------------------------------
# get_drug_classes("metformin", by = "name")

## ----config-------------------------------------------------------------------
# rxref_conf()

## ----rate-delay---------------------------------------------------------------
# rxref_conf(rate_delay = 0.2)

