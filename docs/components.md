# Shared components

A part every product draws the same and that is too large to copy by hand and keep alike: a crate of its own, in `template/crates/<name>/` here and in `crates/<name>/` of each product that has it, byte for byte the same folder. There are three now: `icons`; `cursors`, which rests on neither of the others, so a product takes it or the icons alone; and `file-browser`, which rests on the icons.

## Rules

- **It is written once, here, and copied whole.** `scripts/shared.R` says where a product's copy has come apart from the one here, puts the one here into a product (`--give`) and brings a product's back (`--take`). A change made while working in a product is brought back in the same session, or the next product to take the crate undoes it.
- **It is a copy in each product, with no address to fetch it from.** A git dependency on a crate that names gpui brings a second gpui into the build the day the two pins differ (`docs/structure.md`, One copy of gpui), needs the network to build, and lets a change made for one product break another's release. A copy moves when the product takes it.
- **It names no product.** What differs from one product to the next is asked of the product, through a trait it implements (`Host`) and through what each asking says (`Ask`). An `if` on which product this is, or a change made in one product's copy, is a part of the trait that is missing: add it here, with a default that does what the others had.
- **A default is the plain case.** A product with nothing special to say implements what has no default and gets the whole part. What only some have (other computers, the system's dialog, pictures drawn small) has a default of none, and with none the part draws no control for it.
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
| fill one in for a switch, or let one move | its name in `draw/on.txt` or `draw/motion.txt`; one of `own.tsv` says how it moves in its last column, in Kubai's words for the icon nearest to it (`fx` in its file) | `tools.mjs`, then `motion.mjs` with the same arguments, which takes the frames in a Chrome with no window |
| add a large one | `SCENES` in `draw/scenes.mjs` | `node crates/icons/draw/scenes.mjs <kubai-icons> <kubai-icons-static>` |

  The packages are `npm pack kubai-icons@0.31.1` and `kubai-icons-static@0.31.1`, unpacked outside the repository.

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
2. Its gpui is the template's: `vendor/gpui` with both crates, and `gpui` and `gpui_macos` in `[patch]`; take the `source` line off `gpui_macos` in `Cargo.lock`.
3. `cursors::install()` in `main`, before `app.run`.
4. Take `no_cursor_is_named_by_its_shape` with `assets.rs`, and name each line it finds by what a press there does.
5. Go over every place by `docs/design.md`, Cursors, with a probe that puts the pointer there and prints `cursor_style_now()`: each kind of thing, a thing chosen and not, a tool in hand, a drag under way, the room beside and under what can be written in.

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
