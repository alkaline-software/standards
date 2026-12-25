# To do

What the studio shares and not every product has moved to yet. Each is done in a product by the steps at the end of its document; a product that has moved needs nothing here.

## The order, agreed on December 25, 2026

1. **Faults and small things**: pictures drawn small in the file browser's list and columns, links in Office's files, a marked PDF's words, the notices in every product.
2. **gpui 0.3.0 and the toolkit 1.1.0** (gpui is a repository of its own since December 9, 2026, `zed-industries/gpui`; the toolkit is `longbridge/gpui-kit`, and pins gpui 0.3.0): in the template first, then Sekai and Emaki. Each of our changes in `vendor/gpui` and `vendor/gpui-component` is looked at: gone where upstream has it, brought over where it has not. Tests, pictures of every page, memory, processor and frame times are compared before and after.
3. **Export, print and marks on a PDF** in the file crates (below), and **the copilot**, in Sekai and Emaki.
4. **Onyx on a Mac**, its editor on the file crates.
5. **Toki, Kotoba, Mado, Tabflip.**
6. **Onyx on an iPhone and an iPad**, once the Mac's is done and looked at. Nothing goes to the App Store without the person's word.

Each step is committed and pushed on the product's branch as it is done.

## Who has done what

| | Sekai | Emaki | Onyx | Kotoba | Mado | Tabflip | Toki |
|---|---|---|---|---|---|---|---|
| Fonts | done | done |  | none | none | none | done |
| Grammars and editing | done | done |  | none | none | none | none |
| You | done | done |  | none | none | none | done |
| Motion with no blink | done | done |  |  |  |  |  |
| Where a line breaks | done | done |  |  |  |  |  |
| The file browser | done | done |  |  | none | none |  |
| Closed windows | done | done | done |  | done |  | done |
| The settings' title row | done | done |  |  |  |  |  |
| Under another app's panel | done | done |  |  |  |  |  |
| Where words are written | done | done |  |  | none |  |  |
| The wheel's router | done | done |  |  |  |  |  |
| Settings that outlive an update | done | done |  |  |  |  |  |
| Showing files | done | done |  | none | none | none | none |
| The cursors | done |  |  | none | none | none | none |
| gpui 0.3.0 | done |  |  |  |  |  |  |
| No box in a box | done |  |  |  |  |  |  |
| Export and print |  |  |  | none | none | none | none |
| Marks on a PDF |  |  |  | none | none | none | none |
| The copilot |  |  | none | none | none | none | none |
| The icons | done | done |  |  |  |  |  |
| At rest | done | done |  |  |  |  |  |
| Notices in the app | done | done | done |  | done |  | done |
| What anyone expects |  |  |  |  |  |  |  |
| The README's picture | done | done | done |  | done | done | done |

`done` is moved to, `none` is not wanted there, and an empty one is still to do. What each asks for is under Products, by the same name.

- **A session begins with its product's column** and does what is empty in it. What is `done` is not looked at again.
- **It writes its own cell the moment the thing is done**, its tests passing and the window looked at, in the same session: `done`, or `none` where the person says the product is not to have it. It writes in no other product's column. A thing done in part stays empty, and its paragraph says what is left.
- **A cell is filled from the product's code**, never from what a session remembers.
- **A product whose column has no empty cell is finished** and gets a line here with the date. When all seven have one, this file goes.
- **A thing added here later is a new row**, empty for every product that has not got it, a finished one too, whose line goes until it is done.

Finished:

- Sekai, December 24, 2026.
- Emaki's column was full on that day too, before the notices were added.

## Products

