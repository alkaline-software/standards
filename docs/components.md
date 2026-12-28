# Shared components

A part every product draws the same and that is too large to copy by hand and keep alike: a crate of its own, in `template/crates/<name>/` here and in `crates/<name>/` of each product that has it, byte for byte the same folder. There are six now: `icons`; `cursors`, which rests on none of the others, so a product takes it or the icons alone; `file-browser`, which rests on the icons; `file-core`, what the studio's apps know of files with no window; `copilot`, which rests on it; and `file-view`, which shows them and rests on all four.

## Rules

- **It is written once, here, and copied whole,** and so is what is vendored under it, `vendor/` in the template and in the product: an engine mended for one product is mended for all. `scripts/shared.R` says where a product's copy has come apart from the one here, puts the one here into a product (`--give`) and brings a product's back (`--take`). A change made while working in a product is brought back in the same session, or the next product to take the crate undoes it.
- **It is a copy in each product, with no address to fetch it from.** A git dependency on a crate that names gpui brings a second gpui into the build the day the two pins differ (`docs/structure.md`, One copy of gpui), needs the network to build, and lets a change made for one product break another's release. A copy moves when the product takes it.
- **It names no product.** What differs from one product to the next is asked of the product, through a trait it implements (`Host`) and through what each asking says (`Ask`). An `if` on which product this is, or a change made in one product's copy, is a part of the trait that is missing: add it here, with a default that does what the others had.
- **A default is the plain case.** A product with nothing special to say implements what has no default and gets the whole part. What only some have (other computers, the system's dialog, pictures drawn small) has a default of none, and with none the part draws no control for it.
- **What is shared is the part, and where it stands is the product's.** Two products that show the same thing have different rooms for it, and the shared crate asks (`Host`) and does not settle it: which tools are out, where a file's pages and headings are listed. Sekai's window is the file's, so its Navigation is beside the page; a file in Emaki has a narrow pane beside a conversation, so the same lists stand at the foot of its files panel (`Host::navigation`), its Save, undo, find and two ways of being seen are in the pane's head (`Host::acts`), and its tools are in rows as tall as that head (`Host::rows`). A product fits the part to its own window through such a question, added to the crate for all, and never by a changed copy or by a second list of its own drawn next to the shared one.
- **It carries its own documents.** How a large one works is in its `docs/`, in the crate, so the product that takes it has them, and its sources point there.
- **It carries its own words, in every language, and its own tests.** The words are in its `locales/words.json` and a test holds the sources to them; the product says only which language. Its icons are the studio's (`icons`), and a test in it holds that each is there. The motion test (`nothing_blinks_by_the_way_it_is_written`) reads its sources as it does a product's.
- **One shared crate may rest on another, and on nothing of a product's.** `scripts/shared.R` takes them in order, and a product that has one has those under it.
- **What it draws answers to the studio's design,** the same as a product's own (`docs/design.md`): it draws with the product's theme and accent, so it has no color of its own.

## The icons

`icons`: the window's icons in one color with the ones that are filled in for a switch and how some of them move, the languages' flags, what files and folders wear, and a few large ones. What each is for is in `docs/design.md`, Icons in the window.

| Asked | Gives |
|---|---|
| `icons::load(path)`, from the product's asset source after its own folder | what a path holds: `icons/<name>.svg`, `icons/on/<name>.svg`, `icons/flags/<code>.svg`, `scenes/<name>.svg`, `files/<light or dark>/<name>.svg`, and a frame of one that moves |
| `icons::icon(path, side)` | a file's icon or a large one as a picture, at the pixels it takes |
| `icons::files::path(name, dark)`, `folder(name, open, dark)` | the path of what a file or a folder of that name wears |
| `icons::files::known(name)`, `of_lang(word)` | whether there is an icon for a file of that name; the icon of a language, by its name or a code block's word |
| `icons::moving` | how long an icon moves and how it stands at a moment, which the template's `widgets::lively` and `turned` play |
| `icons::missing(src, carried)` | the icons a product's sources name that nothing carries, for its test |
| `icons::moving::unmoved(src, buttons, switches)` | the icons given to a control that moves them and with nothing to play there, for its test; `plays` and `turns` say it of one, for a test beside a table |
| `icons::told_apart(src)` | the names given two icons, for its test |

- **A product makes the set its own in three ways, and none is a change to its copy.** An icon in its own `assets/` at the same path stands in for the one here. What it alone draws is written into its own `assets/icons/` by the same scripts, from tables of its own in `scripts/icons/`: `node crates/icons/draw/tools.mjs <kubai-icons> scripts/icons crates/<app>/assets/icons`. And `default-features = false` leaves out what files and folders wear, 2.4 MB, in a product that shows none.
- **What is in `assets/` is written by the scripts in `draw/`** and never changed by hand:

| To | Change | Then run |
|---|---|---|
| give a kind of file an icon, or another | its line in `draw/files.tsv` (how a line is written is at the head of `files.R`), and the names that wear it in `assets/files/names.json` | `Rscript crates/icons/draw/files.R` |
| draw a language's mark | `draw/marks/<name>.svg`, 16 units, `{d}` for the dark tone, `{l}` for the light, `{cut}` for a hole; its name under `languages` in `names.json` | the same |
| say what a folder is for | its line in `draw/folders.tsv` | the same |
| add an icon for the window | a line in `draw/tools.tsv` with Kubai's name for it; in `draw/own.tsv`, drawn by its rules, only for a shape Kubai has none of: look through its 1463 names first | `node crates/icons/draw/tools.mjs <kubai-icons>` |
| fill one in for a switch, or let one move | its name in `draw/on.txt` or `draw/motion.txt`; one of `own.tsv` says how it moves in `fx`, in Kubai's words for the icon nearest to it (`fx` in its file), and one that is to be filled in has the closed shape in `lines` and what is drawn on it, cut out when it is filled, in `on` | `tools.mjs`, then `motion.mjs` with the same arguments, which takes the frames in a Chrome with no window |
| add a large one | `SCENES` in `draw/scenes.mjs` | `node crates/icons/draw/scenes.mjs <kubai-icons> <kubai-icons-static>` |

  The packages are `npm pack kubai-icons@0.31.1` and `kubai-icons-static@0.31.1`, unpacked outside the repository.

- **A crate that carries a folder has a `build.rs` that names it** (`cargo:rerun-if-changed=assets`). Cargo knows the files a build read and not the ones that came after: icons copied into a product were left out of its build, and its tests said they were not there, until some source of the crate changed (December 2026).
- **gpui draws an SVG and no CSS.** A color said as `var(…)` draws nothing and says nothing, and `pathLength` is not read, so a line drawn bit by bit is measured by `motion.mjs`. A test reads every icon with what gpui reads it with.
- **An icon has one color**, so it stands on any ground and reads as a mask in one ink too, as a chosen row and a code block's head draw it. A badge's sign is a hole in its disc for the same reason.
- **The licenses go with it.** Kubai's is MIT, and so is Catppuccin's table of which name wears which icon (`KUBAI-LICENSE`, `NAMES-LICENSE`); both are in the crate's `assets/`. The icons drawn here in Kubai's hand are for the studio's products, and are not to be given out as a set of icons.

### Moving a product to them

1. `cp -R template/crates/icons <product>/crates/`, add it to the root `Cargo.toml`'s `members` and to the app crate's dependencies by path, with `default-features = false` where no file or folder is shown. Its entry in `Cargo.lock` is written by hand, copied from the template's lock, and the build is `--locked` (The file browser, below, says why).
2. The asset source asks `icons::load` after the product's own folder and before the toolkit, as the template's `assets.rs` does; take its three tests with it.
3. Delete from the product's `assets/icons/` every icon the set has, with the license of the set it leaves, and its folder of file icons with the module that reads it. What is left is the product's own.
4. Redraw what is left in the set's hand, from tables in `scripts/icons/`. A mark that is someone's (an agent's, a maker's, a system's) stays as it is.
5. `lively`, `turned` and the `Light` they keep come from the template's `widgets.rs`, with `drawing(window, cx)` called as each window's root begins to draw. A pill and a segmented control use them already there; a switch with an icon of its own takes `turned`.
6. A file's icon is `icons::icon(icons::files::path(name, dark), side)` wherever `img` or the product's own drew one, a code block's `icons::files::of_lang`, as a mask from `files/light/`.
7. Take the tests of the template's `assets.rs` and run them: `no_icon_stands_still_among_the_moving` and `a_name_has_one_icon` (its list of words that say two things is the product's own), and `every_named_icon_is_carried`, which lists each name that is not in the set. One that another product could use is added here first, and the crate copied again.
8. Look for what is no file and so in no list: `rg 'PathBuilder|paint_path'` for a sign drawn by hand, the characters `▾ › × ✓ ← ⌫` in the sources, a group of things named with no icon where it wears one elsewhere, and `rg -i 'tabler|lucide|catppuccin'` for a shape or a license left behind. Each is the set's, or is written down as somebody's mark (`docs/design.md`, Icons in the window).
9. Look at every page in both appearances, before and after: each icon against the word beside it, a direction above all. The picture in the README is taken again at the next release.

## The cursors

`cursors`: what the pointer looks like, one drawing for each thing a press does, in the hand of the icons. Which goes where is in `docs/design.md`, Cursors.

| Asked | Gives |
|---|---|
| `cursors::install()`, before the app runs | the studio's in place of the system's, its arrow apart: every `cursor_pointer`, every field and every handle of the toolkit's has them with no change at the call |
| `div().pointer(Cursor::Cell)`, `Cursor::Cell.style()` | the cursor for a thing, by what a press on it does; `style()` is what `window.set_cursor_style` takes |
| `cursors::for_web()` | a script for a page shown by the system's web view, which draws the system's cursors over it: given to the view as it is made, it puts these in their place and lets a page's own picture be |
| `Cursor::of(style)` | the name of what `window.cursor_style_now()` says, for a probe |
| `cursors::by_shape(src)` | the lines of a product that name a cursor by its shape, for its test |

- **On a Mac.** On Windows and Linux, and in a product that does not call `install`, each is the system's nearest (`near`, beside its name in `src/lib.rs`), so the names are used everywhere and nothing else is asked of a product.
- **It has a color of its own**, the one shared part that does: the accent on a brush, a copy's plus and a handle is the studio's lapis in every product, since the system keeps a cursor once made.
- **To add one or change one**: its line in `draw/cursors.tsv` (how a line is written is at the head of `cursors.R`), then `Rscript crates/cursors/draw/cursors.R`, and for a new one its name in `src/lib.rs` with what it is for and the system's nearest. The second column is the point that presses; the tests hold it to be on the drawing, and the drawing to be clear of its edge.
- **The arrow is the system's**, and so is the one that copies, which has the arrow in it: `Arrow` and `Copy` have a name and no drawing. The system takes the pointer itself while a window is moved by its top and past the window's edge, whatever a product says, so an arrow of our own turned into the system's there and back (December 2026).
- **Its size is the arrow's.** A drawing is on 32 units and 24 points wide, which makes the hand, the I-beam and the cross as large as the system's (its arrow is 10 by 17 points, its I-beam 18 high, its hand 19, its cross 15). At 32 points they were a third larger and read as clumsy beside it. A new one is measured against these, white edge included: 18 points at the most for a plain one.
- It is drawn at one, two, four and eight times its size, the larger ones for a person who has the pointer drawn large.

### Moving a product to them

1. `cp -R template/crates/cursors <product>/crates/`; add it to `members`, to the app crate's dependencies by path, and to `Cargo.lock` by hand as for the icons.
2. Its gpui is the template's: `vendor/gpui` with its three crates, each with its line in `[patch.crates-io]` (`vendor/gpui/UPSTREAM.md`).
3. `cursors::install()` in `main`, before `app.run`.
4. Take `no_cursor_is_named_by_its_shape` with `assets.rs`, and name each line it finds by what a press there does.
5. Go over every place by `docs/design.md`, Cursors, with a probe that puts the pointer there and prints `cursor_style_now()`: each kind of thing, a thing chosen and not, a tool in hand, a drag under way, the room beside and under what can be written in.

## The settings

`settings-panel`: what every product's settings are built from (`docs/design.md`, The settings). `SIZE`, `LEAST` and the measures of the rail, the page and its controls; `group`, `card`, `line`, `line_noted`, `halves`, `top`, `field` and `pick`; `passing`, a note a press leaves; and `plan.rs`, the sections every product shares with their names, icons and order. It draws nothing by itself: a product's `settings.rs` has the rail's rows, whose hovers are its own, and the pages.

### Moving a product to it

1. `cp -R template/crates/settings-panel <product>/crates/`, add it to the root `Cargo.toml`'s `members` and to the app crate's dependencies by path.
2. Take the product's own copies of the measures, `group`, `card`, `line`, `line_noted`, `Said` and `passing` out, and use the crate's.
3. Order and name the sections by the plan, with the test that holds them to it (the template's `settings.rs`). A section that is gone is kept as a name that leads to where its rows went (`section_named`), since `ui.json` and the menu may name it.
4. Picture every section in English, German and Chinese, light and dark, beside the ones before: every row that was there is still there.

## The file browser

`file-browser`: a window that asks for a folder, for files, or for a place to save. Places at the left (pinned, and the folders used lately), back and forward, the folder as a list, columns or icons, a search, a right click's menu, new folders, renaming, moving, the trash with undo; for a save, a field with the name and a question before a file is replaced. A name that cannot be chosen is pale and deaf.

A product says:

| Through | What |
|---|---|
| `Host`, once | the app's name and language; where the panel's state is kept (`kept`, `keep`) and where what is deleted waits for undo (`hold`); the trash; showing a file in the system's file manager |
| `Host`, where it has them | an icon of its own for a kind of file (`icon`), which is the studio's otherwise; whether the person chose the system's dialog (`system`); the folders used lately (`recent`); other computers and how one is reached (`computers`, `remote`), without which the top of the sidebar is this computer's name alone; pictures drawn small (`pictures`); word of a file moved in it (`moved`) |
| `Ask`, at each asking | a folder, files or a save; the title, the icon and the word on the button; **which names can be chosen** (`takes`); the folder and the computer it begins at |

The answer is a `Chosen`: the computer and the paths, or none. With the system's dialog chosen the same `Ask` goes to it, and on a Mac the names `takes` refuses are dimmed there too.

### Moving a product to it

1. Move the product to the icons first (above). `cp -R template/crates/file-browser <product>/crates/`, add it to the root `Cargo.toml`'s `members` and to the app crate's dependencies by path.
2. Add its entry to `Cargo.lock` by hand, copied from the template's lock, with its name in the app's own list, and build `--locked`. Left to resolve a new member by itself, Cargo fetches gpui's newest commit, which need not build.
3. Write the product's side in one file of the app (`browser.rs`): the `Host`, and a function for each thing the product asks for. Call `file_browser::install` and bind `file_browser::key_bindings()` at launch, beside the product's own keys.
4. Put it in the place of every `prompt_for_paths` and `prompt_for_new_path`, and of the product's own panel if it had one, whose places and view are handed over once in `kept`. The system's dialog stays for what only it can choose (an app, on a Mac).
5. Settings, Files: File browser, Built-in or System, and Reset for the pinned folders (`places_made`, `places_reset`).
6. Look at it in both appearances and a long language: the three views, a right click's menu, a save, the question before a file is replaced; open a file with it and save one.

## Showing files

`file-core` and `file-view`: a file as it reads and written in. Markdown, Quarto, LaTeX and Typst in a rendered editor and as code; code and plain text with their grammars, formatters and what git has; notebooks and HTML; CSV, Parquet and workbooks on one grid; Word documents, decks and PDFs, with their tools, the panel beside them, the find, spelling and grammar, drafts that outlive a crash, and the presenting of a deck. How each kind works is in `template/crates/file-view/docs/`, `viewer.md` first: it has the table of what a product writes, and `examples/one_file.rs` is that table as a program of one window.

| A product says | Through |
|---|---|
| its name, its version, its data folder | `file_core::install`, first |
| where the little that is remembered is kept; what opens a file elsewhere | `Host` |
| the sizes, the way a file opens, the language of the spelling, what a save formats | `pane::set(Settings)`, at the start and at each change |
| the faces a document is set in, the window's language, the keys chosen for commands | `fonts::set`, `i18n::set`, `shortcuts` |

A product that saves by itself in a folder a cloud keeps (Onyx) has its texts joined word by word with another device's or person's (`merge`, `together`; `Host::alone`, `began`, `wrote`): the versions the cloud puts aside are read and joined, and undo takes back only what was typed here. A product whose person saves (Sekai, Emaki) has a change from outside as a step of undo.

On an iPhone and an iPad the same panes answer a finger (`touch.rs`, `template/crates/file-view/docs/touch.md`): it is left out as the crate is built for any other system. Two features are on by default and off in a program that has not the room, as an App Store's under 200 MB: `languages` (the largest grammars, and those fetched) and `parquet`.

What stays the product's: which files are open and how they are chosen, the question before a file with changes closes, a notice, the settings' window, the theme. Pictures, video and sound as files of their own are no part of it, only as they stand in a document.

- **It is one crate and not one for each kind.** The panes share the tools' rows, the menus, the zoom, the spelling, the fonts of Office and the drafts, and a product that shows files is asked for all the kinds.
- **It is large, and only a product that shows files has it.** The engines are 24 MB of source in `vendor/`, and a product made with no `--files` is made without them (`scripts/new-product.sh`). A first build is some minutes longer.
- **The engines are vendored where they were changed** (Word's, Excel's and PowerPoint's by storytold, the PDF's, MiTeX, Air's parser), each with an `UPSTREAM.md`, and named in the root `Cargo.toml` under `[patch]`, between `# files: begin` and `# files: end`.
- **The code's editing is in two places.** `editing.rs`, its table and the formatters are in `file-core` and, for a product that colors code and shows no file, in the template's core, line for line. `scripts/shared.R` says when the two differ. Which grammars are fetched is `file-core`'s own list: all but those `file-view` carries.
- **What it draws with, a product may draw with too** (`file_view::widgets`, `menu`, `scroll`, `look`): a product that has it needs no copy of those of its own.

### Moving a product to it

1. The icons, the cursors' crate and the file browser first (above), and with them the template's `vendor/`, whole. The cursors' crate has to be there; `cursors::install` is what puts them in place of the system's, and stays the product's choice.
2. gpui is the template's: `gpui = "0.3.0"` from crates.io in every manifest, `vendor/gpui` and its lines in `[patch.crates-io]`, and `rust-toolchain.toml`. What the product changed in gpui or the toolkit and the template has not is brought here first, with its number in `UPSTREAM.md`; a crate of gpui's only one product changes (`gpui_apple`, for a window drawn into another app's) stays in that product's `vendor/` beside the others, and `scripts/shared.R` names it as the product's own and leaves it where it is, whichever way it copies.
3. `cp -R template/crates/file-core template/crates/file-view <product>/crates/`; both into `members`; what stands between `# files: begin` and `# files: end` in the template's `Cargo.toml` into the product's; the entries of both and of all they rest on into `Cargo.lock`: the template's lock with the product's own crates in the place of the template's is the shortest way, then `cargo metadata --offline` once and `--locked` from there on.
4. The product's core drops the modules `file-core` has and names them from it (`pub use file_core::{check, editing, latex, …}`), so what else reads them goes on as it is. Its paths stay its own.
5. The product's side in one file: `Host`, the settings turned into `Settings`, the events. Every product has every tool; what it chooses is where the few that are done to a file as a whole stand.
6. The pane that showed files goes, with its web view, its pictures and its editor; what the product drew with them elsewhere (a text field that shows markdown as it is written) names `file_view::live`, `prose` and `pictures`. A key the product has that a pane has too (⌘B for a sidebar) is decided once, in the product's bindings, which are asked before the panes'.
7. A file on another computer is shown from a copy on this one, and what is written there is seen and sent by whatever made the copy: the panes read and write the disk alone.
8. The drafts of the product's old pane are taken up once: `state/drafts.json` has rows of a path and its text, `drafts::load` reads those, and one of another shape is turned into one before it is called.
9. Look at every kind in `file-view`'s own table (`docs/files.md`) in both appearances and at the pane's least width: a row with no room folds its last tools under a button. Write in each, save it and open it in the program it is from; end the app by force with changes in one of Office's, and open it again.

## The copilot

`copilot`: what comes next in a text, from a small model of the person's own subscription, reached through the command line they have (Claude Code, Codex, Antigravity) and kept running. It has no window: `file-view` draws the gray text (`suggest.rs`), and a product asks its own small questions through it too, as Emaki does for its explanations and labels. Its rules, its wire and its figures are in `template/crates/copilot/README.md`.

- **`file-view` rests on it**, so a product that shows files has it. It asks nothing until the person turns it on in the product's settings.
- **What a product gives it** is a `House` (its name, where the programs are, an empty folder of its own), and in its settings three rows: on or off with whose servers the words go to, which program, which model. Every program is listed, whether it is here or not. Where the one chosen is not installed or nobody is signed in to it, the third row has that in the place of its models: a word, and the command that signs in, which a press copies, or a button to its page on installing it. `Copilot::look` says which, as the page is shown and as its window comes to the front.
- **What must hold**: a file that may hold a secret is never sent, a child has no tools and none of the person's settings, nothing asked is left in a list or a folder of the person's, no question sees the one before it, and every child ends with the product.
