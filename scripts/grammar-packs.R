#!/usr/bin/env Rscript
# The studio's grammars made into packs: a zip a language of its grammar
# compiled to WebAssembly, its queries and its licenses, in dist/grammars/,
# with each zip's size and SHA-256 written into assets/grammars/grammars.json.
# How the grammars are kept and used: docs/grammars.md.
#
#   Rscript scripts/grammar-packs.R --take <helix tag>   the languages, their queries and licenses from a Helix release
#   Rscript scripts/grammar-packs.R                      the packs and grammars.json
#   Rscript scripts/grammar-packs.R --check              grammars.json against the packs, nothing written
#   Rscript scripts/grammar-packs.R --rust <file> [--but <key>..]  a product's grammar list, less those it carries
#   Rscript scripts/grammar-packs.R --editing <file>     a product's table of every language's editing: indent, comments, pairs, formatter, indent query
#   Rscript scripts/grammar-packs.R --publish            the packs and grammars.json on a new release
#
# A grammar is built from its repository at the commit grammars.json names,
# by the tree-sitter command line of the version the products' runtime is
# (TREE_SITTER, else `tree-sitter` on the path), into dist/grammars/build/.
# The same sources make the same zips: a zip holds its files in name order
# under one date. --publish makes the release grammars.json names and stops
# where it exists: a published pack is never replaced, since every copy of
# every product out there takes only the bytes it was built with.

