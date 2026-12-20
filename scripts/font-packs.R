#!/usr/bin/env Rscript
# The studio's faces made into packs: a zip a face of its files and its
# license from assets/fonts/<key>/, in dist/fonts/, with each file's and
# each zip's size and SHA-256 written into assets/fonts/fonts.json. How the
# faces are kept and used: docs/fonts.md.
#
#   Rscript scripts/font-packs.R                        the packs and fonts.json
#   Rscript scripts/font-packs.R --check                fonts.json against the files, nothing written
#   Rscript scripts/font-packs.R --rust <file> <key>..  a product's packs.rs, for the faces it fetches
#   Rscript scripts/font-packs.R --publish              the packs and fonts.json on a new release
#
# The same files make the same zips, byte for byte, on any machine: a zip
# holds its files in name order under one date. --publish makes the release
# fonts.json names and stops where it exists: a published pack is never
# replaced, since every copy of every product out there takes only the
# bytes it was built with. A face added or changed goes out under the next
# name (fonts-v2), which is set in fonts.json first.

args <- commandArgs(FALSE)
setwd(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", args, value = TRUE)))), ".."))
args <- commandArgs(TRUE)
flag <- if (length(args)) args[1] else ""
if (!flag %in% c("", "--check", "--rust", "--publish")) stop("font-packs: unknown flag ", flag)
repo <- "alkaline-software/standards"
home <- "assets/fonts"
out <- "dist/fonts"
manifest <- file.path(home, "fonts.json")
fonts <- jsonlite::fromJSON(manifest, simplifyVector = FALSE)

sha <- function(path) paste(as.character(openssl::sha256(file(path))), collapse = "")
stop_for <- function(...) stop("font-packs: ", ..., call. = FALSE)

# A file's weight and slant from the last part of its name.
weights <- c(Light = 300L, Regular = 400L, Italic = 400L, Medium = 500L, SemiBold = 600L, Bold = 700L)
file_row <- function(path) {
  cut <- sub("^.*-([A-Za-z]+)\\.(ttf|otf)$", "\\1", basename(path))
  if (!cut %in% names(weights)) stop_for("no weight in the name of ", path)
  list(file = basename(path), weight = weights[[cut]], style = if (cut == "Italic") "italic" else "normal", bytes = file.size(path), sha256 = sha(path))
}

# The zip of one face, made from copies that all have one date.
pack <- function(key, paths) {
  stage <- tempfile("pack")
  dir.create(stage)
  on.exit(unlink(stage, recursive = TRUE))
  file.copy(paths, stage)
  names <- sort(basename(paths), method = "radix")
  Sys.chmod(file.path(stage, names), "644", use_umask = FALSE)
  Sys.setFileTime(file.path(stage, names), as.POSIXct("2026-01-01 00:00:00", tz = "UTC"))
  zip_file <- file.path(normalizePath(out), paste0(key, ".zip"))
  unlink(zip_file)
  old <- setwd(stage)
  on.exit(setwd(old), add = TRUE, after = FALSE)
  status <- system2("zip", c("-9", "-X", "-q", shQuote(zip_file), shQuote(names)), env = "TZ=UTC")
  if (status != 0) stop_for("zip failed for ", key)
  list(file = basename(zip_file), bytes = file.size(zip_file), sha256 = sha(zip_file))
}

dir.create(out, recursive = TRUE, showWarnings = FALSE)
keys <- vapply(fonts$faces, `[[`, "", "key")
if (anyDuplicated(keys)) stop_for("a key twice in fonts.json: ", keys[duplicated(keys)])
extra <- setdiff(list.dirs(home, full.names = FALSE, recursive = FALSE), keys)
if (length(extra)) stop_for("a folder fonts.json does not name: ", paste(extra, collapse = ", "))

made <- lapply(fonts$faces, function(face) {
  here <- file.path(home, face$key)
  files <- list.files(here, "\\.(ttf|otf)$", full.names = TRUE)
  words <- list.files(here, "\\.txt$", full.names = TRUE)
  if (!length(files)) stop_for("no files in ", here)
  if (length(words) != 1) stop_for("one license beside the files in ", here)
  rows <- lapply(files, file_row)
  rows <- rows[order(vapply(rows, `[[`, 0L, "weight"), vapply(rows, `[[`, "", "style") == "italic")]
  face$files <- rows
  face$pack <- pack(face$key, c(files, words))
  face
})

if (flag == "--check") {
  if (!isTRUE(all.equal(made, fonts$faces, check.attributes = FALSE))) stop_for("fonts.json does not say what the files are: run this without --check")
  cat("fonts.json agrees with", length(made), "faces\n")
  quit(status = 0)
}

fonts$faces <- made
writeLines(jsonlite::toJSON(fonts, auto_unbox = TRUE, pretty = 2, digits = NA), manifest)
size <- function(b) sprintf("%.1f MB", b / 1e6)
if (flag == "") for (f in made) cat(sprintf("%-14s %9s  %s\n", f$key, size(f$pack$bytes), paste(vapply(f$files, function(r) sub("^.*-(.*)\\..*$", "\\1", r$file), ""), collapse = " ")))

if (flag == "--rust") {
  if (length(args) < 3) stop_for("--rust <file> <key>..")
  want <- args[-(1:2)]
  missing <- setdiff(want, keys)
  if (length(missing)) stop_for("no such face: ", paste(missing, collapse = ", "))
  rows <- vapply(made[match(want, keys)], function(f) sprintf('    Pack { key: "%s", bytes: %d, sha256: "%s" },', f$key, as.integer(f$pack$bytes), f$pack$sha256), "")
  writeLines(c(
    "//! The faces this product fetches, each pack with its size and SHA-256,",
    "//! and the release they are on. Written by the studio's standards",
    "//! (`scripts/font-packs.R --rust`): run that again, edit nothing here.",
    "",
    "use crate::faces::Pack;",
    "",
    sprintf('pub const RELEASE: &str = "https://github.com/%s/releases/download/%s";', repo, fonts$release),
    "",
    "pub const PACKS: &[Pack] = &[",
    rows,
    "];"
  ), args[2])
  cat("wrote", args[2], "with", length(want), "faces from", fonts$release, "\n")
}

if (flag == "--publish") {
  gh <- function(...) suppressWarnings(system2("gh", c(...), stdout = TRUE, stderr = TRUE))
  failed <- function(x) !is.null(attr(x, "status"))
  if (!failed(gh("release", "view", fonts$release, "-R", repo))) stop_for(fonts$release, " is published already: a published pack is never replaced. Name the next one in fonts.json")
  notes <- "The faces the studio's products fetch when one is chosen in their settings, a pack each with its license. fonts.json says what is in each, with its SHA-256. These files are never replaced."
  sent <- gh("release", "create", fonts$release, "-R", repo, "--prerelease", "--title", shQuote(paste("Fonts", sub("^fonts-", "", fonts$release))), "--notes", shQuote(notes), shQuote(file.path(out, vapply(made, function(f) f$pack$file, ""))), manifest)
  if (failed(sent)) stop_for(paste(sent, collapse = "\n"))
  cat("published", length(made), "packs on", fonts$release, "\n")
}
