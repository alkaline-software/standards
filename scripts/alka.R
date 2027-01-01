#!/usr/bin/env Rscript
# `alka`, the studio's command: brings its repositories to a computer, keeps
# them up to date and runs them, from any folder. A repository has something to
# run when it has a `Run.command` at its root, which opens by a double-click too.
#
# On a new computer, once, from the folder they are all to stand in:
#
#   git clone https://github.com/alkaline-software/standards.git
#   Rscript standards/scripts/alka.R --install
#
# and then:
#
#   alka                         every repository, and which are here and can be run
#   alka get [repository ...]    bring them here, or all that are not
#   alka pull                    bring those that are here up to date
#   alka <repository> [words]    run it, with the words given to it
#
# Which there are is asked of GitHub, so a new one needs no change here. They are
# public, and nobody signs in.

STUDIO <- "alkaline-software"
self <- normalizePath(gsub("~+~", " ", sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1]), fixed = TRUE))
home <- dirname(dirname(dirname(self)))
args <- commandArgs(TRUE)
say <- function(...) { cat(..., "\n", sep = ""); flush(stdout()) }
fail <- function(...) { cat("alka: ", ..., "\n", sep = "", file = stderr()); quit(status = 1) }

git <- function(name, ...) {
  out <- suppressWarnings(system2("git", c("-C", shQuote(file.path(home, name)), ...), stdout = TRUE, stderr = TRUE))
  list(ok = is.null(attr(out, "status")), said = as.character(out))
}
# The studio's own among the folders here: another project beside them is left alone.
here <- function() {
  all <- list.files(home, all.files = TRUE, no.. = TRUE)
  all <- all[file.exists(file.path(home, all, ".git"))]
  Filter(function(name) {
    url <- git(name, "remote", "get-url", "origin")
    url$ok && grepl(paste0("github\\.com[:/]", STUDIO, "/"), url$said[1])
  }, all)
}
runs <- function(name) file.exists(file.path(home, name, "Run.command"))

# Every repository of the studio's with its size in MB, or nothing where GitHub
# is not to be reached.
there <- function() {
  out <- suppressWarnings(system2("curl", c("-fsS", "--max-time", 15, shQuote(paste0("https://api.github.com/orgs/", STUDIO, "/repos?per_page=100"))), stdout = TRUE, stderr = FALSE))
  if (!is.null(attr(out, "status"))) return(NULL)
  # Each is an object of its own two spaces in, and R reads no JSON by itself.
  one <- split(out, cumsum(out == "  {"))[-1]
  field <- function(x, key) sub(paste0('^    "', key, '": "?([^",]*)"?,?$'), "\\1", grep(paste0('^    "', key, '": '), x, value = TRUE)[1])
  all <- data.frame(name = vapply(one, field, "", "name"), mb = round(as.numeric(vapply(one, field, "", "size")) / 1024), kept = vapply(one, field, "", "archived") != "true")
  all <- all[all$kept & grepl("^[A-Za-z0-9._-]+$", all$name), ]
  all[order(tolower(all$name)), ]
}
asked_github <- function() { all <- there(); if (is.null(all)) fail("GitHub could not be reached"); all }

get <- function(names) {
  all <- asked_github()
  if (length(wrong <- setdiff(names, all$name))) fail("the studio has no repository named ", wrong[1])
  new <- all[!file.exists(file.path(home, all$name)) & (!length(names) | all$name %in% names), ]
  if (!nrow(new)) return(say("Everything asked for is here"))
  say(nrow(new), if (nrow(new) == 1) " repository" else " repositories", ", about ", max(1, sum(new$mb)), " MB, into ", home)
  for (name in new$name) if (system2("git", c("clone", "--quiet", shQuote(paste0("https://github.com/", STUDIO, "/", name, ".git")), shQuote(file.path(home, name))))) fail(name, " could not be fetched") else say("  ", name)
}

# Nothing of a person's is touched: one with work not yet committed, or that has
# gone its own way, is left as it is and named.
pull <- function() {
  for (name in here()) {
    status <- git(name, "status", "--porcelain")
    branch <- git(name, "symbolic-ref", "--short", "HEAD")$said[1]
    before <- git(name, "rev-parse", "HEAD")$said[1]
    say("  ", name, if (!identical(branch, "main")) paste0(" (", branch, ")"), ": ",
      if (!git(name, "fetch", "--quiet", "--tags")$ok) "could not be fetched"
      else if (!git(name, "rev-parse", "--verify", "--quiet", "@{upstream}")$ok) "left, its branch is on this computer alone"
      else {
        counts <- as.numeric(strsplit(git(name, "rev-list", "--left-right", "--count", "HEAD...@{upstream}")$said[1], "\t")[[1]])
        if (counts[2] == 0) paste0("up to date", if (counts[1]) paste0(", ", counts[1], " not pushed"))
        else if (length(status$said)) paste0("left, it has changes not committed, and ", counts[2], " new to take")
        else if (counts[1]) paste0("left, ", counts[1], " here and ", counts[2], " there went apart")
        else if (git(name, "merge", "--ff-only", "--quiet", "@{upstream}")$ok) paste0(counts[2], " new")
        else "left, git could not bring it up to date"
      })
  }
}

run <- function(name, words) {
  if (!file.exists(file.path(home, name))) {
    if (!name %in% asked_github()$name) fail("no command and no repository named ", name)
    cat(name, " is not here yet. Get it? [y/N] ", sep = ""); flush(stdout())
    if (!grepl("^y", tolower(c(readLines("stdin", 1), "")[1]))) quit(status = 1)
    get(name)
  }
  if (!runs(name)) fail(name, " has nothing to run yet: no Run.command at its root")
  quit(status = system2(file.path(home, name, "Run.command"), if (length(words)) shQuote(words) else character()))
}

list_all <- function() {
  all <- there()
  mine <- here()
  if (is.null(all)) say("GitHub could not be reached; these are the ones here")
  names <- union(all$name, mine)
  for (name in names) say("  ", formatC(name, width = -max(nchar(names)) - 2), if (!name %in% mine) paste0("not here, ", max(1, all$mb[all$name == name]), " MB") else if (runs(name)) paste("alka", name) else "here")
}

install <- function() {
  # A folder of the person's own that needs no password, and where others put
  # their commands too.
  bin <- path.expand("~/.local/bin")
  link <- file.path(bin, "alka")
  dir.create(bin, FALSE, TRUE)
  leads <- Sys.readlink(link)
  linked <- !is.na(leads) && nzchar(leads)
  if (file.exists(link) && !linked) fail(link, " is there already and is something else")
  if (linked && leads != self) file.remove(link)
  if (!(linked && leads == self) && !file.symlink(self, link)) fail("the link could not be made")
  say("alka: ", link, " leads to ", self)
  if (system2(file.path(R.home("bin"), "Rscript"), shQuote(file.path(dirname(self), "studio.R")))) fail("the folder's AGENTS.md was not made")
  if (!bin %in% strsplit(Sys.getenv("PATH"), ":")[[1]]) say("alka: one thing is left. Add this line to ~/.zshrc and open a new terminal:\n  export PATH=\"$HOME/.local/bin:$PATH\"")
}

if (!length(args)) list_all() else switch(args[1],
  "--install" = install(),
  get = get(args[-1]),
  pull = pull(),
  run(args[1], args[-1])
)
