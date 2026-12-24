# Grammars

How the studio's grammars are kept and how a product gets them: `assets/grammars/`, `scripts/grammar-packs.R`, and in the template `grammars.rs`, `grammar_packs.rs` and `editing.rs` (core) and the vendored toolkit's `highlighter/wasm.rs`. A grammar is what colors a language's code: a parser of the language, compiled to WebAssembly, and its queries, which say what each part of the code is. The same release of Helix gives every language its editing too: where a new line starts, the pairs an open closes, its comments and its formatter (Editing, below).

A product carries the grammars of the languages it meets most, compiled into it, and fetches every other one from here the first time a file of it is opened. The languages are Helix's: its list of languages, the commit of each grammar it builds, and its queries, taken whole from one of its releases.

## Rules

- **A published pack is never replaced.** An app takes only the bytes whose SHA-256 it was built with, so a pack changed in place is refused by every copy out there. A language added or changed goes out with all the others under the next release's name.
- **A grammar comes here first.** A product never fetches a grammar from a grammar's repository, another product or a person's machine. Two products that each fetched their own come apart the day one is updated.
- **Each license goes with its files,** in the folder and in the pack: the grammar's (`LICENSE.txt`) and the queries' (`QUERIES-LICENSE.txt`, Helix's MPL 2.0). Only a license that lets a file be given away with an app is taken: MIT, Apache 2.0, BSD, ISC, MPL 2.0, the Unlicense, CC0, 0BSD, zlib, WTFPL and the Artistic License 2.0. A grammar under the GPL, or with no license, is left out. A grammar whose repository has no license's file but whose package declares one of these is taken, and its `LICENSE.txt` says where it is declared.
- **A key is for good.** It is Helix's name of the language, lowercase with dashes: it names the folder, the pack, the folder on a person's disk and the name the highlighter knows the language by, so a code block in markdown that names it is colored too.
- **The sources are fixed, the WebAssembly is made.** The repository holds each language's grammar repository and commit, its queries and its licenses. The `.wasm` files are built from those by the script and are never committed: a few hundred megabytes of them would be in every clone for good.
- **A grammar's scanner is C.** The tree-sitter that builds WebAssembly compiles C alone, and a grammar whose scanner was C++ at the commit Helix's release names is taken at a later commit of its repository, or of the one it moved to, whose scanner is C (`moved` in the script): YAML, Ruby, PHP, CMake, Elm, Fortran, Vue, Astro, Org, Beancount and Persistent at grammars-v1. Where a later Helix took the grammar at that commit, its languages take their queries from that Helix too; otherwise the release's queries are kept and held to the grammar by the test of step 4. `--take` stops where the release names another commit of one of them.
- **Every pack's queries compile in the products' runtime.** Helix reads its queries with an engine of its own, which takes a little more than tree-sitter's; a pattern tree-sitter refuses is written again in the script's `repairs`, by language and query, and `--take` stops where a repair no longer applies. A product holds every pack to this with a test that unpacks and loads each (step 4).
- **A fetch never holds the window.** A file of a language that is not here shows plain, with a pill at its corner that fetches it; a failed fetch leaves the pill to be pressed again.

## What is here

```
assets/grammars/
  grammars.json          the manifest: the release's name, the Helix release, and every language
  <key>/                 one language
    highlights.scm       what each part of its code is, those its queries inherit first
    injections.scm       code of another language inside it, where it has any
    locals.scm           a name's definition and its uses, where it has any
    indents.scm          where a new line starts, where it has any
    textobjects.scm      the parts of its code a selection grows to (a function, a class, an argument), where it has any
    LICENSE.txt          its grammar's license
    QUERIES-LICENSE.txt  its queries' license
scripts/grammar-packs.R  takes the languages, builds the packs, writes the manifest, a product's list and its table of editing
dist/grammars/           the packs and the grammars' sources and builds, made and never committed
```

In `grammars.json` a language has its key, its name, its grammar's name, the extensions and the file names (`globs`) written in it, its license, its grammar's repository, commit and folder, where its queries came from, and its editing as Helix's `languages.toml` says it (`editing`: one step of indent and the columns of a tab, the marks of a line comment and the pairs of a block comment, the pairs an open closes, Helix's own six where it names none, and the formatter Helix names, where it names one); the name its grammar calls itself by (`symbol`) and its pack are written by the script, or, for a grammar that did not build, why (`failed`) and no pack. In a file name a star stands anywhere (`.*ignore`) and capitals count, and an extension two languages have is given to the likelier in `grammars.rs` (`SHARED`).

