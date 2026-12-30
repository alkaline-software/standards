# Layout

Where each part is, a line a file.

```
Cargo.toml                 the workspace and the one version
crates/starter-core/       everything without a window: paths, config, process, update, the person (you.rs), the faces fetched (faces.rs, packs.rs), editing code (editing.rs, editing/langs.rs), the CLI
crates/starter-app/        the window
  src/main.rs                menus, key bindings, the main window
  src/shell.rs               the main view: frame, sidebar and its rail, card, the sample page
  src/settings.rs            the settings window: rail, group, line, line_noted, passing
  src/avatar.rs              the person's picture and name, kept once for every app of the studio (starter_core::you), at the sidebar's foot, the rail's and in General
  src/browser.rs             the file browser's side of the product: its state, small pictures, what is asked for
  src/widgets.rs             the shared drawing: choice_pill, key_text, tip, page_in, round_corners, Motion, Fig
  src/empty.rs               what stands behind the sidebar's list while it is empty
  src/menu.rs                the app's own menu, in and out in motion
  src/scroll.rs              a gesture stays in the scroller it began in
  src/ambient.rs             the window's clock
  src/licenses.rs            the notices of what the app is made with (assets/licenses.txt), opened from About
  src/look.rs                appearance, accents, code's inks
  src/fonts.rs               the faces carried and fetched
  src/assets.rs              the product's own icons and pictures, then the studio's, then the toolkit's
  src/i18n.rs                the window's words in eight languages
  src/sys.rs                 per-system calls
  src/csd.rs                 the window's own buttons where the system draws none
  src/ui_state.rs            what the window remembers
  assets/ themes/ locales/   fonts, the app icon; the palette; the words
  macos/ windows/ linux/     what each system's package needs
crates/icons/              the studio's icons, the same crate in every product, and the scripts that draw them (draw/)
crates/file-browser/       the panel files, folders and places are asked for in, the same crate in every product of the studio (src/browser.rs)
crates/file-core/          what a file is, read and written, with no window; only in a product that shows files, as the next
crates/file-view/          a file shown and written in, with its documents (docs/) and the least window that has one (examples/one_file.rs)
vendor/                    the toolkit, gpui and the blocks crate, each with an UPSTREAM.md
scripts/                   the dev build, the icon, the README's picture (make-readme-gif.sh, readme/), the release and the virtual machines emptied after it (vm-clean.R), the checks on a press, a corner, a motion, a line written in and the languages (press-diff.R, corners.R, film.R, caret.R, languages.R), the notices of all that is linked in (licenses.R, the usual texts in licenses/)
docs/                      principles.md (the rules whole), layout.md, running.md, release.md, probing.md, optimize.md (how a pass is done, and its rules)
records/                   what is kept over time, a row a thing: optimize.csv, and faults.csv from the first fault; read and written with scripts/records.R
```
