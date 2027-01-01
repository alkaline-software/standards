# AGENTS.md

## What this is

The folder of **Alkaline Software**'s repositories, one per folder, each its own git repository on GitHub under `alkaline-software`. This folder is not a repository. Work happens inside one of them, and each one's own `AGENTS.md` is the guide there; this file is only the map.

**This file is `standards/studio.md`**, and the folder's `AGENTS.md` is a link to it, so it is kept in a repository and comes to a new computer with it. Its paths are read from the studio's folder. On a new computer, once `standards` is cloned there, the link is made from that folder with `Rscript standards/scripts/alka.R --install`, which makes the command `alka` too (Working across them); `Rscript standards/scripts/studio.R` makes the link alone, and takes the place of an `AGENTS.md` already there. A change to this file is a change to `standards`, which is public: no person's name, nothing private.

## The repositories

| Folder | What it is | Kind |
|---|---|---|
| `emaki` | Emaki, a desktop app that keeps every coding-agent session (Claude Code, Codex) on the machine, searches them, and continues them from its window | Rust and GPUI app, Mac, Windows, Linux |
| `kotoba` | Kotoba, a menu bar app for dictation anywhere and for controlling the Mac by voice | Rust and GPUI app, Mac |
| `mado` | Mado, a menu bar app that moves and sizes windows from the keyboard, its menu, and by dragging | Rust and GPUI app, Mac |
| `onyx` | Onyx, a note-taking app over a folder of markdown files, drawn as it reads while you write | Rust and GPUI app, Mac, and iPhone and iPad through the App Store; the code keeps its Windows and Linux paths, and nothing is published for them |
| `sekai` | Sekai, an editor and reader for every kind of text file (markdown, Quarto, Word, Excel, PowerPoint, LaTeX, Typst, code, tables), with PDFs to look at, and a panel for the machine's default apps | Rust and GPUI app, Mac; the code keeps its Windows and Linux paths, and nothing is published for them |
| `tabflip` | Tabflip, a window switcher: hold the shortcut, a list of every window, let go on one | Rust and GPUI app, Mac |
| `toki` | Toki, a menu bar calendar with lunar dates, events and reminders, in MiniCalendar's repository, renamed | Rust and GPUI app, Mac |
| `standards` | The studio's standards: the design, structure, platform and release documents, and `template/`, a product that builds, which a new product is made from | Documents and a template |
| `demo` | The films that show the products, made by scripts from the real windows, and the desk they are made at | R, Swift and web pages |
| `emaki.lol` | The website for Emaki, a Quarto site | Website |
| `.github` | The GitHub organization's profile | Organization repository |

## One family

The seven Rust and GPUI apps are built to `standards` and read as one family. Emaki is the furthest along and the benchmark: when the apps should agree on something a person sees or meets (a rule of the design, a pattern of a control, how a note comes and goes), read how Emaki does it, then bring the others to it. The exception is how a file is shown and written in: there Sekai is where a doubt is settled (`standards/TODO.md`, Showing files). demo, emaki.lol and `.github` are outside this, unless the task names them.

- **The person first.** Someone opens, presses, scrolls or closes a thing expecting something, and the product does that. It comes before every other rule of design here. A document opens at a comfortable width, a table at 100%, and neither remembers a zoom, since that was for the moment. Before building, write the expectation in one sentence and try the result as that person. (`standards/docs/design.md`, The person first)
- **A press moves nothing, and what it says passes.** What a press has to say goes into room that is there in every state (the control's own words, beside a row's name, a notice over the page), and goes after a while, fading where it stands. Emaki's `docs/design.md` has the rule and `line_noted` in its settings is the pattern.
- **A second press closes what the first opened**: a list, a menu, an event's card, a find. It never opens it again and never does nothing. Only a question, an editor with words in it and an ordinary window are apart. (`standards/docs/design.md`, Controls)
- **Every app keeps its data in `~/.alkaline/<app>`** (`~/.alkaline/emaki`, `~/.alkaline/kotoba`), one folder in the home for the whole studio. Each app's `paths::root` moves a folder from before (`~/.<app>`) there whole at the first launch (`paths::settle`). Each app has an environment variable that points it elsewhere (`EMAKI_HOME`, `KOTOBA_HOME`, `MADO_HOME`, `ONYX_HOME`, `SEKAI_HOME`, `TABFLIP_HOME`, `TOKI_HOME`): tests and probes set it, so a run never touches the person's own folder. Onyx on an iPhone and an iPad keeps its data in the app's container.
- **The person's name and picture are one for every app**, in `~/.alkaline/you/`, read and written through the core's `you.rs` in each product that has moved to it. A test or a probe never touches them: a copy with its own `<APP>_HOME` keeps the person in that folder. (`standards/docs/you.md`)
- **Office's face, where the person fetched it from Microsoft, is one for every app** too, in `~/.alkaline/office-fonts/` (`standards/docs/structure.md`, Rules).
- Onyx's iPhone and iPad versions go through App Store review; a change for the desktop leaves what they show alone unless the task is for them.

