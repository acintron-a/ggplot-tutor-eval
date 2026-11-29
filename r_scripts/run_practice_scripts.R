# run_practice_scripts.R
# Re-runs the course practice SOLUTION scripts (Modules 11-13) expression by expression and records
# every error, warning and message, including ggplot2 deprecation warnings.
# Usage (from the folder that holds this file):  Rscript run_practice_scripts.R path/to/scripts
#   The scripts folder should contain practice_d1-d4_solutions.R (Module 11 and 12 versions renamed or in
#   subfolders) and practice_d1-d9_solutions.R. Default: looks for *_solutions.R files recursively.
# Output: practice_run_results.csv (one row per top-level expression that produced a condition)
#         practice_run_summary.csv (one row per script)

suppressPackageStartupMessages({ library(tidyverse); library(palmerpenguins); library(gapminder) })
args <- commandArgs(trailingOnly = TRUE)
root <- normalizePath(if (length(args)) args[1] else ".")   # absolute, because the loop setwd()s into each script folder
scripts <- list.files(root, pattern = "_solutions\\.R$", recursive = TRUE, full.names = TRUE)
stopifnot(length(scripts) > 0)

cat(R.version.string, "| ggplot2", as.character(packageVersion("ggplot2")),
    "| dplyr", as.character(packageVersion("dplyr")),
    "| palmerpenguins", as.character(packageVersion("palmerpenguins")),
    "| gapminder", as.character(packageVersion("gapminder")), "\n")

rows <- list(); summ <- list()
for (s in scripts) {
  wd <- dirname(s); old <- setwd(wd)
  # Modules 11-12 read data/penguins.csv; create it from palmerpenguins if it is missing
  if (!file.exists("data/penguins.csv")) { dir.create("data", showWarnings = FALSE); readr::write_csv(palmerpenguins::penguins, "data/penguins.csv") }
  env <- new.env(parent = globalenv())
  exprs <- tryCatch(parse(s), error = function(e) { message("PARSE ERROR in ", s, ": ", conditionMessage(e)); NULL })
  n_err <- n_warn <- n_dep <- 0
  pdf(NULL)
  for (i in seq_along(exprs)) {
    msgs <- character(); warns <- character(); err <- NA_character_
    withCallingHandlers(
      tryCatch({
        v <- withVisible(eval(exprs[[i]], envir = env))
        if (v$visible && inherits(v$value, "ggplot")) print(v$value)   # warnings often appear only when drawn
      }, error = function(e) err <<- conditionMessage(e)),
      warning = function(w) { warns <<- c(warns, conditionMessage(w)); invokeRestart("muffleWarning") },
      message = function(m) { msgs <<- c(msgs, trimws(conditionMessage(m))); invokeRestart("muffleMessage") })
    dep <- any(grepl("deprecat", c(warns, msgs), ignore.case = TRUE))
    if (!is.na(err) || length(warns) || dep) {
      rows[[length(rows) + 1]] <- tibble(script = s, expr = i,
        code = substr(paste(deparse(exprs[[i]]), collapse = " "), 1, 160),
        error = ifelse(is.na(err), "", err), warnings = paste(unique(warns), collapse = " || "),
        deprecated = dep)
    }
    n_err <- n_err + !is.na(err); n_warn <- n_warn + (length(warns) > 0); n_dep <- n_dep + dep
  }
  dev.off(); setwd(old)
  summ[[length(summ) + 1]] <- tibble(script = s, expressions = length(exprs), errors = n_err,
                                     with_warnings = n_warn, deprecation = n_dep)
}
out <- bind_rows(rows); sm <- bind_rows(summ)
write_csv(out, "practice_run_results.csv"); write_csv(sm, "practice_run_summary.csv")
print(sm)
cat("\nDetails in practice_run_results.csv (", nrow(out), "rows ). Missing-value warnings from penguins are expected.\n")
