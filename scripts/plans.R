#!/usr/bin/env Rscript
# The plans too long for a row of the to-do list, plans/*.md, and their rows in
# records/todo.csv (TODO.md, Plans).
#
#   Rscript scripts/plans.R            each plan, and how its rows stand
#   Rscript scripts/plans.R --check    stop where a plan and its rows do not lead to each other

invisible(Sys.setlocale("LC_CTYPE", "en_US.UTF-8"))
setwd(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1])), ".."))

todo <- read.csv("records/todo.csv", colClasses = "character", na.strings = character(), encoding = "UTF-8")
open <- !todo$status %in% c("done", "none")
found <- regmatches(todo$note, gregexpr("plans/[a-z0-9-]+\\.md", todo$note))
plans <- file.path("plans", list.files("plans", "\\.md$"))

# The items a plan names, the list under its Rows.
items <- function(plan) {
  x <- readLines(plan, encoding = "UTF-8")
  from <- match("## Rows", x)
  if (is.na(from)) return(character())
  rest <- x[-seq_len(from)]
  end <- match(TRUE, startsWith(rest, "## "), nomatch = length(rest) + 1)
  sub("^- ", "", grep("^- ", rest[seq_len(end - 1)], value = TRUE))
}

wrong <- character()
for (i in which(open)) for (p in setdiff(found[[i]], plans)) wrong <- c(wrong, sprintf("row %d (%s, %s) names %s, which is not there", i, todo$item[i], todo$product[i], p))
for (p in plans) {
  its <- vapply(found, function(f) p %in% f, NA)
  named <- items(p)
  if (!any(its & open)) wrong <- c(wrong, paste(p, "has no open row: what stays true goes in the documents, and the plan goes"))
  for (n in setdiff(todo$item[its & open], named)) wrong <- c(wrong, sprintf("%s does not name \"%s\" under Rows", p, n))
  for (n in setdiff(named, todo$item[its])) wrong <- c(wrong, sprintf("%s names \"%s\", and no row of that name leads back", p, n))
  if (!"--check" %in% commandArgs(TRUE)) {
    cat(p, "  ", sub("^# ", "", readLines(p, n = 1, encoding = "UTF-8")), "\n", sep = "")
    for (i in which(its)) cat(sprintf("%6d  [%s] %s, %s\n", i, todo$status[i], todo$item[i], todo$product[i]))
  }
}
if (length(wrong)) {
  cat(wrong, sep = "\n")
  quit(status = 1)
}