What a pack holds: `grammar.wasm`, the queries the language has, and the two licenses.

## The release

The packs are on this repository's GitHub release named in `grammars.json` (`grammars-v1`), a prerelease: `https://github.com/alkaline-software/standards/releases/download/grammars-v1/<key>.zip`, with `grammars.json` beside them.

What it weighs, at grammars-v1: the 249 packs are 18 MB to fetch and 173 MB unpacked, nearly all of it the grammars' WebAssembly; a pack is 30 KB to fetch at the middle and 143 KB unpacked, the largest (Verilog) 706 KB. A product fetches a language the first time a file of it opens, so a person who writes in five languages keeps about a megabyte.

Building needs the tree-sitter command line of the version the products' runtime is (`tree-sitter` 0.26, `TREE_SITTER` names another), which fetches the WebAssembly compiler the first time it builds, and `git` and `zip`.

Taking the languages from a newer Helix release, or adding one:

1. `Rscript scripts/grammar-packs.R --take <helix tag>`. It fetches Helix's release, every grammar's repository at its commit, and writes `assets/grammars/` anew. It says in `dist/grammars/left-out.txt` which languages it left out and why.
2. Where the release `grammars.json` names is published, name the next one (`grammars-v2`).
3. `Rscript scripts/grammar-packs.R`. It builds every grammar, four at a time and one past 20 MB of source alone, and packs them. A compile is stopped past 8 GB of memory or five minutes: a few grammars take the compiler's optimizer to tens of gigabytes. One stopped, and one past 20 MB, is compiled alone and unoptimized (`tree-sitter build --debug`), stopped past 24 GB or ten minutes; the runtime compiles a grammar's WebAssembly again as it loads it, optimizing it then. One past 60 MB of source is not compiled. A scanner that calls what the WebAssembly runtime does not give it (a letter's class such as `isalnum`, or `printf` for debugging) has those added to the cache's copy of it, as small functions that do the same or nothing, and is compiled again; a scanner written in C++ is not compiled at all. A grammar that does not build stays in `grammars.json` with why and no pack, is said in `dist/grammars/failed.txt`, and is not tried again until the `.failed` file beside where its WebAssembly would be is removed. Then again with `--check`.
4. Try the packs in a product (below): every one loads and its queries compile, then a file of one is colored in the window. Then commit, and on the person's word `Rscript scripts/grammar-packs.R --publish`. It stops where that release exists.
5. A product moves to the new release when its `grammar_packs.rs` is next written. The old one stays for the copies built with it.

## In a product

| File | What it does |
|---|---|
| `<app>-core/src/grammar_packs.rs` | the release and the languages this product fetches, each with its size and sum. Written by the script, never by hand |
| `<app>-core/src/grammars.rs` | `for_path`, `named`, `has`, `here`, `read` and `fetch`: a file's language by its whole name, then the start or end of its name, then its longest extension; a pack to a file, its sum taken as it comes, unpacked beside its folder and renamed into place at `<home>/grammars/<key>/`. `<APP>_GRAMMARS` names another address for a probe |
| the vendored toolkit's `highlighter/wasm.rs` | `load_wasm_language`, a language from a `.wasm` file, and `parser_for`, the parser every highlighter makes, with a store of the WebAssembly runtime where its language needs one. Behind the toolkit's `tree-sitter-wasm` feature, off by default: it brings in the runtime, wasmtime |
| the app | at launch, on a thread of its own, every language that is here compiled and registered under its key (`LanguageRegistry::register`); a file of a language not here shows plain, with a pill at the code's corner that fetches it, a line along the pill's foot as it comes; once it is here, every tab of the language colored at once |

`grammar_packs.rs` for every language, less those the product carries:

```
Rscript scripts/grammar-packs.R --rust ../<app>/crates/<app>-core/src/grammar_packs.rs --but <key> <key> ..
```

A language a product carries is compiled into it from its crate, with the crate's queries where it has them. Carried are the languages its people meet most; the toolkit's `tree-sitter-languages` feature carries some thirty.

### Moving a product to them

1. Turn on the toolkit's `tree-sitter-wasm` feature in the app's `Cargo.toml`. The vendored toolkit has `highlighter/wasm.rs` from the template's; a product whose toolkit is older takes the file and the three parsers made by `parser_for`, as the template's `UPSTREAM.md` says.
2. Copy `grammars.rs` from the template into its core and write its `grammar_packs.rs` with the line above, naming every language it carries after `--but`.
3. Where the app finds a file's language, ask `grammars::for_path` for a file it has no language for, and let the editor take the key as the language's name.
4. Register the languages that are here at launch, and show the pill for one that is not, as the table above says.
5. Try it with no network, with a pack cut short, with the folder of fetched grammars removed while a file of one is open, and with a code block of a fetched language in markdown. To try it before a release is published, serve `dist/grammars/` (`python3 -m http.server -d dist/grammars`) and set `<APP>_GRAMMARS` to it.

## Editing

What a product's code editor does for a language beyond coloring it, the same for every language the grammars know: the line Enter starts begins where the language puts it, an open bracket or quote closes as it is typed and goes around a selection, a comment goes on and comes off, and the file is put in its formatter's form when it is saved. The data is Helix's, from the release the grammars come from; the code is the template's `editing.rs`.

### Rules

- **A keystroke never waits on a parser or a program.** Enter reads the language's indent query over the tree the editor already has for the text as it is. Where the editor has no tree of the text as it is, where the text around the caret does not parse (a block just opened has no close yet), or where the language has no indent query, the words of the line decide: a step deeper after an open bracket, and after a `:` in the languages whose blocks it opens. A file that is being typed rarely parses, and a keystroke that waited on a parse would be felt.
- **Format on save never loses text.** The formatter's output takes the text's place only when the program ended well and wrote something. A program that is not on the machine, that fails (most often because the text does not parse) or that runs past its time saves the file as typed, with the reason.
- **A missing formatter is said once.** Settings says beside a language that its program is not on this machine (`editing::missing`); a save says nothing of it. A save that failed says why once, where the window says what a press did (`docs/design.md`).
- **A formatter is the language's own or the one its people use, at its defaults.** What it does to spacing and line breaks is its to decide, and none is written here. It runs in the file's folder, so it finds the project's own settings.
- **Every language is in the table.** `editing/langs.rs` holds all of them, the carried and the fetched alike: an editor indents and closes pairs in a language whatever brought its colors. It is written by the script and never by hand.
- **A query keeps what its grammar has.** A language a product carries is compiled from its crate, often of another commit than the one Helix wrote the indent query for, and tree-sitter refuses a whole query for one node it does not have (Julia, Dart, Fortran, Protocol Buffers and Svelte). `IndentQuery::new` takes out each pattern that names a node, a token or a field the grammar does not have, the element of an alternation alone where it is one, and keeps the rest. A product holds each language it carries to compiling its query, with a test.
- **The tree is the text's or none.** The toolkit's highlighter moves its tree along with each edit and parses again a moment later; a tree only moved is not the text's, and an indent read from it is wrong. The toolkit hands the tree on only where it was parsed from the text as it is (`InputHighlighter::tree_now`), and the words of the line decide otherwise.
- **A save waits on its formatter off the window's thread.** A formatter that is a program can take seconds. The save runs it on a thread and writes the file when it answers; text typed meanwhile is written as it is, unformatted, and a close that asked for the save waits for its end.

### What a product gets

| In `editing.rs` | What it does |
|---|---|
| `unit` | one step of indent for a file: the file's own when it has one, else the language's |
| `enter` and `IndentQuery` | what Enter at the caret starts: the new line's indent, and, between an open and its close, the indent of the line the close moves down to. `IndentQuery::new` compiles the language's query (`lang(key).indents`) for its grammar, once, off the main thread, leaving out what the grammar does not have. The query is read as Helix's guide to indent queries says (its captures, scopes and predicates), against the indent of a line above as Helix's `hybrid` does, so a file indented its own way is followed |
| `by_words` | the indent by the words of the line alone, which `enter` falls back to |
| `typed`, `deletes_pair`, `surround` | an open typed closes when no letter or digit follows it, and a quote also when none comes before it, so an apostrophe stays one; a close typed before the same close steps over it; Backspace between an open and its close takes both; an open typed over a selection goes around it. Prose (markdown and its kind) closes no quote or backtick and goes around a selection with its marks of emphasis too |
| `comment_marks`, `toggle_comment` | the language's line comment and block comment, and whole lines with a comment put on or taken off |
| `FORMATTERS`, `formatter`, `missing`, `format` | the studio's formatter of each language, else the one Helix names; the program a language lacks on this machine; and the text of a file as its formatter writes it (`Formatted`), run with the text on its standard input, a time limit and `process::command` |
| `find_program` | a program on the person's path and the folders their tools are put in, then the copy fetched for every app (`formatters::here`): the person's own comes first |
| the vendored toolkit's `set_next_line_indent` | the editor asks the app for a new line's indent with the text, the caret and the highlighter's tree of the text as it is (`NewLine`), and takes the indent and, between a pair, the close's line (`NextLine`) |

The typing of pairs is the toolkit's own (`AutoPairs`, VS Code's rules: an open closes only before a space or a close, and a close is stepped over only where the editor put it), given the table's pairs (`pairs`, `surround_pairs`): `typed` and `deletes_pair` are the same rules for an editor that is not the toolkit's, and step over any close.

