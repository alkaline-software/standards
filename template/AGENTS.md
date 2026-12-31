# AGENTS.md

## What this is

**Starter** is the template every Alkaline Software app begins from: a Rust and GPUI desktop app for macOS, Windows and Linux with the studio's window, settings, motion, languages, icons and release already in place. An iPhone and an iPad build is added only when the person decides the product goes to the App Store for them, once and for good: from then on every round includes them, and everything of theirs is in a `docs/ios.md` of its own. Its page (`Shell::render_page`) is a sample of every pattern; a product replaces it and keeps the rest.

This file is the map: what the product is, the rules in a line each, and which doc to read before touching what. The detail is in `docs/`, each rule's whole story in `docs/principles.md`.

## Rules that hold everywhere

- **The person first.** Someone opens, presses, scrolls or closes a thing expecting something, and the product does that. Before building, write the expectation in one sentence; what was done for a moment (a zoom, a find) is not remembered; a fault reported is an expectation broken, looked for everywhere. (`docs/principles.md`, The person first)
- Nothing jumps, a hover, a press and a motion turned round part way included: `widgets::Lights`, `chosen` and `Glide`, never gpui's `hover` style or a clock of its own; `cargo test -p starter-app` fails otherwise.
- A card that floats is solid before its shadow comes (`widgets::lift`).
- Only what is on top answers the pointer.
- A press moves nothing. (`docs/probing.md`)
- A second press closes what the first opened, whatever it is: `widgets::press_off` under a card, never `on_mouse_down_out`; `cargo test -p starter-app` fails otherwise. (`docs/principles.md`)
- The accent fills with `theme.primary` and writes with `theme.link`.
- No sharp corners. (`docs/probing.md`)
- A motion that repeats is an `ambient::live` on the window's clock (`ambient::phase`), painted again alone; never `Animation::repeat`. A window at rest draws nothing.
- A motion keeps no id.
- A sidebar stands on one grid, counted from a card's inner edge, the same in every card and row.
- A sidebar folds to a rail, and only what the two share moves: the traffic lights and the strip's buttons.
- The card's strip and its two ends' buttons are there on every page, one with nothing to act on pale in its place; a sidebar with nothing in it shows a drawing and what goes there.
- Nothing slow is asked while a frame is built, and the main thread never waits. (`docs/probing.md`, `docs/optimize.md`)
- Every scroller that goes up and down names itself to the router as it is drawn (`Scrollers::name`), or a flick in it scrolls whatever the pointer reaches next.
- A button is `choice_pill`, a pill with an icon before its word.
- Every word the window shows goes through `i18n::t` and is in `locales/words.json` in every language; `cargo test -p starter-app` fails otherwise.
- A key is drawn on caps through `key_text`, `kbd_hint` or `tip`, named as the Mac has it and bound as `secondary-<key>`.
- Every child process starts through `starter_core::process::command`, never `Command::new`.
- Per-system calls live in `sys.rs`, each with a body for every system.
- One copy of gpui.

(`docs/principles.md`, Rules that hold everywhere, has each in full.)

## Beginning and ending a piece of work

Work on the app begins on a new branch named for the version it will be, and ends on `main` once that version is out. The steps are the same in every product of the studio's: `docs/git.md` in the standards (`../standards/docs/git.md` where that repository is beside this one, else https://github.com/alkaline-software/standards/blob/main/docs/git.md). Read it before the first git command. In short:

- Where the person has not said whether they want a plan or the work begun, ask. A plan makes no branch.
- To begin: nothing uncommitted or unpushed is left on the branch at hand, `main` is switched to and level with GitHub (`git pull --ff-only`), and a new branch from it is pushed, `vX.Y.Z-<what it is about>`, one word or two in kebab case. A small version (小版本) adds one to the last number; a big one (大版本) adds one to the middle number and sets the last to 0.
- To end, after the release (`docs/release.md`, its last step): the branch is committed and pushed, merged into `main`, and `main` is switched to.

## Before you edit, read

| You are about to touch | Read first |
|---|---|
| Checking a change in the window from a script, measuring a speed | `docs/probing.md` |
| Making the product faster or lighter | `docs/optimize.md` |
| Cutting a release | `docs/release.md` |
| Where a file is, what a script does | `docs/layout.md` |
| Running the dev build, relaunching | `docs/running.md` |

A product adds a row and a doc for each part it grows (`docs/<part>.md`).

## Layout

The tree of the repository, a line a file: `docs/layout.md`.

## Running it

`docs/running.md` has the whole of it. In short:

- `cargo build -p starter-app && scripts/relaunch.sh` after a change to the app, as the last command; documents alone need no relaunch.
- One dev build at a time.

## Writing things down

- How a part works and its traps go in that part's doc, under `## Rules` when breaking it loses data or brings back a bug. This file gets a line only for a rule every session follows, or a row in its table: one sentence and the doc to read, the story in the doc (`docs/principles.md` for the rules). Codex reads at most 32 KB of instruction files and Claude Code reads this one at every session, so it stays short.
