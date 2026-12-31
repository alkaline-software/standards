# One Fonts page, and fonts kept once

Agreed on December 31, 2026, and not begun. The four products with a Fonts page (Sekai, Emaki, Toki, Onyx) are to have the same one, written once, over font files that are fetched once for all of them.

## Rows

In `records/todo.csv`, found with `Rscript scripts/records.R todo plans/fonts.md`:

- A face's sample cut off at its foot
- One Fonts page and one folder of fonts

## What was asked

1. The page and what it does are designed once. A face is downloaded once and every product has it. Office's faces are Sekai's and Emaki's alone, and one download serves both.
2. The page is the same in every product, pixel by pixel. Sekai and Emaki have the Office row under it.
3. Sizes differ by product, so the shared part lets each product say its own. The form was left to us, and is settled below (Sizes).
4. The foot of the g is cut off in some tiles, on the phone and on the Mac.
5. Toki's choice of which font sets the numbers is in all four, since the words of every product have them. It was Numbers and symbols and is now Numbers alone: a full-width sign is always the CJK font's and a half-width one always the English font's.
6. The fifth column is Toki's in all four: System over Custom, past an upright line, and the line is drawn in the CJK group too.

## What is so now

Read from the code on December 31, 2026.

| | Sekai | Emaki | Onyx | Toki |
|---|---|---|---|---|
| The page | `settings/fonts.rs` | `workbench/settings.rs`, `fonts_rows` | `settings.rs`, `fonts_rows` | `faces.rs` |
| First group's name | English font | Chat font | English font | English font |
| Fifth column | Custom, as tall as both rows | the same | the same | System over Custom, past a line |
| Monospace group | yes | yes | yes | none |
| Tile's height, gap, room round the row | 52, 6, 10 | 54, 6, 14 by 10 | 52, 6, 10 | 58, 8, 12 |
| Sample's line | 24 | 24 | 24 | 28 |
| Sizes | 2, at the groups' names | 5 and three presets, on a page of their own | 2, at the groups' names | none |
| A size can be typed | no | yes, to a tenth | no | |
| Download All | at the page's title | at the first group's name | at the page's title | at the page's title |
| A custom face's weight can be chosen | no | yes | no | no |
| Digits and signs both scripts have | always the English font | always the English font | always the English font | a choice of the two, Numbers and symbols |
| The Office row | yes | yes | none | none |
| Narrow window, a finger's measures | no | no | yes | no |

`faces.rs` in each core is the template's with another variable's name, and Onyx's has one thing more: on iOS the folder is kept out of the device's backups. Each product keeps what it fetched in `~/.alkaline/<app>/fonts/<key>/`. On the Mac this was read on, the four folders hold 331 MB, nearly all of it the same files four times.

Office's faces are kept once already, in `~/.alkaline/office-fonts/` (`file-core/src/shelf.rs`), with one row for both products (`file-view/src/aptos.rs`). What is left there is to see that a product already open notices what the other fetched.

## The cut letter

**Cause.** A sample is 20 points in a line 24 tall with `overflow_hidden`. gpui centers a face's ascent and descent in the line, and each face has its own, so the letters stand at another height in each tile, and whatever passes the line's foot is cut. Measured with CoreText on the faces in `assets/fonts/`:

| Face | Baseline in a line of 24 | The g past the foot |
|---|---|---|
| Source Serif | 19.0 | 0.3 inside |
| Literata | 20.7 | **1.3 cut** |
| Newsreader | 16.7 | 2.1 inside |
| Lora | 19.3 | **0.7 cut** |
| Source Sans | 18.2 | 1.3 inside |
| Inter | 19.3 | 0.4 inside |
| IBM Plex Sans | 19.5 | 0.3 inside |
| Geist | 19.1 | 1.7 inside |

It is also why the samples of one row do not stand on one line: Newsreader is 4 points over Literata. The CJK and monospace samples have room to spare. Toki's line of 28 cuts none of the eight, and its samples are as uneven.

**Mend.** The sample's line is 28 in the same tile, and every sample stands on one baseline, 21 points down, whatever its face's own ascent. The deepest g of the eight goes 5.4 under the baseline and the tallest A 14.6 over it, so both fit. The tile stays 52 tall: 28, the gap of 1 and the name's line come to about 48 of its 50. A sample is cut at its sides alone (`overflow_x_hidden`), since a face from the person's machine may go deeper than any of ours. The tall Custom sample and a finger's measures are held to the same.

**Test.** For every face offered, the sample's ink, from the font's own outlines, is inside its line, and all baselines of a row are equal.

It can go out before the shared page, in the next release of Sekai, Emaki or Onyx. The mend is then copied into the shared page.

## The shared part

