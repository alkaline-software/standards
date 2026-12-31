# Docs

How a product's repository keeps its words: which files there are, what each is for, how a doc is laid out, and how it is written. Most of a product's sessions are an agent's, and its docs are what keep a fixed bug from coming back. The rule behind all of it: a trap is written where the next person to touch that code will read it, before they touch it.

## Rules

- **Each document has one job.** `AGENTS.md` is the map: what the product is, the rules every session follows in a line each, and where to read next. `docs/principles.md` is the one idea, the standard and those rules whole, each with why. `docs/layout.md` is the repository's tree, a line a file. `docs/running.md` is the dev build, the relaunch after a change and the clean-up after a release. `docs/<part>.md` is how one part works and why, with its traps. `docs/release.md` is how to cut a release. `CHANGELOG.md` is what each release changed for the person installing it. `docs/probing.md` is how to look at the window from a script: the variables, the steps, and the rules a probe copy keeps (`docs/structure.md`, Probing). `docs/optimize.md` is how the product is kept fast and light, with the log of every optimization pass. `docs/ios.md`, for a product on an iPhone and an iPad, is everything of theirs in one place: the setup, the build, what differs, checking there and the App Store. `README.md` is a short introduction for GitHub, headed by the product's moving picture (`docs/design.md`, The README's picture), that sends the reader to the product's site. Nothing else is kept as a file: a plan, a roadmap or a list of tasks is out of date within weeks and then misleads whoever reads it. The one place for a plan is this repository's `plans/`, where each is tied to its open rows in `records/todo.csv` and deleted with the last of them (`TODO.md`, Plans).
- **Read the doc before the code.** `AGENTS.md` has a table of what is about to be touched and the doc to read first, and the doc is read even for a small change, since the traps are there and nowhere else. A subagent handed work on a file is told to read its doc too.
- **A fact goes where its code is.** How a feature works, a trap, a fact learned about the toolkit or another program goes in that part's doc, under `## Rules` when breaking it loses data or brings back a bug. `AGENTS.md` gets a line only for a rule every session follows whatever it works on, or a row in its table, and that line is one sentence and the doc to read: the story goes in the doc. **`AGENTS.md` stays short** because every session reads all of it before anything else, Claude Code at every start, and Codex reads at most 32 KB of instruction files, the product's and its own global ones together, and cuts the rest off without a word: a long one loses its last sections, the testing and the branches, in every Codex session.
- **What is so now, and why.** Not the history of how it got there. An approach tried and dropped gets one sentence, and only where someone might try it again ("Tried and dropped: …"). What was checked and how belongs in the reply to the person, not in a doc.
- **Not what the code says by itself:** a constant's value, a pixel size, a list of function names. Name the function so a reader can find it; leave its body to say what it does.
- **No private memory in place of the doc.** A lesson an agent learns goes in the repository's docs, where every agent and person reads it.

## AGENTS.md

The map, in this order, a few kilobytes and never the detail:

1. **What this is**, a paragraph, then the one idea the product stands on in a sentence or two, and a line saying this file is the map.
2. **The standard**: the design bar in a sentence, then its rules a line each (`docs/design.md`).
3. **Rules that hold everywhere**, one line each with the doc that has the story in brackets. Each is there because breaking it lost data or brought back a fixed bug.
4. **Before you edit, read**: the table of file or part, and doc, with rows for `docs/layout.md` and `docs/running.md`.
5. **Layout**: a line pointing to `docs/layout.md`.
6. **Running it**: the relaunch after a change, one dev build at a time, the clean-up after a release, a line each, with `docs/running.md` for the rest.
7. **Writing things down**: this file's rules, in the product's words, the short-map rule among them.
8. **Testing**: the commands, and what isolates the tests from the person's data.

What the first three say in a line each is whole in `docs/principles.md`: the one idea with why, each rule of the standard and each rule with its reason and its trap. A rule changed is changed in both.

## A part's doc

- The first line under the title says what it is about, by file: "About `look.rs`, `fonts.rs`, `assets.rs`, `assets/`, `themes/<app>.json`."
- `## Rules` next: what must not be broken, each with its reason in the same item.
- Then a section a piece of the part, as long as the piece needs.
- No section on probing. How the window is driven from a script is one file for the product, `docs/probing.md`, since the variables and steps are one set the whole window answers to; a part's doc points to it where a state of the part is to be looked at (Checking in `docs/design.md`, a language in the window's doc).
- A change that crosses two parts reads both docs and writes in the one whose code changed.

