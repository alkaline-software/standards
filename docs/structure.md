# Structure

How an Alkaline Software product is put together: the stack, the workspace, the folders, what goes where in the code, and the rules that keep it building on three systems. `template/` is this file as code: a product that builds, tests and runs, which `scripts/new-product.sh` copies and renames into a new product.

## Rules

- **Rust and GPUI.** The window is drawn by gpui (Zed's toolkit) with the vendored `gpui-component`, on the GPU on all three systems (Metal, DirectX, wgpu). Speed on long content is why: a list or a document of tens of megabytes opens and scrolls without a stutter. gpui is pre-1.0, and its breaking changes are taken as they come.
- **Two crates.** `crates/<app>-core` is everything without a window: reading, storing, searching, the child processes, the update, a CLI. `crates/<app>-app` is the window. The core has no UI dependency, so it is tested on every system without a display and a script can drive it from a terminal.
- **What only its maker may hand out comes from its maker.** Aptos, the face of new Office documents, is fetched from Microsoft at a press, its terms shown as its file brings them and agreed to before anything is installed, and held to a checksum; no copy of it is in an app, a repository or a release of ours (`file-core/src/aptos.rs`). It is kept once for every app, in `~/.alkaline/office-fonts/`, as the person is in `~/.alkaline/you/`; a copy with its own `<APP>_HOME` keeps it there.
- **One copy of gpui.** It is 0.3.0 from crates.io, where gpui is since December 2026, with what we changed in `vendor/gpui` and patched in by `[patch.crates-io]` (its `UPSTREAM.md`). Every manifest says `gpui = "0.3.0"`, which the toolkit says too: another version, or a git source, makes a second copy that nothing is built against. It wants Rust 1.100, which `rust-toolchain.toml` in the repository names, for a build here and in CI alike. A product on a zed revision before `0eda7703` never freed a closed window (24 MB an opening of the settings where it was measured), and one at `ce48461` had three crates under the GPL in it (`zlog`, `ztracing`, `ztracing_macro`).
- **A new gpui is tried in a window.** With 0.3.0 every test passed and no window opened: a key binding written with `secondary-` stopped the app at launch, which no test does. A probe of each window, light and dark, is part of taking one.
- **The toolkit is vendored, and every change to it is listed.** `vendor/gpui-component/` holds the crates the product uses, and `vendor/gpui/` gpui itself and its Mac backend at the pinned revision, both `[patch]`ed over the git source so the manifests still say where the code came from. Every change in it is marked `(Studio addition.)` in the source and numbered in the folder's `UPSTREAM.md` with what upstream did, or it is lost at the next move to a newer upstream. A fork on GitHub was the alternative; one repository was preferred.
- **Where a line breaks is gpui's, and gpui's is mended in `vendor/gpui/`** (`text_system/line_wrapper.rs`). As it comes, a word that begins right at a row's end is broken after its first letter, which leaves a row of one letter; a word moved to the next row that is too long for that row too runs past the edge; and a comma, a `。` or a closing quote can begin a line. Each is mended there, with a test. A product on gpui as it comes has all three, in its editor and in every paragraph.
- **A new crate in the workspace goes into `Cargo.lock` by hand,** its entry beside the others, and the build is `--locked`. A new member that names gpui makes Cargo resolve zed's repository again at its newest commit, whose crates are named and split otherwise ("no matching package named `gpui_macros` found").
- **Build from the root.** Never inside `vendor/`: a vendored crate is a workspace of its own, and cargo there resolves its own lock against another gpui and writes a second `target/` of gigabytes. The root `Cargo.toml` excludes `vendor` from the workspace.
- **One version**, `[workspace.package] version` in the root `Cargo.toml`; both crates inherit it (`docs/workflow.md`).
- **The dev build is usable.** `[profile.dev]` at `opt-level = 1` and every dependency at 2: gpui's tree is large, and at 0 the window stutters. A dependency that checks its own work at every step in debug (a formatter, a parser) is built as a release has it.
- **Every child process starts through the core's `process::command`,** never `Command::new`. A release build on Windows has no console, and a console program started from it opens a console window of its own unless it is started with `CREATE_NO_WINDOW`, which `command` sets.
- **Per-system work goes in one file,** `sys.rs`, each function with a body for every system. No macOS command is shelled out from anywhere else (`docs/platforms.md`).
- **Every word the window shows goes through `t`** and is in the language table in every language; a test fails otherwise (`docs/design.md`, Languages).
- **Every icon the code names is carried;** a test fails otherwise.
- **What the app is made with is named in the app.** MIT, BSD, Apache and the Open Font License all ask that their notice goes with every copy given away, and a release holds the program alone: a license beside a crate or a face in the repository reaches nobody who downloads it. `Rscript scripts/licenses.R` gathers every notice into one file, `crates/<app>-app/assets/licenses.txt`: each crate linked in on any system, the faces, the icons, and `docs/attribution.md` with the code taken over. The app carries it, and About has a button Licenses that shows it (`licenses.rs`). The script stops at a crate under the GPL alone and at one that says no license, and `release-check.sh` stops where the file is behind.
- **Nothing personal is in the repository**: no signing identity, no credential, no path under one person's home. Scripts find them in the keychain or the environment.
- **Tests never touch the person's data.** The core's paths come from an environment variable (`<APP>_HOME`, and the same for any other tool's folder it reads), and the tests point each at a temp folder. CI sets them too.

## The repository

| Path | What it is |
|---|---|
| `AGENTS.md` | the map: what the product is, the rules every session follows in a line each, where to read next (`docs/docs.md`) |
| `CLAUDE.md` | only for an agent that reads no `AGENTS.md`: a symlink to it, or one line importing it |
| `README.md` | a short introduction for GitHub that sends the reader to the product's site |
| `CHANGELOG.md` | one section per release, for the person installing it (`docs/docs.md`) |
| `LICENSE` | MIT |
| `Cargo.toml`, `Cargo.lock` | the workspace, the one version, the gpui pin |
| `.cargo/config.toml` | Windows links the C runtime in (`+crt-static`, `docs/platforms.md`) |
| `crates/<app>-core/` | everything without a window, its CLI in `src/bin/<app>-core.rs`, its tests in `tests/` |
| `crates/<app>-app/` | the window |
| `crates/icons/` | the studio's icons, the same in every product, with the scripts that draw them (`docs/components.md`) |
| `crates/cursors/` | the studio's cursors, the same in every product that has them (`docs/components.md`); a product that keeps the system's leaves it out, with the line in `main.rs` that puts them in |
| `crates/file-browser/` | the panel that asks for files, folders and places, the same in every product (`docs/components.md`): the person's picture is chosen in it, and whatever else a product asks for |
| `crates/copilot/` | what comes next in a text, from the person's own subscription (`docs/components.md`, The copilot); it goes with the two under it |
| `crates/file-core/`, `crates/file-view/` | a file read, shown and written in, the same in every product that shows files (`docs/components.md`, Showing files); any other is made without them and without the engines in `vendor/` |
| `crates/<app>-app/assets/` | `icons/` (what the product alone draws; the rest are the studio's), `fonts/` (the faces a new install is drawn with, each with its license; `docs/fonts.md`), `icon/` (the app icon in every size) |
| `crates/<app>-app/themes/<app>.json` | the palette, one config per appearance |
| `crates/<app>-app/locales/words.json` | every phrase in every language |
| `crates/<app>-app/macos/`, `windows/`, `linux/` | what each system's package needs: the `Info.plist` additions, the Store's manifest and tiles, the snap's metadata and desktop file |
| `vendor/` | the toolkit and any crate that had to be changed, each with an `UPSTREAM.md` |
| `docs/` | how each part works and its traps, one file a part (`docs/docs.md`); `principles.md`, the rules whole; `layout.md`, the tree; `running.md`, the dev build; `release.md`, how to cut a release; `probing.md`, how to look at the window from a script |
| `scripts/` | the dev build, the icon, the README's picture, the release (`docs/workflow.md`), the checks on a press and a corner (`press-diff.R`, `corners.R`), and the notices of what is linked in (`licenses.R`) |
| `.github/workflows/` | `rust.yml` for a pull request, `release.yml` by hand; our own builds are on the Mac (`docs/workflow.md`) |

Nothing else at the root. A plan or a roadmap kept as a file goes stale the week it is written; what is so now is in `docs/`, and what each release changed is in `CHANGELOG.md`.

## The app crate

The template's files, each with one job; a product keeps the names, so a reader of one product finds their way in another:

| File | Job |
|---|---|
| `main.rs` | the menus, the key bindings, the main window opened at its remembered place, the probe's variables |
| `shell.rs` | the main view: the frame, the sidebar and the rail it folds to, the card, the strip's buttons; the page, which a product replaces |
| `avatar.rs` | the person's picture and name, the studio's (`docs/you.md`), at the sidebar's foot, the rail's and in General |
| `browser.rs` | the file browser's side of the product: its `Host`, and a function for each thing asked for (`docs/components.md`), here the person's picture |
| `licenses.rs` | the notices of what the app is made with, opened from About |
| `settings.rs` | the settings window: the rail, `group`, `line`, `line_noted` and `passing`, the sections, the person first in General, About with the updates |
| `widgets.rs` | the shared drawing: `choice_pill`, `small_pill`, `key_text`, `kbd_hint`, `tip`, `page_in`, `fade_in`, `float_shadow`, `wordmark`, `person_name`, `press_off`, `anchor`, `dimmed`, `Fig` (a drawing's answer to the pointer), and `Motion` (`presence`, `switch`, `segmented`, `strip_button`) |
| `empty.rs` | what stands behind the sidebar's list while it is empty: the drawing, which a product replaces, and what goes there |
| `menu.rs` | the app's own menu, coming in and going out in motion |
| `scroll.rs` | the router that keeps a gesture in the scroller it began in |
| `ambient.rs` | the window's clock for whatever moves while something works |
| `look.rs` | the appearance, the accents (`ACCENTS`), code's inks |
| `fonts.rs` | the faces carried and fetched, and which face each place uses |
| `assets.rs` | the product's own icons and pictures, then the studio's, then the toolkit's |
| `i18n.rs` | `t`, `tf`, `count`, `phrase`, `weave`, and the language chosen |
| `sys.rs` | the per-system calls, and the window's picture for a probe |
| `csd.rs` | the window's own buttons and edges where the system draws none |
| `ui_state.rs` | what the window remembers, held in memory and written away from its thread |

- **Work leaves the main thread.** Reading files, running git, a network call, a model's answer: each runs on gpui's background executor or a thread and comes back to the view. The window never waits on the disk.
- **Settings are written through one call** (`Config::edit`), which starts from the file and never from what `Config::load` returned, so an override from the environment is never saved.
- **The drawing helpers are shared, never copied.** A second button drawn by hand is a second pattern (`docs/design.md`, One way to draw each thing).

## The core crate

- **A CLI over every part** (`<app>-core paths | config | update | …`), so a part can be run and timed without the window, by a person or an agent. A timing subcommand over the largest inputs is how a product learns whether a speed-up is needed before building one.
- **State in one folder**, `~/.alkaline/<app>`, from `paths.rs`, overridden by `<APP>_HOME`. Every product keeps its folder in `~/.alkaline`, the studio's one folder in the home, so a person with several of them has one more folder in the home, not one each. A product that kept its folder elsewhere before lists the old places in `paths::before` and moves it there whole at its first launch (`paths::settle`): a rename, never a copy, so the data is never half in each, and a move that fails leaves the data where it was and the app uses it there. A move waits while another copy of the app runs on the old folder (`paths::other_copy_running`: the installed app beside a dev build, or the copy a new launch is about to end): moved under it, that copy makes an empty folder at the old place and writes there. The other copy is looked for only when there is an old folder to move, since the look runs a process at the launch.
- **What a person chose is changed by them alone.** Settings and the window's state are read value by value (`paths::read_as`): one this version cannot take is left at its default by itself, and an update that changes one value's shape leaves every other as it was. A choice that holds for the whole product (whether the rows of tools are out) is one value, not one for each window or kind of file.
- **Writes are a temp file and a rename** (`paths::write_atomic`). A file the window reads is never seen half written.
- **Update** in `update.rs` (`docs/workflow.md`, The update inside the app).
- **A local model is run off the main thread and asked no more than it must.** Its lock is held for all of a load or a run, so nothing on the main thread takes it, even to look (`docs/design.md`, Frames). What is the same in every prompt is read once: the instructions before the last turn took three quarters of a short request, 685 ms of 900. A copy of the model's memory is kept once that part is read, and each request goes on from it while that part is the same. A rollback is no way to it: a model with a recurrent state refuses one. Such a change must leave what the model writes as it was, word for word.

## Probing

Every product can be driven from a script, so a change is looked at by an agent without the person's hands. The template's `docs/probing.md` lists its variables:

- **A probe makes no sound and opens no microphone or camera.** Whatever can be heard (words read aloud, a video, a chime) asks whether a script drives the run and is silent then (`file_view::sys::silent`), so it does not rest on anyone remembering. A sweep that pressed every tool read a report aloud at two in the night, beside the person asleep (December 29, 2026). A script that presses many tools is given the list of those it may press, never of those it may not.
- A second copy runs with its own `<APP>_HOME`, never the copy the person is using.
- Variables pick what the copy shows: an appearance, a language, a section of the settings (`<APP>_APPEARANCE`, `<APP>_LANG`, `<APP>_SETTINGS`), and a list of steps (`<APP>_GO`).
- `<APP>_SHOT=<file>` writes a picture of the window once it is drawn, then quits. A process may take a picture of its own windows without Screen Recording access.
- **A run in a loop leaves nothing in the Dock.** A bare binary started again and again, outside a bundle, can leave a dead tile for each start: a night of timing Tabflip left the person hundreds (December 2026). What is started many times is started from a bundle whose `Info.plist` has `LSUIElement`, or is one process that does the rounds itself.
- **Every product has `<APP>_BEHIND`**, and a script sets it whenever the person may be at the Mac: with it the copy's windows stand past the edge of the screen, none takes the keyboard or comes to the front, and nothing of it acts on the Mac (no key, no tap, no menu bar item). It is in before the product is first probed, and proven by the window server's list, read from before the launch. Toki was once started without it, and its window stood in front of what someone was writing.
- A synthetic click does not reach a background window, so a picture of the state a click leads to does not show the click works. Say what was checked and what was not.
- Memory is the physical footprint (`footprint <pid>`), never the resident size `top` and `ps` give: a window's drawing surfaces are IOSurfaces, which those leave out, and a leak of 2 GB read there as 207 MB. A window is opened and closed many times over and the footprint read after, since a closed window that keeps its surfaces shows no other way.
- A press is shot before and after, and the two pictures compared (`scripts/press-diff.R`): what differs sits inside the control pressed, or the press moved the layout. Every rounded box's corners are cut out and enlarged (`scripts/corners.R`), in both appearances, since a sharp corner does not show in a picture of the whole window (`docs/design.md`, A press moves nothing, No sharp corners).
- Speed is measured before it is worked on, and again after, with a stopwatch in a copy that is taken out when it is done (`docs/probing.md`, Measuring). The first guess is often wrong: a change that looked right saved nothing until it was timed, and a cost that looked like a slow frame was a wait outside any frame.