- **Fonts.** Every product fetches its faces from this repository's packs and carries only its first window's face and the wordmark's (`docs/fonts.md`, Moving a product that has its fonts another way).
- **Grammars and editing.** Every product that shows code colors it with the packs here, fetching a language it does not carry the first time a file of it opens, and edits it with what the packs carry: indentation, pairs, comments and format on save, with a formatter it lacks fetched from its entry (`docs/grammars.md`, Moving a product to them, and Editing, Moving a product to it). Sekai and Emaki have moved.
- **You.** Every product that shows the person keeps their name and picture in `~/.alkaline/you/` through `you.rs`, taking what it kept of its own once (`docs/you.md`, Moving a product to it). Sekai and Emaki have moved. The template's own window still draws the app's icon in the picture's place and has no group You in its settings: it is to draw `you::read()` at its sidebar's foot and rail, and to have the Picture and Name rows.
- **Motion with no blink.** Every product's hovers and presses fade, and a motion turned round part way goes on from where it is seen, held by the test that reads its sources (`docs/design.md`, Motion, Moving a product to it). Sekai, Emaki and the template have moved. The other five still draw hovers with gpui's `hover` style, and their `presence` plays a fold's way back from its start; on December 22, 2026 the hovers were 93 places in Onyx, 22 in Kotoba, 14 in Tabflip, 13 in Mado and 2 in Toki. Submenus and what a segmented control changes came later (step 7, December 23): no product but Sekai and Emaki has been looked at for them.

- **Where a line breaks.** gpui breaks a word that begins right at a row's end after its first letter, leaving a row of one letter, and lets a word too long for the row it is moved to run past the edge. Both are mended in `template/vendor/gpui`, with tests (its `UPSTREAM.md`, 7; `docs/structure.md`, Rules). Sekai, Emaki and the template have moved. Kotoba, Mado, Tabflip and Toki build gpui as it comes. Each takes the template's folder, its `[patch]` and its pin. Onyx is on a gpui of November 2026, whose wrapper was written anew: try the two cases there before anything is changed. Found since, in the same folder and wanted by the same products: Chinese in a line set in a code face was measured at half its room and ran past the edge (`UPSTREAM.md`, 2), words of Greek, Hebrew, Arabic and Indic scripts were broken in their middle (13), words written from right to left had their rows upside down (15), and a scripted run's own clipboard (12).
- **The file browser.** Every product that asks for files or folders asks in the studio's panel, one crate in all of them (`docs/components.md`, Moving a product to it). Sekai has moved, and Emaki, whose panel it was made from, with its computers through `computers` and `remote`; Onyx, whose panel is an older one, takes it with neither. It rests on the icons, so a product moves to those first.