## The README

A short introduction for a person who finds the repository: the moving picture (`docs/design.md`), what the app does, where to get it. Before the license it has `## Acknowledgments`, and `release-check.sh` stops where it has none.

- **Every project the product owes something to is thanked by name, with a link and its makers**: one whose code runs in it and does a job a person would notice, one copied and changed, one whose way of doing a thing was followed though none of its code is here (Rectangle in Mado), one that gave its icons, its fonts or its data. A line for each job, in the words of what a person sees. The hundreds of small crates under them are in the notices.
- **A copy says that it is one.** Where the product carries its own changed copy, the README says so, and `docs/attribution.md` says where it is and what has gone its own way.
- **A project taken up is added in the same piece of work**, to the README and to `docs/attribution.md`, and one let go is taken out; then `Rscript scripts/licenses.R`.

## Records

What goes on being added to is a table: a CSV in `records/`, at the repository's root, a row a thing. A document says what is so now; a record says what was found, when, and how much. In prose the two grew together: seven products' `docs/optimize.md` came to 288 KB on December 29, 2026, six sevenths of it their logs, read whole before each pass.

| Record | A row is | Its document |
|---|---|---|
| `records/optimize.csv` | one thing a pass timed, looked at, or left | `docs/optimize.md` |
| `records/faults.csv` | one fault that was mended: what was seen, its cause, the test that holds it | the part's doc, where a rule came of it |
| `records/todo.csv`, in this repository | one thing still to do, waiting for a release or an answer, or shared by the studio, in one product | `TODO.md` |

- **`Rscript scripts/records.R` reads and writes them**, the same script in every repository. It says the last pass and what is left, finds the rows with a word, adds a row, draws a measure over time, and `--check`, which `release-check.sh` runs, holds each file to its columns. A file is not read whole and not written by hand.
- **A row is one thing, and each cell one fact.** A number stands alone in its column with its unit beside it; a range is its middle, and the note has its ends. A thing measured in three places is three rows.
- **A note is a sentence.** What a row teaches, so that it is not done wrong again, is a rule in the document, with its reason. A row has at most 400 letters a cell.
- **What the shared parts cost is recorded once, here**, in this repository's `records/`. A product records what is its own.
- **A thing that is added to again and again and has the same parts each time is a record** from its first day. What is read by a person from top to bottom stays a document: the changelog, a design, a rule, a license's words.

## The changelog

`## vX.Y.Z` a release, newest first, written for the person installing the app: what changed for them, not which files moved. A numbered list, a topic in bold and then one sentence, small fixes gathered under **Fixes**, ten items at most. The release job uses the section as the release's notes and refuses a tag without one.

## Writing

- Plain words, short declarative sentences, the reason after the rule, numbers in tables. Few adverbs and qualifiers: a word that adds nothing goes.
- **No hard wraps.** A paragraph, a list item or a comment's paragraph is one line however long; a line break ends it. The editor wraps; the file does not. This holds in every Markdown file and in prose comments.
- **American spelling** (color, center, license, gray), whatever another repository uses.
- **No em dashes.** Commas, periods, parentheses, semicolons or colons instead.
- **The window's words are few** (`docs/design.md`, Words are few), and so are a doc's: say a thing once, in the place it belongs, and point to it from elsewhere.
- **Name the place, not a line number**: `docs/design.md`, Motion; `widgets.rs`, `choice_pill`. Line numbers move.
- **A commit message says what changed and why, for the person reading the history,** in the same plain voice. A commit is made only when the person asks for one.