The studio's formatters, each a program that reads the text on its standard input:

| Languages | By |
|---|---|
| R | Air |
| Python | Ruff |
| Rust | rustfmt |
| Go | gofmt |
| C and C++ | clang-format |
| JavaScript, TypeScript, JSX, TSX, JSON, CSS, SCSS, HTML, Vue, GraphQL, Markdown, YAML | Prettier |
| TOML | Taplo |
| Shell | shfmt |
| Lua | StyLua |

Some two dozen other languages take the formatter Helix names (Zig's `zig fmt`, Swift's `swift-format`). A product may build a formatter in as a library where one is a library, for a language its people format most; it keeps the rules above. One product builds Air and dprint's plugins in.

### Formatters' programs

A formatter a person does not have is a click away: this repository keeps an entry for each of the studio's formatters that is a program, and a product fetches the program from the program's own release by it. Nothing of the programs is kept here; the entry is where each is had.

```
assets/formatters/formatters.json   each formatter: its program, version, license and page, and its file for each system with the file's SHA-256 and size; or, for one that comes with other tools, what it needs and the line that installs it
scripts/formatters.R               writes formatters.json from the versions in its table, the sums from GitHub's releases or PyPI; --rust writes a product's formatter_packs.rs
```

| Fetched for every system | From |
|---|---|
| Air, Ruff, Taplo, StyLua | the project's GitHub release, a `.tar.gz`, `.zip` or `.gz` |
| shfmt | its GitHub release, the program itself (none for Windows on ARM) |
| clang-format | PyPI's `clang-format` wheels, LLVM's program alone |

