# The Alkaline Software standards

The standards the studio's products are built to: twelve documents under `docs/`, `template/`, a product that holds them as code, and `assets/`, what the products share, a folder a kind: the faces, the grammars and the formatters.

| File | What it holds |
|---|---|
| [`docs/design.md`](docs/design.md) | everything a person sees: the palette, the accents and code's inks, the faces, the icons (which style where, and drawing one that is not there), the app icon and how it is made, the window, its settings, controls, cursors and scrollers, the menu bar, motion and frames, languages, how a change is checked |
| [`docs/structure.md`](docs/structure.md) | how a product is put together: Rust and GPUI, the core and app crates, the vendored toolkit, the repository's folders, what each file of the app does, probing from a script |
| [`docs/platforms.md`](docs/platforms.md) | macOS, Windows and Linux, each on Intel and ARM: what each system needs, what is gated, the installers, checking off a Mac |
| [`docs/ios.md`](docs/ios.md) | what an iPhone and an iPad add, for a product that goes to the App Store for them |
| [`docs/docs.md`](docs/docs.md) | how a product keeps its words: `AGENTS.md`, a doc a part, the changelog, how a doc is written |
| [`docs/components.md`](docs/components.md) | the parts that are one crate in every product: what a product says to each, moving a product to one, keeping the copies the same |
| [`docs/fonts.md`](docs/fonts.md) | the faces: where each is kept, the packs products fetch them in, adding one, moving a product to them |
| [`docs/grammars.md`](docs/grammars.md) | the grammars that color code: the languages taken from Helix, their licenses, the packs products fetch them in, building and publishing them, moving a product to them; and editing code in every one of them: where a new line starts, the pairs an open closes, comments, format on save, and the formatters' programs a product fetches |
| [`studio.md`](studio.md) | the map of the studio's repositories, for the folder they all stand in, whose `AGENTS.md` is a link to it: `Rscript standards/scripts/studio.R`, run in that folder, makes the link |
| [`scripts/alka.R`](scripts/alka.R) | `alka`, the studio's command, which brings the repositories to a computer, keeps them up to date and runs them (below) |
| [`TODO.md`](TODO.md) | what the products share and which of them has it, a row each in [`records/todo.csv`](records/todo.csv) |
| [`plans/`](plans) | what is agreed and not made, where a row of the to-do list is too short for it; each leads to its rows and goes when they are done |
| [`records/`](records) | what is kept over time, a row a thing: the measures of the shared parts, the faults mended, what each product has |
| [`docs/you.md`](docs/you.md) | the person's name and picture, kept once in `~/.alkaline/you/` for every app, and moving a product to them |
| [`docs/optimize.md`](docs/optimize.md) | how a product is kept fast and light: the three aims of a pass (the best speed, the least use, nothing lost), how one is done, the rules passes left, and the record each product keeps so the next pass covers only what is new |
| [`docs/git.md`](docs/git.md) | how a piece of work on a product begins and ends in git: the branch, its name and its version, and back to `main` after the release |
| [`docs/workflow.md`](docs/workflow.md) | how a product is built and released: the dev build, the version, the checks before a tag, CI, signing and notarizing, trying the installers in VMs, the stores, the update inside the app, cleaning up, and what went wrong before |
| [`assets/fonts/`](assets/fonts) | the eighteen faces, each with its license, and `fonts.json`, the manifest |
| [`assets/grammars/`](assets/grammars) | the languages, each with its queries and licenses, and `grammars.json`, the manifest with each grammar's repository and commit |
| [`assets/formatters/`](assets/formatters) | `formatters.json`, an entry for each formatter that is a program: where each system's file of it is on its own release, with its sum, or what it comes with |
| [`template/`](template) | **Starter**, a Rust and GPUI app for the three systems with every pattern above in working code: the window, the settings window, the buttons, the choices, the switch, the fold, the menu, the scroll router, the window's clock, the accents, eight languages, the icons and the app icon's pipeline, the release scripts and CI |

The bar is the work that wins Awwwards, the Webbys and the FWA: minimal, calm, intuitive, finished in every state.

## A new computer

Git and R come first (`xcode-select --install`, `brew install r`). Then make the folder the repositories are to stand in, and in it:

```
git clone https://github.com/alkaline-software/standards.git
Rscript standards/scripts/alka.R --install
```

Then, from any folder:

| Command | Does |
|---|---|
| `alka` | names every repository, and which are here and can be run |
| `alka get` | brings all that are not here; `alka get demo` brings one |
| `alka pull` | brings those that are here up to date, and leaves one with work of its own as it is |
| `alka demo` | runs a repository that has something to run |

What a repository needs before it runs is in its own README: for the desk the films are made at, [`demo`'s Setting up](https://github.com/alkaline-software/demo#setting-up).

## How to use it

**Starting a new product.**

```
scripts/new-product.sh ../<folder> <Name> <bundle id> <owner/repo> [--files]
```

(`--files` for a product that shows files, `docs/components.md`) copies `template/` to a folder of its own and renames every name Starter has. Then: replace the sample page (`Shell::render_page` in `shell.rs`), draw the product's icon in `scripts/icon/icon.html` and run `scripts/make-icon.sh`, and write the product's `docs/design.md` and `docs/platform.md` from this repository's, in the product's own terms (its accent, its icon's subject, its window, its parts), with what does not apply left out. From then on the product's own docs are its standard, and nothing in the product points back here: this is a template, not a dependency. The exceptions are the fonts and the grammars, which a product fetches from this repository's releases (`docs/fonts.md`, `docs/grammars.md`), and how work begins and ends in git, which is kept here for every product (`docs/git.md`).

**With an agent.** Point it at this repository and at the folder to start in ("make a product called X from the standards, then build Y in it"). The documents are written for someone who can build software, with the reason beside each rule, so an agent applies them without being told what each is for.

**Working on a product that exists.** Read the product's own docs; they are its standard. Come here for the studio's reasoning behind a rule.

**Bringing something back.** A standard learned in a product that any product would hit (a palette rule, a motion pattern, a trap in the toolkit, a release that went wrong) is written here too, in the documents and, where it is code, in `template/`, so the template stays as good as the newest product.

## Checking the template

```
cd template
cargo test --locked -p starter-core -p starter-app -p file-browser -p icons -p cursors -p copilot -p file-core -p file-view
cargo build -p starter-app && STARTER_HOME=/tmp/starter ./target/debug/Starter
```

## Writing here

Plain words, short declarative sentences, the reason after the rule, numbers in tables, no em dashes, no hard wraps, American spelling. Nothing here but `studio.md` and the records names another repository: what a product learned is written here in general terms, and what it built is copied into `template/`. `AGENTS.md` says the rest.
