#!/usr/bin/env Rscript
# The open faces drawn to the widths of Office's (assets/office-fonts/, a
# folder a family with its license) made into one pack, with its size and
# SHA-256 written where the file crates read them. How they are used:
# docs/fonts.md, Faces for Office's documents.
#
#   Rscript scripts/office-fonts.R            the pack, and the crate's list of it
#   Rscript scripts/office-fonts.R --check    the crate's list against the files, nothing written
#   Rscript scripts/office-fonts.R --publish  the pack on a new release
#
# The same files make the same zip on any machine. A published pack is never
# replaced: a change goes out under the next name, set in `release` below.

release <- "office-fonts-v1"
args <- commandArgs(FALSE)
setwd(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", args, value = TRUE)))), ".."))
flag <- c(commandArgs(TRUE), "")[1]
if (!flag %in% c("", "--check", "--publish")) stop("office-fonts: unknown flag ", flag)
repo <- "alkaline-software/standards"
home <- "assets/office-fonts"
list_file <- "template/crates/file-core/src/look_alike_pack.rs"
zip_file <- file.path(normalizePath("dist"), "office-fonts", "look-alikes.zip")
dir.create(dirname(zip_file), recursive = TRUE, showWarnings = FALSE)

stage <- tempfile("pack")
dir.create(stage)
for (family in list.dirs(home, full.names = FALSE, recursive = FALSE)) {
  here <- file.path(home, family)
  faces <- list.files(here, "\\.ttf$", full.names = TRUE)
  words <- file.path(here, c("OFL.txt", "FONTLOG.txt"))
  if (!length(faces) || !all(file.exists(words))) stop("office-fonts: ", here, " wants its faces, OFL.txt and FONTLOG.txt")
  file.copy(faces, stage)
  file.copy(words, file.path(stage, paste0(family, "-", basename(words))))
}
names <- sort(list.files(stage), method = "radix")
Sys.chmod(file.path(stage, names), "644", use_umask = FALSE)
Sys.setFileTime(file.path(stage, names), as.POSIXct("2026-01-01 00:00:00", tz = "UTC"))
unlink(zip_file)
old <- setwd(stage)
status <- system2("zip", c("-9", "-X", "-q", shQuote(zip_file), shQuote(names)), env = "TZ=UTC")
setwd(old)
unlink(stage, recursive = TRUE)
if (status != 0) stop("office-fonts: zip failed")

lines <- c(
  "//! The pack of open faces drawn to the widths of Office's. Written by the",
  "//! studio's standards (`scripts/office-fonts.R`): run that again, edit",
  "//! nothing here.",
  "",
  sprintf('pub const URL: &str = "https://github.com/%s/releases/download/%s/look-alikes.zip";', repo, release),
  sprintf("pub const BYTES: u64 = %d;", as.integer(file.size(zip_file))),
  sprintf('pub const SHA256: &str = "%s";', paste(as.character(openssl::sha256(file(zip_file))), collapse = ""))
)
if (flag == "--check") {
  if (!identical(readLines(list_file), lines)) stop("office-fonts: the crate's list is not of these files: run this without --check")
} else {
  writeLines(lines, list_file)
}
cat(sprintf("%s: %d files, %.1f MB\n", release, length(names), file.size(zip_file) / 1e6))

if (flag == "--publish") {
  gh <- function(...) suppressWarnings(system2("gh", c(...), stdout = TRUE, stderr = TRUE))
  failed <- function(x) !is.null(attr(x, "status"))
  if (!failed(gh("release", "view", release, "-R", repo))) stop("office-fonts: ", release, " is published already: name the next one")
  notes <- "Open faces drawn to the widths of Office's, from Open Metric Fonts (https://github.com/open-metric-fonts/open-metric-fonts), each with its license (SIL Open Font License 1.1). The studio's products fetch them for Office's documents on a computer without Office. This file is never replaced."
  sent <- gh("release", "create", release, "-R", repo, "--prerelease", "--title", shQuote("Faces for Office's documents v1"), "--notes", shQuote(notes), shQuote(zip_file))
  if (failed(sent)) stop(paste(sent, collapse = "\n"))
  cat("published on", release, "\n")
}
