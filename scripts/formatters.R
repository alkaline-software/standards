#!/usr/bin/env Rscript
# The studio's formatters that are programs, as entries: for each, the
# release of its own project a product fetches it from, file by file for
# each system with its SHA-256, or, for one that comes with a language's
# tools or needs another program, what it comes with and how it is had.
# Nothing is copied here: the files stay on their projects' releases.
# How a product uses them: docs/grammars.md, Editing.
#
#   Rscript scripts/formatters.R                      assets/formatters/formatters.json from the table below
#   Rscript scripts/formatters.R --rust <file>         a product's formatter_packs.rs from formatters.json
#
# A version is changed in the table, then the script run again: it reads
# each file's sum from GitHub's release or PyPI, and downloads a file to
# take its sum where neither gives one.

args <- commandArgs(FALSE)
setwd(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", args, value = TRUE)))), ".."))
args <- commandArgs(TRUE)
flag <- if (length(args)) args[1] else ""
if (!flag %in% c("", "--rust")) stop("formatters: unknown flag ", flag)
manifest <- "assets/formatters/formatters.json"
stop_for <- function(...) stop("formatters: ", ..., call. = FALSE)

# The systems a product is built for, as Rust's `std::env::consts` names them.
systems <- c("macos-aarch64", "macos-x86_64", "linux-x86_64", "linux-aarch64", "windows-x86_64", "windows-aarch64")

# Each formatter: the program a product runs (`editing::FORMATTERS`), its
# project, its license, and where it is had. `files` names each system's
# file on the release; a system it has none for is left out, and there the
# person installs it as the project says.
table <- list(
  list(key = "air", name = "Air", program = "air", license = "MIT", home = "https://posit-dev.github.io/air/", github = "posit-dev/air", tag = "0.13.0",
    files = c("macos-aarch64" = "air-aarch64-apple-darwin.tar.gz", "macos-x86_64" = "air-x86_64-apple-darwin.tar.gz", "linux-x86_64" = "air-x86_64-unknown-linux-gnu.tar.gz", "linux-aarch64" = "air-aarch64-unknown-linux-gnu.tar.gz", "windows-x86_64" = "air-x86_64-pc-windows-msvc.zip", "windows-aarch64" = "air-aarch64-pc-windows-msvc.zip")),
  list(key = "ruff", name = "Ruff", program = "ruff", license = "MIT", home = "https://docs.astral.sh/ruff/", github = "astral-sh/ruff", tag = "0.17.8",
    files = c("macos-aarch64" = "ruff-aarch64-apple-darwin.tar.gz", "macos-x86_64" = "ruff-x86_64-apple-darwin.tar.gz", "linux-x86_64" = "ruff-x86_64-unknown-linux-gnu.tar.gz", "linux-aarch64" = "ruff-aarch64-unknown-linux-gnu.tar.gz", "windows-x86_64" = "ruff-x86_64-pc-windows-msvc.zip", "windows-aarch64" = "ruff-aarch64-pc-windows-msvc.zip")),
  list(key = "clang-format", name = "clang-format", program = "clang-format", license = "Apache-2.0 WITH LLVM-exception", home = "https://clang.llvm.org/docs/ClangFormat.html", pypi = "clang-format", tag = "23.1.8",
    # The wheels of PyPI's clang-format, LLVM's program alone for each system.
    files = c("macos-aarch64" = "macosx_11_0_arm64", "macos-x86_64" = "macosx_10_9_x86_64", "linux-x86_64" = "manylinux_2_27_x86_64", "linux-aarch64" = "manylinux_2_26_aarch64", "windows-x86_64" = "win_amd64", "windows-aarch64" = "win_arm64")),
  list(key = "taplo", name = "Taplo", program = "taplo", license = "MIT", home = "https://taplo.tamasfe.dev/", github = "tamasfe/taplo", tag = "0.10.0",
    files = c("macos-aarch64" = "taplo-darwin-aarch64.gz", "macos-x86_64" = "taplo-darwin-x86_64.gz", "linux-x86_64" = "taplo-linux-x86_64.gz", "linux-aarch64" = "taplo-linux-aarch64.gz", "windows-x86_64" = "taplo-windows-x86_64.zip", "windows-aarch64" = "taplo-windows-aarch64.zip")),
  list(key = "shfmt", name = "shfmt", program = "shfmt", license = "BSD-3-Clause", home = "https://github.com/mvdan/sh", github = "mvdan/sh", tag = "v3.15.0",
    files = c("macos-aarch64" = "shfmt_v3.15.0_darwin_arm64", "macos-x86_64" = "shfmt_v3.15.0_darwin_amd64", "linux-x86_64" = "shfmt_v3.15.0_linux_amd64", "linux-aarch64" = "shfmt_v3.15.0_linux_arm64", "windows-x86_64" = "shfmt_v3.15.0_windows_amd64.exe")),
  list(key = "stylua", name = "StyLua", program = "stylua", license = "MPL-2.0", home = "https://github.com/JohnnyMorganz/StyLua", github = "JohnnyMorganz/StyLua", tag = "v2.7.0",
    files = c("macos-aarch64" = "stylua-macos-aarch64.zip", "macos-x86_64" = "stylua-macos-x86_64.zip", "linux-x86_64" = "stylua-linux-x86_64.zip", "linux-aarch64" = "stylua-linux-aarch64.zip", "windows-x86_64" = "stylua-windows-x86_64.zip", "windows-aarch64" = "stylua-windows-aarch64.zip")),
  list(key = "prettier", name = "Prettier", program = "prettier", license = "MIT", home = "https://prettier.io/docs/install", needs = "Node.js", how = "npm install --global prettier"),
  list(key = "rustfmt", name = "rustfmt", program = "rustfmt", license = "MIT OR Apache-2.0", home = "https://rustup.rs", needs = "Rust", how = "rustup component add rustfmt"),
  list(key = "gofmt", name = "gofmt", program = "gofmt", license = "BSD-3-Clause", home = "https://go.dev/dl/", needs = "Go", how = "")
)

sha_of_download <- function(url) {
  file <- tempfile()
  on.exit(unlink(file))
  curl::curl_download(url, file, quiet = TRUE)
  list(sha256 = paste(as.character(openssl::sha256(file(file))), collapse = ""), bytes = file.size(file))
}

# Each system's file: its address, its sum and its size.
files_of <- function(f) {
  if (is.null(f$files)) return(list())
  if (!is.null(f$github)) {
    rel <- jsonlite::fromJSON(sprintf("https://api.github.com/repos/%s/releases/tags/%s", f$github, f$tag), simplifyVector = FALSE)
    assets <- rel$assets
    names(assets) <- vapply(assets, `[[`, "", "name")
  } else {
    rel <- jsonlite::fromJSON(sprintf("https://pypi.org/pypi/%s/%s/json", f$pypi, f$tag), simplifyVector = FALSE)
  }
  out <- list()
  for (system in names(f$files)) {
    want <- f$files[[system]]
    if (!is.null(f$github)) {
      a <- assets[[want]]
      if (is.null(a)) stop_for(f$key, " ", f$tag, " has no ", want)
      url <- a$browser_download_url
      digest <- if (is.character(a$digest) && startsWith(a$digest, "sha256:")) sub("^sha256:", "", a$digest) else NA
      got <- if (is.na(digest)) sha_of_download(url) else list(sha256 = digest, bytes = a$size)
    } else {
      hit <- Filter(function(u) grepl(want, u$filename, fixed = TRUE) && endsWith(u$filename, ".whl"), rel$urls)
      if (length(hit) != 1) stop_for(f$key, " ", f$tag, " has ", length(hit), " wheels for ", want)
      url <- hit[[1]]$url
      got <- list(sha256 = hit[[1]]$digests$sha256, bytes = hit[[1]]$size)
    }
    out[[system]] <- list(url = url, sha256 = got$sha256, bytes = as.integer(got$bytes))
  }
  out[intersect(systems, names(out))]
}

if (flag == "") {
  rows <- lapply(table, function(f) {
    cat(f$key, "\n")
    row <- list(key = f$key, name = f$name, program = f$program, license = f$license, home = f$home)
    if (!is.null(f$tag)) row$version <- sub("^v", "", f$tag)
    if (!is.null(f$files)) row$files <- files_of(f)
    if (!is.null(f$needs)) row$needs <- list(program = f$needs, how = f$how)
    row
  })
  dir.create(dirname(manifest), recursive = TRUE, showWarnings = FALSE)
  writeLines(jsonlite::toJSON(list(formatters = rows), auto_unbox = TRUE, pretty = 2), manifest)
  cat("wrote", manifest, "\n")
  quit(status = 0)
}

# --rust: the product's table, every formatter.
if (length(args) < 2) stop_for("--rust <file>")
m <- jsonlite::fromJSON(manifest, simplifyVector = FALSE)
q <- function(s) paste0('"', gsub('"', '\\\\"', s), '"')
lines <- c(
  "//! The studio's formatters that are programs, as `standards/assets/formatters/formatters.json` has them: where each is fetched from for each system, with its SHA-256, or what it comes with. Written by the studio's standards (`scripts/formatters.R --rust`): run that again, edit nothing here.",
  "",
  "use crate::formatters::{Needs, Program, Source};",
  "",
  "pub const PROGRAMS: &[Program] = &["
)
for (f in m$formatters) {
  sources <- vapply(names(f$files), function(s) sprintf("Source { system: %s, url: %s, sha256: %s, bytes: %d }", q(s), q(f$files[[s]]$url), q(f$files[[s]]$sha256), f$files[[s]]$bytes), "")
  needs <- if (is.null(f$needs)) "None" else sprintf("Some(Needs { program: %s, how: %s })", q(f$needs$program), q(f$needs$how))
  lines <- c(lines, sprintf("    Program { key: %s, name: %s, program: %s, version: %s, license: %s, home: %s, sources: &[%s], needs: %s },", q(f$key), q(f$name), q(f$program), q(if (is.null(f$version)) "" else f$version), q(f$license), q(f$home), paste(sources, collapse = ", "), needs))
}
lines <- c(lines, "];")
writeLines(lines, args[2])
cat("wrote", args[2], "\n")
