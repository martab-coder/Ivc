library(readr)
library(dplyr)

# ---- Function: build the URL and download OECD CbCR data -------------------
get_cbcr <- function(table   = "III",       # "I" plain totals, "III" by group ETR band, etc.
                     parent  = NULL,        # parent countries, e.g. c("NLD","DEU"); NULL = all
                     partner = NULL,        # partner countries, e.g. c("POL","LTU"); NULL = all
                     measure = NULL,        # e.g. c("PROFIT","EMPLOYEES"); NULL = all
                     start   = NULL,        # first year, e.g. 2021
                     end     = NULL,        # last year
                     cache_dir = "oecd_cache",
                     refresh = FALSE) {     # TRUE = download again even if saved
  
  slot <- function(x) if (is.null(x)) "" else paste(x, collapse = "+")
  
  # 10 slots, in the dataset's order:
  # parent . partner . freq . measure . unit . statistic . aggregation . profit group . ETR band . MNE size
  key <- paste(c(slot(parent), slot(partner), "", slot(measure),
                 "", "", "", "", "", ""), collapse = ".")
  
  params <- c(if (!is.null(start)) paste0("startPeriod=", start),
              if (!is.null(end))   paste0("endPeriod=", end),
              "dimensionAtObservation=AllDimensions",
              "format=csvfilewithlabels")
  
  url <- paste0("https://sdmx.oecd.org/public/rest/data/OECD.CTP.TPS,DSD_CBCR@DF_CBCR",
                table, ",1.1/", key, "?", paste(params, collapse = "&"))
  
  # save each query to its own file
  dir.create(cache_dir, showWarnings = FALSE)
  file <- file.path(cache_dir, paste0("cbcr_", table, "_",
                                      gsub("[^A-Za-z0-9]+", "_", paste(key, start, end)), ".csv"))
  
  if (file.exists(file) && !refresh) {
    message("Loaded saved copy: ", file)
    return(read_csv(file, show_col_types = FALSE))
  }
  
  message("Downloading: ", url)
  df <- read_csv(url, show_col_types = FALSE)
  write_csv(df, file)
  df
}