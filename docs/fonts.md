# Fonts

How the studio's faces are kept and how a product gets them: `assets/fonts/`, `scripts/font-packs.R`, and in the template `faces.rs` and `packs.rs` (core) and `fonts.rs` (app). Which faces a product offers and what each is for is in `docs/design.md`, The type.

Every face but the system's lives here once. A product carries only what a new install is drawn with and fetches the rest from here when a person presses a tile. This is the one thing a product takes from this repository while it runs; everything else is copied into it when it is made.

## Rules

- **A published pack is never replaced.** An app takes only the bytes whose SHA-256 it was built with, so a pack changed in place is refused by every copy out there. A face added or changed goes out with all the others under the next release's name.
- **A face comes here first.** A product never takes a font file from a site, another product or a person's machine: the file is added here, and its pack is fetched or its file copied from here. Two products with their own copies come apart the day one is updated.
- **Each license goes with its files,** in the folder and in the pack. Only a license that lets a file be given away with an app is taken (the SIL Open Font License, the GUST Font License, MIT). Apple's and Anthropic's faces are never here.
- **A face is a static file a weight.** Handed a variable font, gpui holds one face of it and draws every bold as regular.
- **A key is for good.** It names the folder, the pack, the tile, the folder on a person's disk and the choice in their settings file. A face drawn anew by its makers keeps its key; another face gets another.
- **A face chosen and not here falls back to the system's,** and is fetched again at the next launch. No download holds the window, and a failed one leaves the tile to be pressed again.

## What is here

```
assets/fonts/
  fonts.json          the manifest: the release's name, and every face
  <key>/              one face
    <File>-<Weight>.ttf or .otf
    OFL.txt           its license (GUST.txt, LICENSE.txt)
assets/office-fonts/  open faces for Office's documents (below)
scripts/font-packs.R  makes the packs, the manifest and a product's list
dist/fonts/           the packs, made and never committed
```

| Kind | Keys |
|---|---|
| `serif` | `source-serif`, `literata`, `newsreader`, `lora` |
| `sans` | `source-sans`, `inter`, `plex-sans`, `geist` |
| `cjk-serif`, `cjk-sans`, `cjk-kai` | `noto-serif-sc`, `noto-sans-sc`, `wenkai` |
| `mono` | `jetbrains`, `geist-mono`, `plex-mono`, `maple` |
| `symbols`, `math`, `wordmark` | `nerd-symbols`, `new-cm-math`, `belleza` |

A weight is read from the end of a file's name: Light, Regular, Italic, Medium, SemiBold or Bold. In `fonts.json` a face's key, name, native name, family (what the text system knows it by), kind, version, license and source are written by hand; its files, their sizes and sums and its pack are written by the script.

## The release

The packs are on this repository's GitHub release named in `fonts.json` (`fonts-v1`), a prerelease: `https://github.com/alkaline-software/standards/releases/download/fonts-v1/<key>.zip`, with `fonts.json` beside them. The files are kept in the repository as they are and the packs on a release, so a clone holds each face once and a download is one zip from GitHub's own servers.

Adding or changing a face:

1. Put its files and its license in `assets/fonts/<key>/`, and its lines in `fonts.json`.
2. Where the release `fonts.json` names is published, name the next one (`fonts-v2`).
3. `Rscript scripts/font-packs.R`, then again with `--check`.
4. Commit, and on the person's word `Rscript scripts/font-packs.R --publish`. It stops where that release exists.
5. A product moves to the new release when its `packs.rs` is next written. The old one stays for the copies built with it.

## In a product

| File | What it does |
|---|---|
| `<app>-core/src/packs.rs` | the release and the packs this product fetches, each with its size and sum. Written by the script, never by hand |
| `<app>-core/src/faces.rs` | `pack`, `has`, `files`, `here` and `fetch`: a pack to a file, its sum taken as it comes, unpacked beside its folder and renamed into place at `<home>/fonts/<key>/`. `<APP>_FONTS` names another address for a probe |
| `<app>-app/src/fonts.rs` | `ready` and `add_fetched`: a fetched face's files mapped and handed to the text system, at launch for those that are here and at once for one that has just come |
| the Font section | a tile a face, drawn in itself once it is here and with an arrow at its corner until then; a line along its foot while it comes; an alert when it did not; a pill for them all at the section's title |

`packs.rs` for the faces a product offers, from this folder:

```
Rscript scripts/font-packs.R --rust ../<app>/crates/<app>-core/src/packs.rs literata inter wenkai
```

What a product carries is what its first window is set in, and the wordmark's face. A product that begins in the system's face carries the wordmark's alone.

## Faces for Office's documents

`assets/office-fonts/` has open faces drawn to the widths and the line of Office's, from [Open Metric Fonts](https://github.com/open-metric-fonts/open-metric-fonts), a folder a family with its license and its log. They are never offered for a window's text: a document that names Aptos or Candara on a computer without it is set in the one drawn to its widths, so its lines and pages break where they do in Office. Which stands for which is one table, `wordcraft_fonts::word::STAND_INS`, read by Word's pages, a workbook's cells and slides alike.

- They are one pack, on a release of its own (`office-fonts-v1`). `Rscript scripts/office-fonts.R` makes it and writes the file crates' list of it, `--check` holds the list to the files, and `--publish` puts it out on the person's word. A published pack is never replaced.
- The file crates fetch it (`file_core::look_alikes`), so a product that shows Office's files has it with them, and it is kept once for every product in `~/.alkaline/office-fonts/`.
- **A family is added only after it was laid out beside the original**, on a computer with Office: `OFFICE_PAIRS=<pairs> OFFICE_PAIRS_FACES=<folder> cargo test -p file-view --lib beside_offices_own -- --ignored --nocapture` says how many lines break at the same letter. Where they do not all agree it is not taken.
- **No face of Microsoft's is measured, carried or served.** Aptos comes from Microsoft's own server to the person (`file_core::aptos`).

### Moving a product that has its fonts another way

1. Copy `faces.rs` from the template into its core, with `sha2` and `zip` in the core's `Cargo.toml` and `memmap2` in the app's, and write its `packs.rs` with the line above. A product that had a `faces.rs` and a release of its own keeps its functions' callers as they are: the names are the same.
2. Compare each of its font files with the one here (`fonts.json` has the sums). A file that differs is looked into before it goes.
3. Take out of its `assets/fonts/` and of `FACES` every face a new install is not drawn with, and its own pack script.
4. Give the tiles the keys here. A settings file that names another key is read as the one here from then on.
5. Leave a release of its own that had packs on it where it is: the copies people have fetch from it.
6. Try it with no network, with a pack cut short, and with the folder of fetched faces removed while one of them is chosen. To try it before a release is published, serve `dist/fonts/` (`python3 -m http.server -d dist/fonts`) and set `<APP>_FONTS` to it.
