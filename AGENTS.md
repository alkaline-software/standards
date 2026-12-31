# AGENTS.md

## What this is

The standards of **Alkaline Software**: what the studio's products are built to, kept in one place so the next product starts where the last one got to. Twelve documents under `docs/` say what the standard is and why; `template/` is the standard as a product that builds, tests and runs.

It is a template, not a dependency. A new product is made from `template/` by `scripts/new-product.sh`; once the product has its own docs, those docs are its whole standard and nothing in the product points back here. The exceptions: how a piece of work begins and ends in git is kept here for all of them, and each product's `AGENTS.md` leads to it (`docs/git.md`); every product fetches its faces, and the grammars of the languages it does not carry, from this repository's releases (`docs/fonts.md`, `docs/grammars.md`), and a shared component is a crate kept the same here and in each product (`docs/components.md`).

## Rules

- **The person first** is the first of the standards, and the others serve it: a rule that gives people something they did not expect is mended. (`docs/design.md`, The person first)
- **It stands alone.** Nothing here names or points to another repository, product or folder outside this one, but `studio.md` and the records. A rule says what is so and why in general terms; a pattern that needs code has it in `template/`. A product's history (its versions, its names) does not appear.
- **The documents and the template agree.** A helper, a file or a variable a document names exists in `template/` under that name. A change to one is a change to both.
- **A published font or grammar pack is never replaced.** Every copy of every product out there takes only the bytes it was built with. (`docs/fonts.md`, `docs/grammars.md`)
- **What several products share is in `assets/`, a folder a kind.** `assets/fonts/` is the first, `assets/grammars/` the second, `assets/formatters/` the third. Another kind gets a folder beside it, with its own manifest, its licenses, a document in `docs/`, and, where products fetch it, a release named for it (`<kind>-v1`), so one kind changes without the others. A kind's files may be kept here whole (the faces), or the folder may be the kind's entry, saying where each thing is had and the sum it is checked by, with the things on their own projects' releases (the formatters). What only one product uses stays in that product.
- **The template builds and its tests pass** (`cargo test --locked -p starter-core -p starter-app -p file-browser -p settings-panel -p icons -p cursors -p copilot -p file-core -p file-view` in `template/`), and a product made by `scripts/new-product.sh` does too, with `--files` and without. Check both after a change to either.
- **The template is looked at, not only built.** A change to what it draws is shot in both appearances and in a long language (`template/docs/probing.md`).
- **`studio.md` is the `AGENTS.md` of the folder all the repositories stand in,** which is no repository itself and has a link to it. `Rscript scripts/studio.R --check` says whether the link is there. Where it is not (a new computer), tell the person, and make it with `Rscript scripts/studio.R` on their word.

## The files

| Starting | Read |
|---|---|
| Anything a person sees: a window, a page, a control, a button, a color, the faces, an icon (which style where, drawing one that is not there), what the pointer looks like over a thing, the app icon, the README's picture, a menu bar item, motion, scrollers, a settings window, the languages | `docs/design.md` |
| The fonts: adding or changing a face, the packs and their release, moving a product to them | `docs/fonts.md` |
| The grammars that color code, and editing it: taking the languages from Helix, building the packs and their release, where a new line starts, the pairs, comments, format on save, the formatters' programs and their entries, moving a product to them | `docs/grammars.md` |
| The person's name and picture, kept once for every app (`~/.alkaline/you/`), moving a product to them | `docs/you.md` |
| A part that is one crate in every product (the icons, the cursors, the file browser, what shows a file and lets it be written in), what a product says to it, moving a product to it, keeping the copies the same | `docs/components.md` |
| What the products share and which has it, and what waits for a person's hand | `TODO.md`, whose rows are `records/todo.csv` |
| Writing down work for later that a row cannot hold, or beginning work whose row names a plan | `TODO.md` (Plans), then the plan in `plans/` |
| What is kept over time: the measures of the shared parts, the faults mended, what each product has; how a record is made, read and added to | `docs/docs.md` (Records), `scripts/records.R` |
| How a product is put together: Rust and GPUI, the two crates, the vendored toolkit, the repository's folders, the files of the app crate, probing | `docs/structure.md` |
| macOS, Windows and Linux on Intel and ARM: what each needs, what is gated, the installers, checking off a Mac | `docs/platforms.md` |
| An iPhone and an iPad, only for a product the person has said goes to the App Store for them (a decision made once, at any point in the product's life, and kept from then on; otherwise not read): what a product adds to the template, the developer account and App Store Connect, a simulator and a device, what differs under a finger, checking there, the App Store's release and review, the 200 MB limit | `docs/ios.md` |
| How a product keeps its words: `AGENTS.md`, a part's doc, the changelog, how a doc is written | `docs/docs.md` |
| Making a product faster or lighter: the three aims of a pass, how one is done, the record that makes passes incremental | `docs/optimize.md` |
| The map of the studio's repositories and what holds across them, read from the folder they stand in | `studio.md`, linked there by `scripts/studio.R` |
| Beginning a piece of work on a product, or ending one: a plan or the work, the branch and its name, the small and the big version, back to `main` after the release | `docs/git.md` |
| How a product is built and released: the dev build, the version, the checks, the tag, CI, signing and notarizing, trying the installers in VMs, the stores, the update inside the app, cleaning up | `docs/workflow.md`, then `template/docs/release.md` |
| The template's code | `template/AGENTS.md` |

## Bringing something back

A standard a product learned that any product would hit (a palette rule, a motion pattern, a trap in the toolkit, a release that went wrong) is written here: the rule and its reason in the document it belongs to, in general terms, and the code in `template/` where it is code. The product's own doc is not changed for it.

**A fault seen on the way is mended**, though it is outside the task (`docs/workflow.md`, Rules).

**It is brought back when it is found.** Whoever meets a fault in a product asks at once whether any product could have it: it is in the toolkit, in a part taken from the template, in a rule of the design, in a tool all of them use. If so, the same piece of work does all of this, without being asked:

1. The fix, in the product at hand.
2. The rule and its reason here, in the document it belongs to, in general terms.
3. The code in `template/` where it is code, with a test that fails without it where one can be written: a fault a test catches is not met by a person again.
4. A row in `records/todo.csv` for each product that has not moved, its note naming the document's steps.
5. A row in `records/faults.csv`, here for a shared part and in the product for its own: what was seen, its cause, the test that holds it.

The record only says what is left. A session that moves a product to a thing asks for the product's rows before it begins and writes `done` in its own before it ends, so nothing is done twice. Nothing is known from it alone: a rule, a reason or a way to do a thing is in a document.

The other products' code is changed only when the person asks for that product. Where the fault may be in them too, the reply says so.

## Writing things down

- Write what is so now and why, in plain words, to someone who can build software. The reason stays with the rule: a template that only says what to do is copied without thought.
- The rules of `docs/docs.md`, Writing, hold here: no hard wraps, American spelling, no em dashes, short declarative sentences, the reason after the rule, numbers in tables.