A crate, `fonts-page`, in `template/crates/`, the same byte for byte in the four products (`docs/components.md`). It rests on `icons`, `file-browser` (its `names`, for the search) and `settings-panel`. It has:

- the faces offered, their order and their names, and one `packs.rs` for all of them, written by `scripts/font-packs.R`;
- the folder of fonts, the fetching, and handing a face to the text system;
- the page: the groups, the tiles, Custom with its list, Numbers, Download All, the sizes;
- the cutting of a text into stretches of one face, which Numbers needs;
- its words in every language, and its tests.

A product says, through a trait:

| Asked | Sekai | Emaki | Onyx | Toki |
|---|---|---|---|---|
| Which groups | English, CJK, Monospace | the same | the same | English, CJK |
| What each group is set to now, and what to do when it changes | its settings | its settings | its settings | its settings |
| The faces it carries | its own | its own | its own | its own |
| Its sizes | 2 | 5, with presets | 2 | none |
| The Office row | yes | yes | none | none |
| Narrow, and under a finger | no | no | on an iPhone and an iPad | no |

What a product may not say is a measure, a name of a group, an order or a color. The accent is the theme's.

**The files are shared and the choice is not.** Choosing Inter in Onyx leaves Emaki as it was, and Emaki needs no download to choose it too.

### The page