# Names are UTF-8 (Mojo's extension is an emoji), whatever the locale.
invisible(Sys.setlocale("LC_CTYPE", "en_US.UTF-8"))
args <- commandArgs(FALSE)
setwd(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", args, value = TRUE)))), ".."))
args <- commandArgs(TRUE)
flag <- if (length(args)) args[1] else ""
if (!flag %in% c("", "--take", "--check", "--rust", "--editing", "--publish")) stop("grammar-packs: unknown flag ", flag)
repo <- "alkaline-software/standards"
home <- "assets/grammars"
out <- "dist/grammars"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
cache <- file.path(normalizePath(out), "build")
# A grammar whose source is larger than this is left out, uncompiled. One
# past `alone` is compiled with nothing beside it.
largest <- 60e6
alone <- 20e6
manifest <- file.path(home, "grammars.json")
tree_sitter <- Sys.getenv("TREE_SITTER", "tree-sitter")
# The queries taken: the three that color, and the two an editor reads (where a new line starts, and the parts of the code a selection grows to).
queries <- c("highlights", "injections", "locals", "indents", "textobjects")
cores <- 4L

sha <- function(path) paste(as.character(openssl::sha256(file(path))), collapse = "")
stop_for <- function(...) stop("grammar-packs: ", ..., call. = FALSE)
run <- function(cmd, args, dir = ".", timeout = Inf) {
  got <- tryCatch(processx::run(cmd, args, wd = dir, error_on_status = FALSE, stderr_to_stdout = TRUE, timeout = timeout), error = function(e) list(status = -1, stdout = conditionMessage(e), timeout = FALSE))
  said <- if (isTRUE(got$timeout)) "it took too long" else paste(utils::tail(strsplit(got$stdout, "\n")[[1]], 6), collapse = "\n")
  list(ok = identical(got$status, 0L), said = said)
}

# The licenses that let a file be given away with an app.
free <- c("MIT", "Apache-2.0", "BSD-2-Clause", "BSD-3-Clause", "ISC", "MPL-2.0", "Unlicense", "CC0-1.0", "0BSD", "Zlib", "WTFPL", "Artistic-2.0")
license_of <- function(text) {
  t <- gsub("\\s+", " ", text)
  if (grepl("GNU (LESSER |AFFERO )?GENERAL PUBLIC LICENSE", t, ignore.case = TRUE)) return("GPL")
  if (grepl("Apache License,? Version 2\\.0", t, ignore.case = TRUE)) return("Apache-2.0")
  if (grepl("The Artistic License 2\\.0", t)) return("Artistic-2.0")
  if (grepl("DO WHAT THE FUCK YOU WANT TO PUBLIC LICENSE", t, ignore.case = TRUE)) return("WTFPL")
  if (grepl("Mozilla Public License,? (Version|v\\.?) ?2\\.0", t, ignore.case = TRUE)) return("MPL-2.0")
  if (grepl("This is free and unencumbered software released into the public domain", t)) return("Unlicense")
  if (grepl("CC0 1\\.0|Creative Commons Zero", t)) return("CC0-1.0")
  if (grepl("Permission to use, copy, modify, and/or distribute this software for any purpose with or without fee", t) && !grepl("copyright notice and this permission notice appear", t)) return("0BSD")
  if (grepl("Permission to use, copy, modify, and/or distribute this software for any purpose", t)) return("ISC")
  if (grepl("Permission is hereby granted, free of charge", t)) return("MIT")
  if (grepl("Neither the name", t) && grepl("Redistribution and use in source and binary forms", t)) return("BSD-3-Clause")
  if (grepl("Redistribution and use in source and binary forms", t)) return("BSD-2-Clause")
  if (grepl("This software is provided 'as-is'", t)) return("Zlib")
  NA_character_
}

# A grammar's sources at its commit, fetched once into the cache.
sources <- function(g) {
  dir <- file.path(cache, "src", paste0(gsub("[^A-Za-z0-9]+", "-", sub("^https?://", "", g$repo)), "-", substr(g$rev, 1, 12)))
  if (file.exists(file.path(dir, ".done"))) return(dir)
  unlink(dir, recursive = TRUE)
  dir.create(dir, recursive = TRUE)
  steps <- list(c("init", "-q"), c("remote", "add", "origin", g$repo), c("fetch", "-q", "--depth", "1", "origin", g$rev), c("checkout", "-q", "FETCH_HEAD"))
  for (s in steps) {
    r <- run("git", s, dir)
    if (!r$ok) {
      unlink(dir, recursive = TRUE)
      return(structure(NA_character_, said = r$said))
    }
  }
  file.create(file.path(dir, ".done"))
  dir
}

# A language's name as it is written where Helix's key, capitalized, is not
# it.
names <- c(
  "json-ld" = "JSON-LD", json5 = "JSON5", textproto = "Protocol Buffer Text", spicedb = "SpiceDB", gomod = "Go Module", gowork = "Go Workspace",
  typespec = "TypeSpec", htmldjango = "Django HTML", "php-only" = "PHP", latex = "LaTeX", bibtex = "BibTeX", lpf = "LPF", tsq = "Tree-sitter Query",
  glsl = "GLSL", wesl = "WESL", wgsl = "WGSL", "llvm-mir" = "LLVM MIR", tablegen = "TableGen", "markdown-rustdoc" = "Rustdoc Markdown",
  "git-rebase" = "Git Rebase", "git-config" = "Git Config", "git-attributes" = "Git Attributes", "git-ignore" = "Git Ignore", iex = "IEx",
  rescript = "ReScript", tfvars = "Terraform Variables", ron = "RON", rmarkdown = "R Markdown", eex = "EEx", heex = "HEEx", gdscript = "GDScript",
  devicetree = "Devicetree", cpon = "CPON", openscad = "OpenSCAD", sshclientconfig = "SSH Config", v = "V", edoc = "EDoc", vhs = "VHS",
  kdl = "KDL", dtd = "DTD", env = ".env", systemd = "systemd", qml = "QML", pem = "PEM", passwd = "passwd", hosts = "hosts", prql = "PRQL",
  po = "Gettext", nasm = "NASM", rst = "reStructuredText", capnp = "Cap'n Proto", vhdl = "VHDL", rego = "Rego", opencl = "OpenCL", gn = "GN",
  fsharp = "F#", t32 = "TRACE32", webc = "WebC", jjdescription = "Jujutsu Description", jq = "jq", todotxt = "todo.txt", strace = "strace",
  dbml = "DBML", log = "Log", hocon = "HOCON", pkl = "Pkl", fidl = "FIDL", ld = "Linker Script", ldif = "LDIF", xtc = "XTC", elisp = "Emacs Lisp",
  gjs = "Glimmer JavaScript", gts = "Glimmer TypeScript", codeql = "CodeQL", csv = "CSV", sourcepawn = "SourcePawn", tlaplus = "TLA+",
  debian = "Debian Control", dunstrc = "dunstrc", luau = "Luau", "rust-format-args" = "Rust Format Arguments", "rust-format-args-macro" = "Rust Format Macro",
  sml = "Standard ML", d = "D", "common-lisp" = "Common Lisp", "godot-resource" = "Godot Resource", "c-sharp" = "C#", cpp = "C++", javascript = "JavaScript",
  typescript = "TypeScript", tsx = "TSX", jsx = "JSX", json = "JSON", jsonc = "JSON with Comments", html = "HTML", css = "CSS", scss = "SCSS", php = "PHP",
  sql = "SQL", toml = "TOML", yaml = "YAML", xml = "XML", ini = "INI", hcl = "HCL", ocaml = "OCaml", "ocaml-interface" = "OCaml Interface",
  powershell = "PowerShell", matlab = "MATLAB", graphql = "GraphQL", protobuf = "Protocol Buffers", cmake = "CMake", llvm = "LLVM", nu = "Nushell",
  "git-commit" = "Git Commit", "git-notes" = "Git Notes", "haskell-persistent" = "Persistent", "docker-compose" = "Docker Compose", ejs = "EJS",
  erb = "ERB", jsdoc = "JSDoc", "markdown-inline" = "Markdown Inline", msbuild = "MSBuild", mojo = "Mojo", cel = "CEL", ponylang = "Pony",
  prisma = "Prisma", wit = "WIT", ungrammar = "Ungrammar", xit = "[x]it!", esdl = "EdgeQL Schema", hurl = "Hurl", fga = "OpenFGA", awk = "AWK",
  purescript = "PureScript", cue = "CUE", dot = "DOT", robot = "Robot Framework", supercollider = "SuperCollider", pkgbuild = "PKGBUILD", ohm = "Ohm", adl = "ADL", gpr = "GNAT Project", koka = "Koka", yuck = "Yuck", uxntal = "Uxntal"
)

# Helix's queries are read by its own engine, which takes a little more
# than tree-sitter's: each pattern here that tree-sitter refuses, and what
# it is written as instead, by language and query.
repairs <- list(
  list(lang = "solidity", query = "highlights", from = "(struct_expression type: ((expression (identifier)) @type .))", to = "(struct_expression type: (expression (identifier)) @type)"),
  # Vue's grammar at its C commit (`moved`) names a directive's argument a value.
  list(lang = "vue", query = "highlights", from = "(directive_argument)", to = "(directive_value)")
)

# A grammar whose scanner is C++ at the commit Helix's release names: the
# tree-sitter that builds WebAssembly compiles C alone, and every one of
# these has since been written in C. Each is taken at the commit here
# (`from` is the commit the release names; --take stops where it has
# changed). Where a later Helix took the grammar at that commit, the
# languages of it take their queries from that Helix too (`helix`);
# otherwise the release's queries are kept, and the test that compiles
# every pack's queries in a product holds them to the grammar (step 4).
later <- "ffcec2edeb996a0169ca50e5d3e707cf1a1fb4b4"
moved <- list(
  ruby = list(from = "206c70771643", repo = "https://github.com/tree-sitter/tree-sitter-ruby", rev = "ad907a69da0c8a4f7a943a7fe012712208da6dee", helix = later),
  php = list(from = "f860e598194f", repo = "https://github.com/tree-sitter/tree-sitter-php", rev = "3f2465c217d0a966d41e584b42d75522f2a3149e", subpath = "php", helix = later),
  beancount = list(from = "f3741a3a68ad", repo = "https://github.com/polarmutex/tree-sitter-beancount", rev = "429cff869513cf9e34a2cf604fbfaaedc467e809", helix = later),
  cmake = list(from = "6e51463ef305", repo = "https://github.com/uyha/tree-sitter-cmake", rev = "c7b2a71e7f8ecb167fad4c97227c838439280175", helix = later),
  elm = list(from = "df4cb639c01b", repo = "https://github.com/elm-tooling/tree-sitter-elm", rev = "6d9511c28181db66daee4e883f811f6251220943", helix = later),
  fortran = list(from = "f0f2f100952a", repo = "https://github.com/stadelmanma/tree-sitter-fortran", rev = "2880b7aab4fb7cc618de1ef3d4c6d93b2396c031", helix = later),
  yaml = list(from = "0e36bed17176", repo = "https://github.com/tree-sitter-grammars/tree-sitter-yaml", rev = "7708026449bed86239b1cd5bce6e3c34dbca6415"),
  vue = list(from = "91fe2754796c", repo = "https://github.com/tree-sitter-grammars/tree-sitter-vue", rev = "ce8011a414fdf8091f4e4071752efc376f4afb08"),
  astro = list(from = "947e93089e60", repo = "https://github.com/virchau13/tree-sitter-astro", rev = "213f6e6973d9b456c6e50e86f19f66877e7ef0ee"),
  org = list(from = "698bb1a34331", repo = "https://github.com/milisims/tree-sitter-org", rev = "64cfbc213f5a83da17632c95382a5a0a2f3357c1"),
  "haskell-persistent" = list(from = "58a6ccfd56d9", repo = "https://github.com/MercuryTechnologies/tree-sitter-haskell-persistent", rev = "577259b4068b2c281c9ebf94c109bd50a74d5857")
)

# What an editor of a language needs beyond its colors, as Helix's languages.toml says it: one step of indent, the marks of a comment, the pairs an open closes (Helix's own six for a language that names none) and the formatter Helix names. A field Helix leaves out is left out.
helix_pairs <- c("()", "[]", "{}", "''", "\"\"", "``")
editing_of <- function(l) {
  words <- function(x) if (is.null(x)) character() else as.character(unlist(x))
  blocks <- l$`block-comment-tokens`
  # One pair is a table, several a list of them; a language or two writes one pair as two words.
  if (is.character(blocks) && length(blocks) == 2) blocks <- list(start = blocks[1], end = blocks[2])
  if (!is.null(blocks$start)) blocks <- list(blocks)
  pairs <- l$`auto-pairs`
  e <- list(
    indent = if (!is.null(l$indent)) list(width = as.integer(l$indent$`tab-width`), unit = l$indent$unit),
    comments = I(unique(c(words(l$`comment-token`), words(l$`comment-tokens`)))),
    blocks = lapply(blocks, function(b) list(start = b$start, end = b$end)),
    # The TOML reader gives a quote that is a value as the quote escaped.
    pairs = I(if (is.list(pairs)) paste0(names(pairs), sub("^\\\\(.)$", "\\1", unlist(pairs))) else if (isFALSE(pairs)) character() else helix_pairs),
    formatter = if (!is.null(l$formatter)) list(command = l$formatter$command, args = I(words(l$formatter$args)))
  )
  Filter(Negate(is.null), e)
}

# --take: every language of a Helix release that has a grammar, with its
# queries (those a query inherits put before its own, as Helix reads them)
# and its grammar's license. A language whose grammar has no license that
# lets it be given away is left out, and said.
if (flag == "--take") {
  if (length(args) < 2) stop_for("--take <helix tag>")
  tag <- args[2]
  # Helix's tree at a tag or a commit, fetched once into the cache.
  helix_at <- function(ref) {
    dir <- file.path(cache, paste0("helix-", substr(ref, 1, 12)))
    if (!dir.exists(dir)) {
      dir.create(dir, recursive = TRUE)
      tar <- tempfile(fileext = ".tar.gz")
      curl::curl_download(sprintf("https://github.com/helix-editor/helix/archive/%s.tar.gz", ref), tar)
      utils::untar(tar, exdir = dir, extras = "--strip-components=1")
    }
    dir
  }
  helix <- helix_at(tag)
  # A file type is an extension or `{ glob = ".." }`; the TOML reader
  # drops the tables of an array that holds both, so each is read as a
  # string marked `glob:` first.
  text <- gsub('\\{ *glob *= *"([^"]*)" *\\}', '"glob:\\1"', readLines(file.path(helix, "languages.toml"), warn = FALSE))
  plain_toml <- tempfile(fileext = ".toml")
  writeLines(text, plain_toml)
  toml <- RcppTOML::parseTOML(plain_toml)
  grammars <- list()
  for (g in toml$grammar) if (!is.null(g$source$git)) grammars[[g$name]] <- list(repo = g$source$git, rev = g$source$rev, subpath = if (is.null(g$source$subpath)) "" else g$source$subpath)
  for (name in names(moved)) {
    m <- moved[[name]]
    if (is.null(grammars[[name]])) next
    if (!startsWith(grammars[[name]]$rev, m$from)) stop_for("Helix ", tag, " names another commit of ", name, "'s grammar; see whether it is still C++ and mend `moved`")
    grammars[[name]]$repo <- m$repo
    grammars[[name]]$rev <- m$rev
    if (!is.null(m$subpath)) grammars[[name]]$subpath <- m$subpath
  }
  query_text <- function(lang, kind, seen = character(), root = helix) {
    path <- file.path(root, "runtime", "queries", lang, paste0(kind, ".scm"))
    if (!file.exists(path) || lang %in% seen) return("")
    lines <- readLines(path, warn = FALSE)
    inherits <- sub("^;+ *inherits *: *", "", grep("^;+ *inherits *:", lines, value = TRUE))
    parents <- trimws(unlist(strsplit(inherits, ",")))
    body <- paste(lines[!grepl("^;+ *inherits *:", lines)], collapse = "\n")
    paste(c(vapply(parents, function(p) query_text(p, kind, c(seen, lang), root), ""), body), collapse = "\n\n")
  }
  langs <- Filter(function(l) {
    g <- if (is.null(l$grammar)) l$name else l$grammar
    !is.null(grammars[[g]]) && file.exists(file.path(helix, "runtime", "queries", l$name, "highlights.scm"))
  }, toml$language)
  cat(length(langs), "languages with a grammar and highlights; fetching their sources\n")
  dir.create(file.path(cache, "src"), recursive = TRUE, showWarnings = FALSE)
  grammar_of <- function(l) if (is.null(l$grammar)) l$name else l$grammar
  wanted <- unique(vapply(langs, grammar_of, ""))
  # One fetch a repository and commit: grammars that share one (TypeScript
  # and TSX) would fetch into one folder at once.
  where <- vapply(wanted, function(name) paste(grammars[[name]]$repo, grammars[[name]]$rev), "")
  fetched <- parallel::mclapply(unique(where), function(w) sources(grammars[[wanted[match(w, where)]]]), mc.cores = cores)
  got <- fetched[match(where, unique(where))]
  names(got) <- wanted
  old <- jsonlite::fromJSON(if (file.exists(manifest)) manifest else '{"release":"grammars-v1","languages":[]}', simplifyVector = FALSE)
  rows <- list()
  left <- character()
  unlink(list.dirs(home, recursive = FALSE), recursive = TRUE)
  for (l in langs) {
    name <- grammar_of(l)
    # The Helix its queries come from: a later one for a grammar `moved` names one for.
    at <- if (!is.null(moved[[name]]$helix)) moved[[name]]$helix else tag
    root <- if (identical(at, tag)) helix else helix_at(at)
    g <- grammars[[name]]
    src <- got[[name]]
    if (is.na(src)) {
      left <- c(left, sprintf("%s: its repository did not come (%s)", l$name, attr(src, "said")))
      next
    }
    files <- list.files(c(src, file.path(src, g$subpath)), "^(LICEN[CS]E|COPYING)", full.names = TRUE, ignore.case = TRUE)
    files <- unique(files[!dir.exists(files)])
    kind <- if (length(files)) license_of(paste(readLines(files[1], warn = FALSE), collapse = "\n")) else NA
    # With no license's file, the license its package declares, said in a
    # file of its own with where it is declared.
    declared <- NA
    if (!length(files)) {
      for (meta in file.path(c(src, file.path(src, g$subpath)), c("package.json", "tree-sitter.json"))) {
        if (!file.exists(meta) || !is.na(declared)) next
        m <- tryCatch(jsonlite::fromJSON(meta, simplifyVector = FALSE), error = function(e) list())
        found <- if (!is.null(m$license)) m$license else m$metadata$license
        if (is.character(found) && length(found) == 1) declared <- found
      }
      if (!is.na(declared) && declared %in% free) kind <- declared
    }
    if (is.na(kind) || !kind %in% free) {
      left <- c(left, sprintf("%s: its grammar's license is %s", l$name, if (is.na(kind)) "not one this takes, or there is none" else kind))
      next
    }
    key <- gsub("[^a-z0-9]+", "-", tolower(l$name))
    dir.create(file.path(home, key), recursive = TRUE)
    if (length(files)) {
      file.copy(files[1], file.path(home, key, "LICENSE.txt"))
    } else {
      writeLines(c(sprintf("The grammar of %s is under the %s license, as its repository declares in its package at %s:", l$name, kind, g$rev), g$repo, "", sprintf("The license's text: https://spdx.org/licenses/%s.html", kind)), file.path(home, key, "LICENSE.txt"))
    }
    file.copy(file.path(helix, "LICENSE"), file.path(home, key, "QUERIES-LICENSE.txt"))
    for (q in queries) {
      text <- query_text(l$name, q, root = root)
      for (r in Filter(function(r) r$lang == l$name && r$query == q, repairs)) {
        if (!grepl(r$from, text, fixed = TRUE)) stop_for("the repair of ", l$name, "'s ", q, " no longer applies")
        text <- gsub(r$from, r$to, text, fixed = TRUE)
      }
      if (nzchar(trimws(text))) writeLines(text, file.path(home, key, paste0(q, ".scm")))
    }
    types <- as.character(unlist(l$`file-types`))
    plain <- types[!startsWith(types, "glob:")]
    globs <- sub("^glob:", "", types[startsWith(types, "glob:")])
    before <- Filter(function(r) identical(r$key, key), old$languages)
    rows[[length(rows) + 1]] <- list(
      key = key,
      name = if (l$name %in% names(names)) names[[l$name]] else tools::toTitleCase(gsub("[-_]", " ", l$name)),
      grammar = name,
      extensions = I(as.character(sort(unique(tolower(plain))))),
      globs = I(as.character(sort(unique(globs)))),
      license = kind,
      source = list(repo = g$repo, rev = g$rev, subpath = g$subpath),
      queries = sprintf("https://github.com/helix-editor/helix/tree/%s/runtime/queries/%s", at, l$name),
      editing = editing_of(l),
      symbol = if (length(before)) before[[1]]$symbol else NULL,
      pack = if (length(before)) before[[1]]$pack else NULL,
      failed = if (length(before)) before[[1]]$failed else NULL
    )
  }
  old$helix <- tag
  old$languages <- rows
  writeLines(jsonlite::toJSON(old, auto_unbox = TRUE, pretty = 2, digits = NA, null = "null"), manifest)
  writeLines(left, file.path(out, "left-out.txt"))
  cat("took", length(rows), "languages from Helix", tag, "; left out", length(left), "(", file.path(out, "left-out.txt"), ")\n")
  quit(status = 0)
}

grammars <- jsonlite::fromJSON(manifest, simplifyVector = FALSE)
keys <- vapply(grammars$languages, `[[`, "", "key")
if (anyDuplicated(keys)) stop_for("a key twice in grammars.json: ", keys[duplicated(keys)])
extra <- setdiff(list.dirs(home, full.names = FALSE, recursive = FALSE), keys)
if (length(extra)) stop_for("a folder grammars.json does not name: ", paste(extra, collapse = ", "))

# A compile watched while it runs: stopped past `most_bytes` of memory or
# `most_seconds`, since a few grammars' sources take the compiler to tens
# of gigabytes, nearly all of it the optimizer's. One stopped is compiled
# again alone and unoptimized (`--debug`), with `roomy_bytes` and
# `roomy_seconds`, as is one past `alone`; past those it is left out. The
# runtime compiles a grammar's WebAssembly again as it loads it, optimizing
# it then.
most_bytes <- 8e9
most_seconds <- 300
roomy_bytes <- 24e9
roomy_seconds <- 600
compile <- function(args, dir, bytes = most_bytes, seconds = most_seconds) {
  p <- processx::process$new(tree_sitter, args, wd = dir, stdout = "|", stderr = "2>&1", cleanup_tree = TRUE)
  started <- Sys.time()
  over <- NULL
  while (p$is_alive()) {
    p$wait(1000)
    tree <- tryCatch(c(list(p$as_ps_handle()), ps::ps_children(p$as_ps_handle(), recursive = TRUE)), error = function(e) list())
    used <- sum(vapply(tree, function(h) tryCatch(as.numeric(ps::ps_memory_info(h)[["rss"]]), error = function(e) 0), 0))
    if (used > bytes) over <- sprintf("it took more than %.0f GB to compile", bytes / 1e9)
    if (difftime(Sys.time(), started, units = "secs") > seconds) over <- sprintf("it took more than %d seconds to compile", as.integer(seconds))
    if (!is.null(over)) {
      p$kill_tree()
      return(list(ok = FALSE, said = over, all = over))
    }
  }
  all <- p$read_all_output()
  said <- paste(utils::tail(strsplit(all, "\n")[[1]], 6), collapse = "\n")
  list(ok = identical(p$get_exit_status(), 0L), said = said, all = all)
}

# What a scanner may call that the WebAssembly runtime does not give it:
# a letter's class, and writing for debugging, which does nothing there.
# Appended to the copy of the scanner in the cache, never to a grammar's
# own repository, for a grammar that asks for any of them and nothing else.
shims <- c(
  isalnum = "int isalnum(int c) { return iswalnum(c); }",
  isalpha = "int isalpha(int c) { return iswalpha(c); }",
  isdigit = "int isdigit(int c) { return c >= '0' && c <= '9'; }",
  isxdigit = "int isxdigit(int c) { return (c >= '0' && c <= '9') || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F'); }",
  isspace = "int isspace(int c) { return c == ' ' || (c >= '\\t' && c <= '\\r'); }",
  isupper = "int isupper(int c) { return c >= 'A' && c <= 'Z'; }",
  islower = "int islower(int c) { return c >= 'a' && c <= 'z'; }",
  ispunct = "int ispunct(int c) { return c > 32 && c < 127 && !iswalnum(c); }",
  tolower = "int tolower(int c) { return (int)towlower(c); }",
  toupper = "int toupper(int c) { return (int)towupper(c); }",
  stderr = "FILE *const stderr = 0;",
  stdout = "FILE *const stdout = 0;",
  fwrite = "size_t fwrite(const void *p, size_t s, size_t n, FILE *f) { (void)p; (void)s; (void)f; return n; }",
  fprintf = "int fprintf(FILE *f, const char *s, ...) { (void)f; (void)s; return 0; }",
  printf = "int printf(const char *s, ...) { (void)s; return 0; }",
  fflush = "int fflush(FILE *f) { (void)f; return 0; }",
  fputs = "int fputs(const char *s, FILE *f) { (void)s; (void)f; return 0; }",
  fputc = "int fputc(int c, FILE *f) { (void)f; return c; }",
  putchar = "int putchar(int c) { return c; }",
  puts = "int puts(const char *s) { (void)s; return 0; }",
  abort = "void abort(void) { __builtin_trap(); }",
  wcscmp = "int wcscmp(const wchar_t *a, const wchar_t *b) { while (*a && *a == *b) { a++; b++; } return (int)*a - (int)*b; }"
)
missing_of <- function(said) {
  lines <- strsplit(said, "\n")[[1]]
  from <- grep("Missing symbols", lines)
  to <- grep("Available symbols", lines)
  if (!length(from) || !length(to)) return(character())
  trimws(lines[(from[1] + 1):(to[1] - 1)][nzchar(trimws(lines[(from[1] + 1):(to[1] - 1)]))])
}
shim <- function(dir, missing) {
  scanner <- file.path(dir, "src", "scanner.c")
  if (!length(missing) || !file.exists(scanner) || !all(missing %in% names(shims))) return(FALSE)
  text <- readLines(scanner, warn = FALSE)
  if (any(grepl("grammar-packs.R shims", text, fixed = TRUE))) return(FALSE)
  writeLines(c(text, "", "/* grammar-packs.R shims: what the WebAssembly runtime does not give a scanner. */", "#include <stdio.h>", "#include <wchar.h>", "#include <wctype.h>", paste0("#undef ", missing), unname(shims[missing])), scanner)
  TRUE
}

# A grammar compiled once for every language that uses it, kept under its
# commit: the name it calls itself by (its `tree_sitter_<name>` function)
# and the file. A compile that failed is said in a file beside where its
# WebAssembly would be, and not tried again; remove the file to try it. One
# stopped for its memory or its time is tried again with more of either.
build <- function(g, bytes = most_bytes, seconds = most_seconds) {
  plain <- bytes > most_bytes
  wasm <- file.path(cache, "wasm", paste0(gsub("[^A-Za-z0-9]+", "-", sub("^https?://", "", g$repo)), "-", substr(g$rev, 1, 12), if (nzchar(g$subpath)) paste0("-", gsub("[^A-Za-z0-9]+", "-", g$subpath)) else "", ".wasm"))
  failed <- paste0(wasm, ".failed")
  if (file.exists(failed)) {
    why <- paste(readLines(failed, warn = FALSE), collapse = " | ")
    cap <- suppressWarnings(as.numeric(sub(".*more than ([0-9.]+) (GB|seconds).*", "\\1", why)))
    roomier <- !is.na(cap) && ((grepl("GB to compile", why) && cap * 1e9 < bytes) || (grepl("seconds to compile", why) && cap < seconds))
    if (!roomier) return(list(error = why))
    unlink(failed)
  }
  fail <- function(why) {
    dir.create(dirname(wasm), recursive = TRUE, showWarnings = FALSE)
    writeLines(why, failed)
    list(error = why)
  }
  src <- sources(g)
  if (is.na(src)) return(list(error = attr(src, "said")))
  dir <- if (nzchar(g$subpath)) file.path(src, g$subpath) else src
  json <- file.path(dir, "src", "grammar.json")
  if (!file.exists(file.path(dir, "src", "parser.c"))) {
    r <- run(tree_sitter, "generate", dir)
    if (!r$ok) return(fail(paste("generate:", r$said)))
  }
  if (!file.exists(json)) return(fail("no src/grammar.json"))
  if (file.size(file.path(dir, "src", "parser.c")) > largest) return(fail("its grammar is too large to compile to WebAssembly"))
  # The function a grammar's module exports, `tree_sitter_<name>`, has `_`
  # where its name has `-`.
  symbol <- gsub("-", "_", jsonlite::fromJSON(json, simplifyVector = FALSE)$name)
  if (!file.exists(wasm)) {
    dir.create(dirname(wasm), recursive = TRUE, showWarnings = FALSE)
    args <- c("build", "--wasm", if (plain) "--debug", "-o", paste0(wasm, ".part"), ".")
    r <- compile(args, dir, bytes, seconds)
    if (!r$ok && shim(dir, missing_of(r$all))) r <- compile(args, dir, bytes, seconds)
    if (!r$ok || !file.exists(paste0(wasm, ".part"))) {
      gone <- missing_of(r$all)
      return(fail(if (length(gone)) paste("its scanner calls what WebAssembly does not have:", paste(gone, collapse = ", ")) else paste("build:", r$said)))
    }
    file.rename(paste0(wasm, ".part"), wasm)
  }
  list(symbol = symbol, wasm = wasm)
}

# The zip of one language, made from copies that all have one date.
pack <- function(key, paths, as) {
  stage <- tempfile("pack")
  dir.create(stage)
  on.exit(unlink(stage, recursive = TRUE))
  file.copy(paths, file.path(stage, as))
  names <- sort(as, method = "radix")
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
if (flag %in% c("", "--check")) {
  ids <- vapply(grammars$languages, function(l) paste(l$source$repo, l$source$rev, l$source$subpath), "")
  each <- grammars$languages[!duplicated(ids)]
  big <- vapply(each, function(l) {
    src <- sources(l$source)
    parser <- file.path(src, l$source$subpath, "src", "parser.c")
    !is.na(src) && file.exists(parser) && file.size(parser) > alone
  }, TRUE)
  built <- vector("list", length(each))
  built[!big] <- parallel::mclapply(each[!big], function(l) build(l$source), mc.cores = cores)
  built[big] <- lapply(each[big], function(l) build(l$source, roomy_bytes, roomy_seconds))
  stopped <- vapply(built, function(b) !is.null(b$error) && grepl("more than [0-9.]+ (GB|seconds) to compile", b$error), TRUE)
  built[stopped] <- lapply(each[stopped], function(l) build(l$source, roomy_bytes, roomy_seconds))
  names(built) <- ids[!duplicated(ids)]
  failed <- character()
  made <- list()
  for (i in seq_along(grammars$languages)) {
    l <- grammars$languages[[i]]
    b <- built[[ids[i]]]
    # One that did not build stays, with no pack and the reason.
    l$symbol <- NULL
    l$pack <- NULL
    l$failed <- NULL
    if (!is.null(b$error)) {
      l$failed <- gsub("\n", " | ", b$error)
      failed <- c(failed, sprintf("%s: %s", l$key, l$failed))
    } else {
      here <- file.path(home, l$key)
      words <- list.files(here, "\\.(scm|txt)$", full.names = TRUE)
      l$symbol <- b$symbol
      l$pack <- pack(l$key, c(b$wasm, words), c("grammar.wasm", basename(words)))
    }
    made[[length(made) + 1]] <- l
  }
  if (length(failed)) {
    writeLines(failed, file.path(out, "failed.txt"))
    cat(length(failed), "grammars did not build and have no pack:", file.path(out, "failed.txt"), "\n")
  }
  if (flag == "--check") {
    if (!isTRUE(all.equal(made, grammars$languages, check.attributes = FALSE))) stop_for("grammars.json does not say what the packs are: run this without --check")
    cat("grammars.json agrees with", length(made), "languages\n")
    quit(status = 0)
  }
  grammars$languages <- made
  writeLines(jsonlite::toJSON(grammars, auto_unbox = TRUE, pretty = 2, digits = NA, null = "null"), manifest)
  packed <- Filter(function(l) !is.null(l$pack), made)
  cat(sprintf("%d packs, %.1f MB in all\n", length(packed), sum(vapply(packed, function(l) l$pack$bytes, 0)) / 1e6))
}

if (flag == "--rust") {
  if (length(args) < 2) stop_for("--rust <file> [--but <key>..]")
  but <- if (length(args) > 3 && args[3] == "--but") args[-(1:3)] else character()
  missing <- setdiff(but, keys)
  if (length(missing)) stop_for("no such language: ", paste(missing, collapse = ", "))
  ls <- Filter(function(l) !l$key %in% but && !is.null(l$pack), grammars$languages)
  words <- function(x) paste0("&[", paste(sprintf('"%s"', unlist(x)), collapse = ", "), "]")
  rows <- vapply(ls, function(l) sprintf('    Grammar { key: "%s", name: "%s", symbol: "%s", extensions: %s, globs: %s, bytes: %d, sha256: "%s" },', l$key, l$name, l$symbol, words(l$extensions), words(l$globs), as.integer(l$pack$bytes), l$pack$sha256), "")
  writeLines(c(
    "//! The languages this product fetches a grammar for, each pack with its",
    "//! size and SHA-256, and the release they are on. Written by the studio's",
    "//! standards (`scripts/grammar-packs.R --rust`): run that again, edit",
    "//! nothing here.",
    "",
    "use crate::grammars::Grammar;",
    "",
    sprintf('pub const RELEASE: &str = "https://github.com/%s/releases/download/%s";', repo, grammars$release),
    "",
    "pub const GRAMMARS: &[Grammar] = &[",
    rows,
    "];"
  ), args[2])
  cat("wrote", args[2], "with", length(ls), "languages from", grammars$release, "\n")
}

# --editing: every language's editing for a product's core, the carried and the fetched alike, since an editor indents and closes pairs in a language whatever brought its colors. Its indent query goes in whole: the queries of every language together are a few tens of kilobytes.
if (flag == "--editing") {
  if (length(args) < 2) stop_for("--editing <file>")
  text_of <- function(x) {
    x <- gsub("\\\\", "\\\\\\\\", x)
    x <- gsub("\"", "\\\\\"", x)
    x <- gsub("\t", "\\\\t", x)
    sprintf("\"%s\"", x)
  }
  char_of <- function(x) sprintf("'%s'", switch(x, "'" = "\\'", "\\" = "\\\\", x))
  raw_of <- function(x) {
    marks <- "#"
    while (grepl(paste0("\"", marks), x, fixed = TRUE)) marks <- paste0(marks, "#")
    sprintf("r%s\"%s\"%s", marks, x, marks)
  }
  list_of <- function(x) paste0("&[", paste(x, collapse = ", "), "]")
  rows <- vapply(grammars$languages, function(l) {
    e <- l$editing
    pairs <- vapply(unlist(e$pairs), function(p) {
      two <- strsplit(p, "")[[1]]
      sprintf("(%s, %s)", char_of(two[1]), char_of(two[2]))
    }, "")
    blocks <- vapply(e$blocks, function(b) sprintf("(%s, %s)", text_of(b$start), text_of(b$end)), "")
    formatter <- if (is.null(e$formatter)) "None" else sprintf("Some((%s, %s))", text_of(e$formatter$command), list_of(text_of(unlist(e$formatter$args))))
    indents <- file.path(home, l$key, "indents.scm")
    query <- if (file.exists(indents)) raw_of(paste(readLines(indents, warn = FALSE), collapse = "\n")) else "\"\""
    sprintf(
      "    Lang { key: %s, unit: %s, tab_width: %d, comments: %s, blocks: %s, pairs: %s, formatter: %s, indents: %s },",
      text_of(l$key), if (is.null(e$indent)) "None" else sprintf("Some(%s)", text_of(e$indent$unit)), if (is.null(e$indent)) 4L else as.integer(e$indent$width),
      list_of(text_of(unlist(e$comments))), list_of(blocks), list_of(pairs), formatter, query
    )
  }, "")
  dir.create(dirname(args[2]), recursive = TRUE, showWarnings = FALSE)
  writeLines(c(
    "//! Every language's editing, as Helix's release names it in the studio's grammars: one step of indent, the marks of a comment, the pairs an open closes, the formatter Helix names, and the query that says where a new line starts. Written by the studio's standards (`scripts/grammar-packs.R --editing`): run that again, edit nothing here. The queries are Helix's, under the Mozilla Public License 2.0.",
    "",
    "use super::Lang;",
    "",
    sprintf("pub const HELIX: &str = %s;", text_of(grammars$helix)),
    "",
    "pub const LANGS: &[Lang] = &[",
    rows,
    "];"
  ), args[2])
  cat("wrote", args[2], "with", length(rows), "languages from Helix", grammars$helix, "\n")
}

if (flag == "--publish") {
  gh <- function(...) suppressWarnings(system2("gh", c(...), stdout = TRUE, stderr = TRUE))
  failed <- function(x) !is.null(attr(x, "status"))
  if (!failed(gh("release", "view", grammars$release, "-R", repo))) stop_for(grammars$release, " is published already: a published pack is never replaced. Name the next one in grammars.json")
  notes <- "The grammars the studio's products fetch to color a language's code, a pack each: the grammar compiled to WebAssembly, its queries and its licenses. grammars.json says what is in each, with its SHA-256. These files are never replaced."
  zips <- file.path(out, unlist(lapply(grammars$languages, function(l) l$pack$file)))
  sent <- gh("release", "create", grammars$release, "-R", repo, "--prerelease", "--title", shQuote(paste("Grammars", sub("^grammars-", "", grammars$release))), "--notes", shQuote(notes), shQuote(zips), manifest)
  if (failed(sent)) stop_for(paste(sent, collapse = "\n"))
  cat("published", length(zips), "packs on", grammars$release, "\n")
}