Prettier needs Node.js, rustfmt comes with Rust and gofmt with Go: their entries say so and link the page that says how each is had.

- **The person's own comes first.** A program on the person's path is the one run; the fetched copy is found after it.
- **One copy for every app.** A program is fetched into `~/.alkaline/formatters/<key>/<version>/`, which every app of the studio reads; a copy whose own folder is overridden (`<APP>_HOME`) keeps its own, and `ALKALINE_FORMATTERS` names another outright.
- **Only the file named runs.** A file is checked against the SHA-256 the product was built with, unpacked beside its folder and renamed into place. A newer version is a new entry, written by the script and taken by a product when its `formatter_packs.rs` is next written.

| In a product | What it does |
|---|---|
| `<app>-core/src/formatter_packs.rs` | the entries, written by `Rscript scripts/formatters.R --rust <file>`, never by hand |
| `<app>-core/src/formatters.rs` | `named`, `Program::source` (the file for this system), `dir`, `here` and `fetch`. Copied from the template unchanged |
| the app | in Settings, beside a language whose program is not on the machine, a pill in the formatter's name's place: Download *name*, a line along its foot as it comes; or, for one that is not fetched, its name opening the entry's page, what it needs in its tooltip. The look for the programs is a few hundred files' stats, made on a thread when the page is first drawn |

