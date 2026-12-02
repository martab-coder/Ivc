# Download OECD data via the OECD SDMX REST API
# Docs: https://www.oecd.org/en/data/insights/data-explainers/2024/09/api.html
#
# Query structure:
#   https://sdmx.oecd.org/public/rest/data/<AGENCY>,<DATAFLOW>,<VERSION>/<KEY>?<options>
#
#   AGENCY,DATAFLOW,VERSION  e.g. "OECD.SDD.TPS,DSD_LFS@DF_IALFS_UNE_M,1.0"
#   KEY                      dimension filters separated by ".", several values joined
#                            with "+", empty position = all values, "all" = everything
#
# Easiest way to get a correct query: open the dataset in the OECD Data Explorer
# (https://data-explorer.oecd.org), set filters, then "Developer API" ->
# copy the "Data query" URL and paste it below.
#
# Note: the API is rate-limited (a few dozen requests per hour), so save results
# locally instead of re-downloading on every run.

# install.packages(c("httr2", "readr", "dplyr"))
library(httr2)
library(readr)
library(dplyr)

oecd_base <- "https://sdmx.oecd.org/public/rest/data"

#' Download an OECD dataset as a data frame
#'
#' @param dataflow "AGENCY,DATAFLOW_ID,VERSION"
#' @param key      dimension filter string, "all" for everything
#' @param start,end optional periods, e.g. "2015", "2020-Q1", "2023-01"
#' @param labels   TRUE adds readable label columns next to the codes
get_oecd <- function(dataflow, key = "all", start = NULL, end = NULL,
                     labels = TRUE) {
  req <- request(oecd_base) |>
    req_url_path_append(dataflow, key) |>
    req_url_query(
      startPeriod = start,
      endPeriod   = end,
      dimensionAtObservation = "AllDimensions",
      format = if (labels) "csvfilewithlabels" else "csvfile"
    ) |>
    req_user_agent("R httr2") |>
    req_retry(max_tries = 3)          # retries on 429 / 503

  resp <- req_perform(req)
  read_csv(resp_body_string(resp), show_col_types = FALSE)
}

#' Download from a full query URL copied from the OECD Data Explorer
get_oecd_url <- function(url) {
  if (!grepl("format=", url)) {
    url <- paste0(url, if (grepl("\\?", url)) "&" else "?",
                  "format=csvfilewithlabels")
  }
  resp <- request(url) |> req_retry(max_tries = 3) |> req_perform()
  read_csv(resp_body_string(resp), show_col_types = FALSE)
}

# ---------------------------------------------------------------------------
# Example: monthly unemployment rates (Infra-annual labour statistics)
# ---------------------------------------------------------------------------
unemp <- get_oecd(
  dataflow = "OECD.SDD.TPS,DSD_LFS@DF_IALFS_UNE_M,1.0",
  key      = "all",
  start    = "2020-01"
)

glimpse(unemp)

# Typical tidy subset: country, period, value
unemp_tidy <- unemp |>
  select(REF_AREA, `Reference area`, TIME_PERIOD, OBS_VALUE, everything())

# Save locally so you don't hit the rate limit on every run
dir.create("data", showWarnings = FALSE)
write_csv(unemp, "data/oecd_unemployment_monthly.csv")
