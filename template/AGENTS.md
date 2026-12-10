# AGENTS.md

## What this is

**Starter** is the template every Alkaline Software app begins from: a Rust and GPUI desktop app for macOS, Windows and Linux with the studio's window, settings, motion, languages, icons and release already in place. An iPhone and an iPad build is added only when the person decides the product goes to the App Store for them, once and for good: from then on every round includes them, and everything of theirs is in a `docs/ios.md` of its own. Its page (`Shell::render_page`) is a sample of every pattern; a product replaces it and keeps the rest.

## Rules that hold everywhere

- **Nothing jumps.** What appears, goes, opens, closes, grows or moves does so over a moment, with the pattern its neighbors use (`widgets.rs`, `menu.rs`, `shell.rs`). No pause at the end of a motion.
- **Only what is on top answers the pointer.** On a sheet, a menu or any card over the window nothing of the page under it lights, changes the cursor or shows a tooltip; beside the card the page answers the pointer as ever, and a press there puts the card away and presses nothing. A layer under a card is `widgets::press_off`, never a scrim that occludes; a listener that reads where the pointer is lights something only where a hitbox of its own is hovered (`widgets.rs`, `menu.rs`).
- **A press moves nothing.** A press changes what is in its own place and nothing else: no row, card, pill or page grows, shrinks or moves by a pixel, in any direction. What it has to say goes in room that is there in every state (the button's own words, beside the row's name with `line_noted`, a line under the row in every state, a tooltip) and passes after six seconds, faded in and out (`passing`), unless what it says is still going on; a control whose words change is one width in every language (`UPDATE_W`, `LANG_W` in `settings.rs`, `WORK_W` in `shell.rs`). Checked before and after the press (`scripts/press-diff.R`, `docs/probing.md`).
- **No sharp corners.** A rounded box is round at every corner whatever is drawn in it. gpui clips content to the rectangle, never the rounded corner, so a box whose content reaches a corner lays `widgets::round_corners` last, in the opaque color seen around it (the page card, the box of rows). Checked enlarged (`scripts/corners.R`, `docs/probing.md`).
- **A motion that repeats runs on the window's clock** (`ambient::phase`), never `Animation::repeat`.
- **A motion keeps no id.** What comes and goes with anything that has an id inside it moves off the product's own clock (`Motion::amount`, `widgets::next_frame`) on itself or on a box with no id, never in a `with_animation` that is there only while it moves or whose id carries the state: in gpui an element's id is part of the id of everything in it, so adding, dropping or renaming it loses their state and a fade inside plays again, a blink (`widgets.rs`, `menu.rs`, `shell.rs`).
- **A sidebar stands on one grid**, counted from a card's inner edge, the same in every card and row: a row's first drawing centered in a column 22 wide and 7 in, its words 6 after it, what can be pressed at its right end centered in the same column mirrored (7 from the right, each one before it 28 further in), a band 36 tall so its icon has 7 of air on three sides, a row's plate 4 in. A button on a row that lights under the pointer has no plate of its own, only its icon brightening; a thing's right-click menu is the same wherever it shows.
- **Nothing slow is asked while a frame is built, and the main thread never waits.** A hover draws the window whole, so what `render` calls runs at every hover: what the system has is found once, at launch (`fonts::install`). A wait on the main thread holds every frame and event, and a motion that was under way appears whole: a lock a model holds, a large file, a sound go to a thread of their own. A list that grows with use draws what is in view. Speed is measured before and after (`docs/probing.md`, Measuring), and every optimization pass is logged (`docs/optimize.md`).
- **Every scroller that goes up and down names itself** to the router as it is drawn (`Scrollers::name`), or a flick in it scrolls whatever the pointer reaches next.
- **A button is `choice_pill`**, a pill with an icon before its word. The toolkit's `Button` is only for an icon alone.
- **Every word the window shows goes through `i18n::t`** and is in `locales/words.json` in every language; `cargo test -p starter-app` fails otherwise.
- **A key is drawn on caps** through `key_text`, `kbd_hint` or `tip`, named as the Mac has it and bound as `secondary-<key>`.
- **Every child process starts through `starter_core::process::command`**, never `Command::new`.
- **Per-system calls live in `sys.rs`**, each with a body for every system.
- **One copy of gpui.** The pin is in `Cargo.lock`. Changes to the toolkit go in `vendor/gpui-component/`, marked `(Studio addition.)` and listed in its `UPSTREAM.md`. Build from the root, never inside `vendor/`.

## Layout

```
Cargo.toml                 the workspace and the one version
crates/starter-core/       everything without a window: paths, config, process, update, the CLI
crates/starter-app/        the window
  src/main.rs                menus, key bindings, the main window
  src/shell.rs               the main view: frame, sidebar, card, the sample page
  src/settings.rs            the settings window: rail, group, line, line_noted, passing
  src/widgets.rs             the shared drawing: choice_pill, key_text, tip, page_in, round_corners, Motion
  src/menu.rs                the app's own menu, in and out in motion
  src/scroll.rs              a gesture stays in the scroller it began in
  src/ambient.rs             the window's clock
  src/look.rs                appearance, accents, code's inks
  src/fonts.rs               the faces carried
  src/assets.rs              the icons and pictures built in
  src/file_icons.rs          Catppuccin's file icons
  src/i18n.rs                the window's words in eight languages
  src/sys.rs                 per-system calls
  src/csd.rs                 the window's own buttons where the system draws none
  src/ui_state.rs            what the window remembers
  assets/ themes/ locales/   icons, fonts, the app icon; the palette; the words
  macos/ windows/ linux/     what each system's package needs
vendor/                    the toolkit and the blocks crate, each with an UPSTREAM.md
scripts/                   the dev build, the icon, the README's picture (make-readme-gif.sh, readme/), the release, the checks on a press and a corner (press-diff.R, corners.R)
docs/                      release.md, probing.md, optimize.md (the optimization passes and their log)
```

## Running it

```
cargo test -p starter-core -p starter-app
cargo build -p starter-app && scripts/dev-app.sh
```

One dev build at a time. After a change to the app, build it and run `scripts/relaunch.sh` as the last command.
