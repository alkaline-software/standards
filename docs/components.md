# Shared components

A part every product draws the same and that is too large to copy by hand and keep alike: a crate of its own, in `template/crates/<name>/` here and in `crates/<name>/` of each product that has it, byte for byte the same folder. There are two now: `icons`, and `file-browser`, which rests on it.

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

- **A product makes the set its own in three ways, and none is a change to its copy.** An icon in its own `assets/` at the same path stands in for the one here. What it alone draws is written into its own `assets/icons/` by the same scripts, from tables of its own in `scripts/icons/`: `node crates/icons/draw/tools.mjs <kubai-icons> scripts/icons crates/<app>/assets/icons`. And `default-features = false` leaves out what files and folders wear, 2.4 MB, in a product that shows none.
- **What is in `assets/` is written by the scripts in `draw/`** and never changed by hand:

| To | Change | Then run |
|---|---|---|
| give a kind of file an icon, or another | its line in `draw/files.tsv` (how a line is written is at the head of `files.R`), and the names that wear it in `assets/files/names.json` | `Rscript crates/icons/draw/files.R` |
| draw a language's mark | `draw/marks/<name>.svg`, 16 units, `{d}` for the dark tone, `{l}` for the light, `{cut}` for a hole; its name under `languages` in `names.json` | the same |
| say what a folder is for | its line in `draw/folders.tsv` | the same |
| add an icon for the window | a line in `draw/tools.tsv` with Kubai's name for it, or in `draw/own.tsv` for a shape Kubai has none of | `node crates/icons/draw/tools.mjs <kubai-icons>` |
| fill one in for a switch, or let one move | its name in `draw/on.txt` or `draw/motion.txt` | `tools.mjs`, then `motion.mjs` with the same arguments, which takes the frames in a Chrome with no window |
| add a large one | `SCENES` in `draw/scenes.mjs` | `node crates/icons/draw/scenes.mjs <kubai-icons> <kubai-icons-static>` |

  The packages are `npm pack kubai-icons@0.31.1` and `kubai-icons-static@0.31.1`, unpacked outside the repository.

- **gpui draws an SVG and no CSS.** A color said as `var(…)` draws nothing and says nothing, and `pathLength` is not read, so a line drawn bit by bit is measured by `motion.mjs`. A test reads every icon with what gpui reads it with.
- **An icon has one color**, so it stands on any ground and reads as a mask in one ink too, as a chosen row and a code block's head draw it. A badge's sign is a hole in its disc for the same reason.
- **The licenses go with it.** Kubai's is MIT, and so is Catppuccin's table of which name wears which icon (`KUBAI-LICENSE`, `NAMES-LICENSE`), and Tabler's shape of GitHub's mark (`TABLER-LICENSE`); all are in the crate's `assets/`. The icons drawn here in Kubai's hand are for the studio's products, and are not to be given out as a set of icons.

### Moving a product to them

1. `cp -R template/crates/icons <product>/crates/`, add it to the root `Cargo.toml`'s `members` and to the app crate's dependencies by path, with `default-features = false` where no file or folder is shown. Its entry in `Cargo.lock` is written by hand, copied from the template's lock, and the build is `--locked` (The file browser, below, says why).
2. The asset source asks `icons::load` after the product's own folder and before the toolkit, as the template's `assets.rs` does; take its three tests with it.
3. Delete from the product's `assets/icons/` every icon the set has, with its `TABLER-LICENSE`, and its folder of file icons with the module that reads it. What is left is the product's own.
4. Redraw what is left in the set's hand, from tables in `scripts/icons/`. A mark that is someone's (an agent's, a maker's, a system's) stays as it is.
5. `lively`, `turned` and the `Light` they keep come from the template's `widgets.rs`, with `drawing(window, cx)` called as each window's root begins to draw. A pill and a segmented control use them already there; a switch with an icon of its own takes `turned`.
6. A file's icon is `icons::icon(icons::files::path(name, dark), side)` wherever `img` or the product's own drew one, a code block's `icons::files::of_lang`, as a mask from `files/light/`.
7. Run the tests: `every_named_icon_is_carried` lists each name that is not in the set. One that another product could use is added here first, and the crate copied again.
8. Look at every page in both appearances, before and after: each icon against the word beside it, a direction above all. The picture in the README is taken again at the next release.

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
