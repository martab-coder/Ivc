library(readr)
library(dplyr)

# Your current query: all parents, partners Poland + Lithuania, from 2023
pl_lt <- get_cbcr(table = "III",
                  partner = c("POL", "LTU"),
                  measure = c("UPR", "RPR", "TOT_REV", "PROFIT", "PROFIT_ADJ",
                              "TAX_PAID", "TAX_ACCRUED", "EARNINGS", "STATED_CAPITAL",
                              "EMPLOYEES", "ACT_IGF", "ASSETS", "ENTITIES_COUNT",
                              "CBCR_COUNT", "SUBGROUPS_COUNT", "ACT_IP", "ACT_DOR"),
                  start = 2023)

# Dutch-parented groups: where do they book profit vs. employ people? Plain totals, 2020 onwards
nl <- get_cbcr(table = "I", parent = "NLD",
               measure = c("PROFIT", "TAX_ACCRUED", "EMPLOYEES", "ASSETS"),
               start = 2020)

# Everything for Lithuania as a partner (all measures, all years)
lt_all <- get_cbcr(table = "I", partner = "LTU")