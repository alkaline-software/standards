#!/usr/bin/env Rscript
# The shared crates (docs/components.md): the same folder in template/crates/
# here and in crates/ of every product that has it, and the vendored crates
# under them, in vendor/ on both sides.
#
#   Rscript scripts/shared.R <product>...          say where a product's copy differs from the one here
#   Rscript scripts/shared.R --give <product>...   put the one here into the product
#   Rscript scripts/shared.R --take <product>      bring the product's back here
#
# <product> is a product's folder. --give adds nothing to a product that has
# no copy: docs/components.md has the steps for a first one. Either way the
# side written over must have no change of its own that git does not hold.
# A whole crate only the product has in a vendored workspace (gpui_apple in
# vendor/gpui/crates) is the product's own: it is named, and never touched.

args <- commandArgs(FALSE)
here <- file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", args, value = TRUE)))), "..")
args <- commandArgs(TRUE)
flag <- if (length(args) && startsWith(args[1], "--")) args[1] else ""
products <- if (nzchar(flag)) args[-1] else args
if (!flag %in% c("", "--give", "--take") || !length(products) || (flag == "--take" && length(products) != 1)) stop("shared: see the head of scripts/shared.R", call. = FALSE)

# In the order a product takes them: the file browser rests on the icons, and
# what shows files on all of them. Then what is vendored, each folder by
# itself: a product has those its crates are built on.
shared <- c(file.path("crates", c("icons", "cursors", "file-browser", "settings-panel", "file-core", "copilot", "file-view")), file.path("vendor", sort(list.files(file.path(here, "template", "vendor")))))

# What git holds of a copy: a build in a vendored folder leaves a lock and a
# target there that are nobody's.
files_of <- function(dir) {
  all <- list.files(dir, recursive = TRUE, all.files = TRUE)
  sort(all[!grepl("(^|/)\\.DS_Store$|^target/|^Cargo\\.lock$", all)])
}
same <- function(a, b) identical(unname(tools::md5sum(a)), unname(tools::md5sum(b)))

# The crates of a vendored workspace that only the product has.
own_of <- function(ours, theirs) {
  crates <- function(dir) basename(dirname(Sys.glob(file.path(dir, "crates", "*", "Cargo.toml"))))
  setdiff(crates(theirs), crates(ours))
}
without <- function(files, own) files[!sub("^crates/([^/]+)/.*$", "\\1", files) %in% own]

# The files that differ between two copies, each with which side has it.
apart <- function(ours, theirs, own) {
  a <- files_of(ours)
  b <- without(files_of(theirs), own)
  both <- intersect(a, b)
  changed <- both[!vapply(both, function(f) same(file.path(ours, f), file.path(theirs, f)), TRUE)]
  c(sprintf("differs    %s", changed), sprintf("only here  %s", setdiff(a, b)), sprintf("only there %s", setdiff(b, a)))
}

# Work git does not hold in a folder: written over, it would be gone.
unsaved <- function(dir) length(system2("git", c("-C", shQuote(dir), "status", "--porcelain", "--", "."), stdout = TRUE)) > 0

put <- function(from, to, own) {
  if (unsaved(to)) stop("shared: ", to, " has changes git does not hold; commit them, or bring them over by hand", call. = FALSE)
  given <- without(files_of(from), own)
  stale <- setdiff(without(files_of(to), own), given)
  unlink(file.path(to, stale))
  for (f in given) {
    dir.create(dirname(file.path(to, f)), recursive = TRUE, showWarnings = FALSE)
    file.copy(file.path(from, f), file.path(to, f), overwrite = TRUE)
  }
}

off <- FALSE

# What a product with no files to show has too, in the core of its own: the
# same file in both, or a mend to one is missed in the other.
# The template's own router is file-view's without what a finger's pull asks of it: one line of the template's is written otherwise there.
router <- readLines(file.path(here, "template/crates/starter-app/src/scroll.rs"))
finger <- readLines(file.path(here, "template/crates/file-view/src/scroll.rs"))
if (length(setdiff(router, finger)) > 1) {
  cat("template: scroll.rs differs between starter-app and file-view\n")
}
twins <- c("editing.rs", "editing/langs.rs", "formatters.rs", "formatter_packs.rs", "process.rs")
for (f in twins) {
  if (!same(file.path(here, "template/crates/starter-core/src", f), file.path(here, "template/crates/file-core/src", f))) {
    cat(sprintf("template: %s differs between starter-core and file-core\n", f))
    off <- TRUE
  }
}

for (product in products) {
  for (crate in shared) {
    ours <- file.path(here, "template", crate)
    theirs <- file.path(product, crate)
    if (!dir.exists(theirs)) {
      cat(sprintf("%s: no %s\n", basename(normalizePath(product)), crate))
      next
    }
    own <- own_of(ours, theirs)
    found <- apart(ours, theirs, own)
    cat(sprintf("%s: %s %s\n", basename(normalizePath(product)), crate, if (length(found)) "is apart" else "is the same"))
    if (length(own)) cat(sprintf("  its own    %s\n", own), sep = "")
    if (!length(found)) next
    cat(paste0("  ", head(found, 12)), sep = "\n")
    if (length(found) > 12) cat(sprintf("  and %d more\n", length(found) - 12))
    if (flag == "--give") put(ours, theirs, own)
    if (flag == "--take") put(theirs, ours, own)
    if (flag == "") off <- TRUE
  }
}
if (off) quit(status = 1)