## Working across them

- **What is still to be done is one list for every product, `standards/records/todo.csv`** (`standards/TODO.md`; `Rscript scripts/records.R todo`, or `todo <product>`, run in `standards`): what is made and waits for a release, what was begun and not finished, what a conversation thought of or agreed on, what waits for the owner's answer, and what a product has still to take from the standards. A session looks at it first, writes `done` the moment a thing is done, its tests passing and the window looked at, and before it ends gives a row to whatever came up and was not done. It is public: no person's name, no private file. What a row is too short for is a plan in `standards/plans/`, named in the row's note, and naming its rows (`standards/TODO.md`, Plans); it is read before work on such a row.
- **What goes on being added to is a record,** a CSV in the repository's `records/`, a row a thing, read and written with `scripts/records.R` and never whole by hand: the measures of optimization passes, the faults mended. A document says what is so now. (`standards/docs/docs.md`, Records)
- **A shared part is written once, in `standards/template`**: the crates `icons`, `cursors`, `file-browser`, `settings-panel`, `file-core` and `file-view`, and the `vendor/` under them, each product's copy the same byte for byte. A change made to one in a product goes back in the same session. `Rscript scripts/shared.R ../<product>`, run in `standards`, says where a copy differs; `--take` brings the product's back and `--give` puts the standards' into it. Run it before work on a product that has them: a `done` in the table does not say the copy is the newest. (`standards/docs/components.md`)
- **A piece of work on any of the seven apps begins and ends in git the same way** (`standards/docs/git.md`; read it before the first git command). Where the person has not said whether they want a plan or the work begun, ask. To begin: nothing left uncommitted or unpushed, `main` pulled, and a new branch pushed from it, `v<next version>-<what it is about>`, one word or two in kebab case; a small version (小版本) adds one to the last number, a big one (大版本) adds one to the middle number and sets the last to 0. After the release: the branch pushed, merged into `main`, and `main` switched to. The version in `Cargo.toml` is bumped only when the person asks for the release.
- **Everything is compiled, tested and released on this Mac**, in a virtual machine on it where the Mac itself cannot; nothing waits for GitHub's runners, which are many times slower. (`standards/docs/workflow.md`, Rules)
- **Every release of every product ends with the virtual machines emptied**, the Mac-only ones too: `scripts/release-clean.sh`, a release's last step, runs `scripts/vm-clean.R`, the same in every product. From this folder, run any product's: `Rscript standards/template/scripts/vm-clean.R`. (`standards/docs/workflow.md`, Rules)
- **A step that makes the person wait, or does a thing twice, is said the first time it is met**, with the faster way, whatever the document says to do. (`standards/docs/workflow.md`, Rules)
- **A fault seen on the way is mended, though it is outside the task**: whatever a screenshot, a log or a test shows wrong is put right in the same piece of work, and the same fault looked for in the other pages, languages and appearances. The reply says what was found. (`standards/docs/workflow.md`, Rules)
- **A large piece of work is shared out among subagents** when it falls into parts that do not wait for each other: each with files of its own, in a copy of the repository, and one session that conducts, takes the changes in and checks them. (`standards/docs/workflow.md`, Work shared out)
- **`alka` is the studio's command, from any folder** (`standards/scripts/alka.R`): alone it names every repository and says which are here, `alka get` brings those that are not, `alka pull` brings all of them up to date and leaves any with work of its own as it is, and `alka <repository>` runs one that has a `Run.command` at its root, which opens by a double-click too (`alka demo`, the desk the films are made at). Which repositories there are it asks GitHub, so a new one needs no change in it.
- Each repository is checked by its own commands, in its own `AGENTS.md` (the build, the tests, the probe that looks at the window).
- A change that should hold for every product, and that any product would meet, goes into `standards` too: the rule in its document and the code in `template/`.