The settings have a group for it: **Format on save**, a switch, and under it a line a language, its name and its formatter's ("R by Air"), each with a switch of its own, and the program's name where it is not on the machine. While a program is not there its languages' switches are off and cannot be turned; once it comes, fetched or installed by hand, they turn on.

`editing/langs.rs` for a product, every language:

```
Rscript scripts/grammar-packs.R --editing ../<app>/crates/<app>-core/src/editing/langs.rs
```

### Moving a product to it

1. Copy `editing.rs` from the template into its core, with `tree-sitter` in the core's `Cargo.toml` at the version the toolkit's highlighter has (one copy of it), and write its `editing/langs.rs` with the line above.
2. Where the editor takes Enter (the toolkit's `set_next_line_indent`), ask `editing::enter` with the tree it hands on (`NewLine::tree`, a `tree_sitter::Tree`) and the language's `IndentQuery`, compiled on a thread when the language's first editor is made and the grammar is in the registry. The toolkit inserts the newline and the indent it gives, and the line of the close after the caret where it gives one. A product whose names of languages are not the grammars' keys maps them first (one product's `csharp` is `c-sharp`).
3. Give the toolkit's editor the table's pairs (`set_auto_pairs` with `pairs` and `surround_pairs`); an editor that is not the toolkit's asks `editing::typed`, `editing::surround` and `editing::deletes_pair`. Where the editor has a comment key (`secondary-/`), comment with the table's marks (`editing::comment_marks`), `editing::toggle_comment` over the lines the selection touches.
4. Where a file is saved, run `editing::format` on a thread, if the person has the language on, and write what it gives when it answers; the text in the editor takes the formatted text as one edit, which one undo takes back. A close that asked for the save goes on once it is written. Add the settings group above, with the pill of a program the machine lacks (Formatters' programs), and copy `formatters.rs` with its `formatter_packs.rs`. A product that formats some languages by its own rules already keeps them where they are the language's own formatter, and takes the rest from here.
5. Try it: Enter inside a block, after an open bracket, between a pair, in a file that does not parse, in a file indented with tabs, and in each language the product carries; a save with each formatter missing, with text that does not parse, and with one that formats; a program fetched from its pill and a save that uses it.

What one product's window showed, the first product to take it (December 21, 2026): Enter at the end of a block's first line in Rust, Python, Go, TypeScript, C, Java, Ruby, Lua, Julia, Dart, R and YAML starts the line a step in, after `return` in Python a step back, inside a JavaScript array and an R pipe as the line above, in Go with a tab; `[` typed and Enter puts `]` on a line of its own. Before the query kept what its grammar has, Julia, Dart, Fortran, Protocol Buffers and Svelte read the words alone, and Julia's `function` started its body at the margin. Formatting with Air, dprint, Ruff, rustfmt, gofmt and clang-format took the text off the window's thread; Prettier missing saved as typed; Python that does not parse saved as typed with Ruff's reason. shfmt fetched from its pill (3.5 MB) formatted the next save.