- Sekai's measures: tiles 52 tall, 6 apart, 10 round a row, five tiles of one width in every group.
- The names are English font, CJK font, Monospace font, in every product. Emaki's Chat font takes the first.
- **The fifth column is Toki's: System over Custom, each a tile like the others, under the labels On this Mac and Custom, past an upright line** (the owner's word, December 31, 2026; `docs/design.md`, The type, has it so already). Sekai, Emaki and Onyx gain System by it, and their tall Custom tile goes.
- **The line is in every group.** The CJK row in Toki leaves its room already, a clear point wide, so there it is only given its color. The monospace row takes the same line before its Custom, so the five tiles stand under each other all the way down.
- Download All is at the page's title in every product. Where the title has the Fonts and Size switch, it stands to the switch's left.
- The list behind Custom is the fullest of those there are (Emaki's, with the weights), so three products gain a setting for the weight (`…_custom_style`).
- **Numbers stands at the right of the CJK font's name**: its word, then a small choice of English or CJK, as tall as the size steppers. That place is empty in all four, and it takes no height. As a row of its own, as Toki has it now, it would make the page scroll in Sekai and Emaki: Sekai's page ends about 27 points over the window's foot today, and a row with its gap takes about 60. On a narrow page, which scrolls as it is, it is a row under the CJK tiles.
- The Office row stands last, as it is.

### Sizes

A product gives a list of its sizes: key, name, group, first value, least, most, and presets where it has them. The crate chooses the form, so two products with the same kind of sizes always look the same:

| What the product has | Where the sizes stand |
|---|---|
| none | nowhere, and no room is left for them |
| at most one a group, and no presets | at the right of the group's name |
| more than one in a group, or presets | on a Size page, behind the switch at the title's right |

So Sekai and Onyx keep theirs beside the name, Emaki keeps its page, and Toki has none: its calendar is laid out for its own sizes. A control beside a name takes no height from the group, so the tiles stand at the same place in all four.

One stepper serves both forms, in two heights: minus, the number with pt, plus, and a round Reset that comes when the value is another than the first. The number can be typed in both, as Emaki's can now.

Tried on paper and dropped: a Size page in every product (a page of two rows, one press further away for the commonest change), and five steppers beside names in Emaki (the terminal, the composer and the conversation belong to no one group).

### Which font sets a character

The owner's rule of December 31, 2026. A character's font follows from the character alone, whatever stands beside it:

| Character | Its font |
|---|---|
| Letters (Latin, Greek, Cyrillic) | English |
| Han, kana, Hangul, Bopomofo | CJK |
| Full-width signs and digits: ，。！？：；（）「」《》、％０ | CJK, always |
| Half-width signs: , . ! ? : ; ( ) % $ + / | English, always |
| Digits, 0 to 9 | **the one chosen under Numbers**, in every text, one in English alone too |
| Signs with one code for both widths: “ ” ‘ ’ — … · | English, always |
| Every other sign (° × € № → ★) | English, and the CJK font where that one lacks it, as today |
| Emoji, a keycap's digit too | the system's, never cut |
| A space | with what stands before it |

**Numbers.**

- English font is the first choice, which is what Sekai, Emaki and Onyx draw today. What Toki has kept (`marks`) goes on as the choice for digits.
- A number's half-width signs stay in the English font by the rule: in 10:30, 3.14 and 50% the colon, the point and the percent sign do not follow the digits. In Toki they do now, as the curly quotes and dashes do, so with the CJK font chosen its times and those signs change a little.

**Where it holds.** For words, and not for code and anything else in the monospace font, math, a link's address, a terminal, the window's own words, or a Word, Excel or PowerPoint file, which names its own faces. It is a way of looking and is never written into a file.

**An update changes no document** in Sekai, Emaki and Onyx, as Numbers begins on the English font and the signs are drawn by it today.

**The cutting.** The toolkit takes a font and its fallbacks, and asks the next font only for a character the first one lacks. An English face has every digit, so it always wins and the choice cannot be said in fallbacks. The text is cut into stretches before it is shaped, each with its font: 今天 | 2026 | 年.

| | How a text gets its CJK face today | What is to be made |
|---|---|---|
| Toki | cut into stretches (`stretches`, `split_with_links`) | its cutting, with the rule above, becomes the crate's |
| Onyx | cut into stretches (`split_cjk`), CJK and the rest | the crate's cutting in its place |
| Sekai | the fallbacks of the font | the cutting, in `file-view`'s layout (`live/layout.rs`) and the fields |
| Emaki | the fallbacks of the font | the same, and in the conversation, while a reply is still coming too |

- The toolkit's fields take a cutting already (`set_split_runs`), and a field with one gives up shaping only the part in sight, so a long file is timed before and after.
- With Numbers on the English font Sekai and Emaki cut nothing, and their fallbacks go on as today. The one case apart is a Custom English font with full-width signs of its own (a Chinese face), where the cutting gives those to the CJK font.
- A place that lays a text out in two ways (as written and as read, on the screen and in a PDF) cuts it the same in both, or its lines break in other places.

### The folder

`~/.alkaline/fonts/<key>/<version>/`, where the version is the first twelve letters of the pack's SHA-256, as the formatters are kept (`~/.alkaline/formatters/<key>/<version>/`).

- **A version, because the products are not released together.** One built with another pack of the same face reads its own and leaves the other's. It is no idle case: Onyx's Geist Mono and Maple Mono on the Mac this was read on have six files, and Emaki's and Sekai's seven.
- **Two products may fetch one face at once.** Each writes to a name of its own (the process's number in it) and renames it into place; if the folder is there by then, it takes that one. The `remove_dir_all` before the rename in today's `faces.rs` goes, since another product may be reading that folder.
- **No product deletes a face from the shared folder.** Another may be set in it.
- **A product already open sees what another fetched.** It listens to the folder and never asks on a timer. A press on a tile looks in the folder before it downloads.
- **What is there is taken over at the first launch.** Before any face is read, a product goes through its own `fonts/`: a folder whose files have the sums of the pack it was built with is moved to the shared one, or deleted where the shared one has it. Files that are not ours (Emaki's folder may hold some at its top) stay where they are. Each product touches its own folder alone, so one that is not updated yet goes on as before.
- `packs.rs` has only the pack's sum now, and needs each file's too for this: `font-packs.R` writes them from `fonts.json`.
- **A copy with its own `<APP>_HOME` keeps its fonts there** (`shelf` in `file-core` does it), so a test never touches the shared folder. The four `<APP>_FONTS` variables become one.
- On an iPhone and an iPad the folder is in Onyx's own container, out of the device's backups, as now.
- On Windows a file being read cannot be moved, which is why the taking over comes before the faces are read.

## Order

1. The cut letter, where a product goes out before the rest is ready.
2. The crate in the template, with the folder, the page, the sizes, the cutting and the tests, and the starter using it. Then the cutting in `file-view`, which Sekai and Emaki both take.
3. Sekai, which is nearest to the page. Then Emaki (the Size page, the weights), Toki (two groups), and Onyx last (narrow, a finger, iOS).
4. `docs/fonts.md` (In a product), `docs/design.md` (The type, The settings), `docs/components.md` and `docs/structure.md` say what is then so, and this file goes.

## It is done when

- The four pages, taken at 860 by 600 in the same language, appearance and accent, with the same faces chosen and here, are the same picture wherever they have the same parts: compared by a script, no pixel different.
- The page does not scroll at that size in Sekai and Emaki, with the Office row, in English, German and Chinese.
- No sample is cut, in every product, and on an iPhone.
- A face fetched in one product is there in the three others without a download, with the other open and with it shut. The same for Office's faces between Sekai and Emaki.
- Two products fetching all the faces at once end with whole folders.
- An update from today's version keeps every face chosen, downloads nothing, and leaves the disk with one copy.
- One text with both scripts, digits, full-width and half-width signs, curly quotes and a link is cut the same in all four, with Numbers on either font, and a long file and a long conversation scroll as fast as before.
- Nothing goes to the App Store without the person's word.
