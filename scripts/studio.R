#!/usr/bin/env Rscript
# The studio's folder, the one all its repositories stand in, is no
# repository, so its AGENTS.md is kept here, as studio.md, and is there as
# a link to it. A new computer, or a folder made anew, has no link yet:
#
#   Rscript standards/scripts/studio.R            make the link, from the studio's folder
#   Rscript standards/scripts/studio.R --check    say whether it is there, and change nothing
#
# A link that leads elsewhere is made again. A file in its place is put
# aside under another name when its words differ from studio.md's: a program
# that saves by putting a new file in the old one's place turns the link into
# a file, and what was written then is in that file alone.

self <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1]))
here <- dirname(dirname(self))
args <- commandArgs(TRUE)
if (length(args) && !identical(args, "--check")) stop("studio: see the head of scripts/studio.R", call. = FALSE)
check <- length(args) == 1

body <- file.path(here, "studio.md")
link <- file.path(dirname(here), "AGENTS.md")
# From the link's own folder, so the whole of it can be moved.
target <- file.path(basename(here), "studio.md")
bytes <- function(path) readBin(path, "raw", file.size(path))

leads <- Sys.readlink(link) # "" for a file, NA or "" for nothing
is_link <- !is.na(leads) && nzchar(leads)
if (is_link && leads == target) {
  cat("studio: ", link, " leads to ", target, "\n", sep = "")
  quit(status = 0)
}

is_file <- !is_link && file.exists(link)
differs <- is_file && !identical(bytes(link), bytes(body))
if (check) {
  why <- if (is_link) paste("leads to", leads) else if (differs) "is a file whose words differ from studio.md's" else if (is_file) "is a file, a copy of studio.md" else "is not there"
  cat("studio: ", link, " ", why, "; Rscript ", self, " makes the link\n", sep = "")
  quit(status = 1)
}

if (differs) {
  aside <- file.path(dirname(link), format(Sys.time(), "AGENTS.before-%Y%m%d-%H%M%S.md"))
  if (file.exists(aside) || !file.rename(link, aside)) stop("studio: ", link, " could not be put aside", call. = FALSE)
  cat("studio: what was there is ", aside, "; take what is new in it into studio.md, then delete it\n", sep = "")
} else if (is_link || is_file) {
  if (!file.remove(link)) stop("studio: ", link, " could not be replaced", call. = FALSE)
}
if (!file.symlink(target, link)) stop("studio: the link could not be made", call. = FALSE)
cat("studio: ", link, " leads to ", target, " now\n", sep = "")
