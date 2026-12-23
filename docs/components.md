# Shared components

A part every product draws the same and that is too large to copy by hand and keep alike: a crate of its own, in `template/crates/<name>/` here and in `crates/<name>/` of each product that has it, byte for byte the same folder. There is one now, `file-browser`.

## Rules

- **It is written once, here, and copied whole.** `scripts/shared.R` says where a product's copy has come apart from the one here, puts the one here into a product (`--give`) and brings a product's back (`--take`). A change made while working in a product is brought back in the same session, or the next product to take the crate undoes it.
- **It is a copy in each product, with no address to fetch it from.** A git dependency on a crate that names gpui brings a second gpui into the build the day the two pins differ (`docs/structure.md`, One copy of gpui), needs the network to build, and lets a change made for one product break another's release. A copy moves when the product takes it.
- **It names no product.** What differs from one product to the next is asked of the product, through a trait it implements (`Host`) and through what each asking says (`Ask`). An `if` on which product this is, or a change made in one product's copy, is a part of the trait that is missing: add it here, with a default that does what the others had.
- **A default is the plain case.** A product with nothing special to say implements what has no default and gets the whole part. What only some have (other computers, the system's dialog, pictures drawn small) has a default of none, and with none the part draws no control for it.
- **It carries its own words, in every language, and its own tests.** The words are in its `locales/words.json` and a test holds the sources to them; the product says only which language. Its icons are the product's, by the names in `ICONS`, and a test in the product holds that each is there. The motion test (`nothing_blinks_by_the_way_it_is_written`) reads its sources as it does a product's.
- **What it draws answers to the studio's design,** the same as a product's own (`docs/design.md`): it draws with the product's theme and accent, so it has no color of its own.

## The file browser

`file-browser`: a window that asks for a folder, for files, or for a place to save. Places at the left (pinned, and the folders used lately), back and forward, the folder as a list, columns or icons, a search, a right click's menu, new folders, renaming, moving, the trash with undo; for a save, a field with the name and a question before a file is replaced. A name that cannot be chosen is pale and deaf.

A product says:

| Through | What |
|---|---|
| `Host`, once | the app's name and language; the icon a file or a folder wears; where the panel's state is kept (`kept`, `keep`) and where what is deleted waits for undo (`hold`); the trash; showing a file in the system's file manager |
| `Host`, where it has them | whether the person chose the system's dialog (`system`); the folders used lately (`recent`); other computers and how one is reached (`computers`, `remote`), without which the top of the sidebar is this computer's name alone; pictures drawn small (`pictures`); word of a file moved in it (`moved`) |
| `Ask`, at each asking | a folder, files or a save; the title, the icon and the word on the button; **which names can be chosen** (`takes`); the folder and the computer it begins at |

The answer is a `Chosen`: the computer and the paths, or none. With the system's dialog chosen the same `Ask` goes to it, and on a Mac the names `takes` refuses are dimmed there too.

### Moving a product to it

1. `cp -R template/crates/file-browser <product>/crates/`, add it to the root `Cargo.toml`'s `members` and to the app crate's dependencies by path.
2. Add its entry to `Cargo.lock` by hand, copied from the template's lock, with its name in the app's own list, and build `--locked`. Left to resolve a new member by itself, Cargo fetches gpui's newest commit, which need not build.
3. Write the product's side in one file of the app (`browser.rs`): the `Host`, and a function for each thing the product asks for. Call `file_browser::install` and bind `file_browser::key_bindings()` at launch, beside the product's own keys.
4. Give it the icons in `file_browser::ICONS`, with the test that each is carried, and the folders of the file icons.
5. Put it in the place of every `prompt_for_paths` and `prompt_for_new_path`, and of the product's own panel if it had one, whose places and view are handed over once in `kept`. The system's dialog stays for what only it can choose (an app, on a Mac).
6. Settings, Files: File browser, Built-in or System, and Reset for the pinned folders (`places_made`, `places_reset`).
7. Look at it in both appearances and a long language: the three views, a right click's menu, a save, the question before a file is replaced; open a file with it and save one.
