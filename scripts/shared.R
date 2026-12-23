#!/usr/bin/env Rscript
# The shared crates (docs/components.md): the same folder in template/crates/
# here and in crates/ of every product that has it.
#
#   Rscript scripts/shared.R <product>...          say where a product's copy differs from the one here
#   Rscript scripts/shared.R --give <product>...   put the one here into the product
#   Rscript scripts/shared.R --take <product>      bring the product's back here
#
# <product> is a product's folder. --give adds nothing to a product that has
# no copy: docs/components.md has the steps for a first one. Either way the
# side written over must have no change of its own that git does not hold.

args <- commandArgs(FALSE)
here <- file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", args, value = TRUE)))), "..")
args <- commandArgs(TRUE)
flag <- if (length(args) && startsWith(args[1], "--")) args[1] else ""
products <- if (nzchar(flag)) args[-1] else args
if (!flag %in% c("", "--give", "--take") || !length(products) || (flag == "--take" && length(products) != 1)) stop("shared: see the head of scripts/shared.R", call. = FALSE)

# In the order a product takes them: the file browser rests on the icons.
shared <- c("icons", "cursors", "file-browser")

files_of <- function(dir) sort(setdiff(list.files(dir, recursive = TRUE, all.files = TRUE), list.files(dir, pattern = "^\\.DS_Store$", recursive = TRUE, all.files = TRUE)))
same <- function(a, b) identical(unname(tools::md5sum(a)), unname(tools::md5sum(b)))

# The files that differ between two copies, each with which side has it.
apart <- function(ours, theirs) {
  a <- files_of(ours)
  b <- files_of(theirs)
  both <- intersect(a, b)
  changed <- both[!vapply(both, function(f) same(file.path(ours, f), file.path(theirs, f)), TRUE)]
  c(sprintf("differs    %s", changed), sprintf("only here  %s", setdiff(a, b)), sprintf("only there %s", setdiff(b, a)))
}

# Work git does not hold in a folder: written over, it would be gone.
unsaved <- function(dir) length(system2("git", c("-C", shQuote(dir), "status", "--porcelain", "--", "."), stdout = TRUE)) > 0

put <- function(from, to) {
  if (unsaved(to)) stop("shared: ", to, " has changes git does not hold; commit them, or bring them over by hand", call. = FALSE)
  stale <- setdiff(files_of(to), files_of(from))
  unlink(file.path(to, stale))
  for (f in files_of(from)) {
    dir.create(dirname(file.path(to, f)), recursive = TRUE, showWarnings = FALSE)
    file.copy(file.path(from, f), file.path(to, f), overwrite = TRUE)
  }
}

off <- FALSE
for (product in products) {
  for (crate in shared) {
    ours <- file.path(here, "template", "crates", crate)
    theirs <- file.path(product, "crates", crate)
    if (!dir.exists(theirs)) {
      cat(sprintf("%s: no %s\n", basename(normalizePath(product)), crate))
      next
    }
    found <- apart(ours, theirs)
    cat(sprintf("%s: %s %s\n", basename(normalizePath(product)), crate, if (length(found)) "is apart" else "is the same"))
    if (!length(found)) next
    cat(paste0("  ", found), sep = "\n")
    if (flag == "--give") put(ours, theirs)
    if (flag == "--take") put(theirs, ours)
    if (flag == "") off <- TRUE
  }
}
if (off) quit(status = 1)