- **Closed windows.** A product on a gpui before zed `0eda7703` never frees a closed window: its view, its Metal layer and its drawing surfaces stay, 24 MB an opening of the settings where it was measured (`docs/structure.md`, One copy of gpui). Sekai, Emaki, the template, Mado, Onyx and Toki are past it. Kotoba and Tabflip are to move their pin, and with it their copy of gpui to `template/vendor/gpui`.
- **The settings' title row.** The title and what stands beside it wrap where a language leaves no room for both (`docs/design.md`, Rules, Every language), and `scripts/languages.R` shoots a section in every language. Sekai, Emaki and the template have moved. Onyx, Kotoba, Mado, Tabflip and Toki have the row at one height: each takes the row from the template's `settings.rs` and the script, and every section is looked at in every language.
- **Under another app's panel.** `sys::hover_only_in_sight` (`docs/design.md`, Rules, Only what is on top answers the pointer) and the font a character is drawn from where a Mac has two versions of one (`template/vendor/gpui/UPSTREAM.md`, 11) were found in Emaki, which has both. Sekai and the template have them. The other five take the first from the template's `sys.rs`, with its line in `main.rs`, and the second with the template's `vendor/gpui`.
- **Where words are written.** An empty line as tall as one with words, the caret as tall as the letters, no marks on what is being composed, a list drawn with the numbers it is written with and a number typed let be, and a file that is not there said in a dialog that takes it off the list (`docs/design.md`, Where words are written). A product that takes the file crates has all but the dialog from them. Onyx's empty line is right and its list is counted anew too.
- **The wheel's router.** What goes sideways inside a page (a wide table, a wide formula) is told of as it is painted, whose a gesture is waits for its first four points, and nothing scrolls under a menu (`docs/design.md`, Scrollers; the template's `scroll.rs`, one file with `file-view`'s, and the toolkit's `scroll/side.rs`). Sekai, Emaki and the template have it. Onyx and Toki have older routers of their own, and Onyx's knows sideways places already; each takes the template's with the toolkit.
- **Settings that outlive an update.** A value of `config.json` or `ui.json` that a version cannot read is left at its default by itself (`paths::read_as` in the template's core, with its test; `docs/structure.md`). Sekai, Emaki and the template have it. The others read the file whole or not at all, so one value of another shape puts back every choice a person made: `from_value(v).ok()` in their `config.rs` and `ui_state.rs`.
- **Showing files.** What shows a file and lets it be written in is one pair of crates (`docs/components.md`, Showing files, Moving a product to it), with the three engines of Office's files, the PDF reader, the rendered editor and the grid as Sekai has them. Sekai has moved; it is where a doubt is settled. Emaki has moved too, its files panel the host of the same viewer, with the `BASIC` tools; pictures, video and sound it shows itself, and its `gpui_apple` stays its own. **Onyx** comes after Emaki (the person's word, December 24, 2026): its note editor, its source pane and its frames in a note give way to the same crates, so what it shows and writes is them or a part of them. Before that is begun: what its editor has and `file_view::live` has not is brought into the crates (`[[wikilinks]]`, a file and a card in a frame, the reading page's measures, touch, the pull past an end), and the crates are to build for iOS, where the engines, the web view, the system's checker and `Command` each want an answer. The other products show no files.
- **At rest.** A window nobody touches takes nothing, and what moves in it by itself is painted alone (`docs/design.md`, Frames). A product takes the template's `vendor/gpui` whole and its `ambient.rs`, puts what it draws by the clock in a `live`, and makes its long lists with `scroll::rows_in_sight`; then every page is opened in a debug build with five thousand of what it lists, and no `gpui: waste` line is left on its standard error. Emaki, Sekai and the template have it: with an agent at work Emaki went from 13% of a core to 6% in a debug build, and from 81% to 7% with a commit of 4,920 files open, and at rest its main thread no longer wakes at every refresh. Sekai has it too: its first page went from 0.6% of a core to none, a Word document with the caret in it from 1.6%. The carets of `file-view` and of the toolkit's fields come with the crates: Word's, a slide's, a cell's, the raw editor's and every field's blink with no draw. Then the whole window is looked at, since a window that draws nothing by itself shows every change that forgot to ask (`docs/design.md`, Frames, What changes says so; `template/docs/probing.md`, What a press leaves undrawn): each of a product's windows says `widgets::drawing` at its root, and a product with `widgets.rs` of its own takes the template's `hover_layer`, `strength` and `drawing`. What lies over the window goes in a `gpui::leaving`. Sekai has the tooltip fault only where a button is in a plain box, and gets its mend with the toolkit; its Navigation stays beside the file, which is the default (`Host::navigation`), and it answers one more of the viewer's asks (`ViewerEvent::Navigation`, never sent to it).
- **Notices in the app.** What a product is made with is named in it, with every license (`docs/structure.md`, Rules, What the app is made with; `docs/design.md`, About has the notices). Kotoba and Tabflip have all of it but a gpui pin past `ce48461`, whose `zlog`, `ztracing` and `ztracing_macro` are under the GPL: with gpui 0.3.0 they are gone, and `Rscript scripts/licenses.R` is run again there, as in every product whose gpui moves.
- **What anyone expects.** A calendar file opened Toki and nothing happened, and the person asked on December 25, 2026 that every product be looked through for what a person takes for granted and does not find. Read in the sources that day, to be mended with each product's turn, a line going as it is done:
  - **All seven**: Help, About and Check for Updates in the menus, and Edit and Window where they are missing (Toki, Mado, Kotoba, Tabflip); a setting that could not be written says so (Mado, Tabflip, Toki); a link or a file no app takes says so (Toki, Emaki, the viewer); updates looked for every day while the app runs, and one found remembered (Mado, Onyx, Sekai; Toki's `check_updates_daily` is the model).
  - **An app with no window open** has its commands still: New, Open and Settings (Sekai, Onyx, Emaki).
  - **Tabflip**: ⌘Tab given back to the system when Accessibility is taken away while it runs (first of all: the Mac has none otherwise); apps with no window in the list; ⌘Q, ⌘H, ⌘W and ⌘M on the chosen one; apps to leave out; a waiting update in the menu.
  - **Onyx**: a `.md` file from the Finder or on the Dock icon, which it says it opens and drops; what the menu bar note could not write, read, rename or put away, said; the window kept where its last save failed; files dropped with no vault open.
  - **Toki**: an event carried to another day or time and pulled longer; a repeat with an end, an interval and weekdays; an event out as `.ics`, duplicated, pasted; print; go to a date; week numbers; an invitation answered, as far as the system lets an app.
  - **Emaki**: the person told when an agent is done or asks, with another app in front; a project's folder from the Finder and on the Dock icon; a conversation exported; the unsaved files asked about at ⌘Q from Settings; what failed on a remote computer, said.
  - **Sekai**: go to a line; a file's encoding and line endings shown and changed; Open Recent; a switch for wrapping; Close Others saying what it left; a word where a file given to it cannot be shown.
  - **Kotoba**: what was said with nowhere to write it kept and told; copy the last one from the menu; why a dictation failed, where the person is; one dictation deleted, and a search.
  - **Mado**: a sign where a window cannot be moved; the ignored apps listed in the settings; a waiting update in the menu.
- **The README's picture.** Every README opens with the product's moving picture (`docs/design.md`, The README's picture), and `release-check.sh` holds a release to it. Kotoba has none yet.
- **The cursors.** The studio's own, a crate apart from the icons (`docs/components.md`, The cursors; `docs/design.md`, Cursors). The person chose them for the products a document is written in: Sekai, Emaki and Onyx. Sekai and the template have them; the other four keep the system's.
- **Export and print.** A file is given out in another form, and printed, from the viewer (`file-view`), as Onyx does it now with a note: its sheet, its formats, its preview. What each kind offers is decided once, in the crate. Onyx's own export gives way to it.
- **Marks on a PDF.** Words highlighted, underlined and struck, a note, words typed on a page, a line drawn by hand and shapes, written into the file as every reader knows them, as Preview does.
- **The copilot.** What comes next, in gray after the caret, from a model of the person's own subscription through its command line kept running (0.8 to 1.4 s with Haiku and Sonnet, December 25, 2026). Tab takes it, ⌘→ a word of it, Escape puts it away, and Return is a new line. Off until it is turned on. Code, markdown, Quarto, LaTeX, Typst and plain text. Nothing is asked while an input method is composing, and nothing of a `.env` or a key's file is sent. A crate of its own, taken from what Emaki has to reach an agent, which Emaki's summaries and explanations then use too.
- **The icons.** Every product wears the studio's icons, one crate in all of them, in place of Tabler's and Catppuccin's (`docs/components.md`, The icons, Moving a product to them; `docs/design.md`, Icons in the window). Sekai, Emaki and the template have moved. The set has every name the others use in common; these are each product's own, to be redrawn in its hand from tables in the product, or kept where they are someone's mark:
  - **All five**: the template's three tests of icons in `assets.rs` find what stands still among the moving and what has two icons; a row of tools is still, all of it (`docs/design.md`, All of a group, or none of it).
  - **All five**: the signs on keys' caps (`key_sign`, `KEY_SIGNS` and `key_pieces` in the template's `widgets.rs`): ← → ⌫ ⌦ were characters of the font, and a tooltip in Chinese or Japanese kept its wide brackets round the caps.
  - **Onyx**: `home/`, `convert/`, `crystal`, the Emaki and menu bar marks, `menu-bar` are its own; `lang/` and `file-type-*` go, for `files/`.
  - **Toki**: `weather/`, drawn in parts that are colored apart. With no file shown, `default-features = false`.
  - **Mado**: `actions/`, the shapes of its windows, and `pointer-halo`. With no file shown, `default-features = false`.
  - **Kotoba**: `makers/` are marks and stay. With no file shown, `default-features = false`.
  - **Tabflip**: none. With no file shown, `default-features = false`.
