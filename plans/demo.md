# The films of the products

Agreed on January 1, 2027. The repository `demo` makes the films that show the products, from scripts. Sekai's first two are made. This is what is left.

## Rows

In `records/todo.csv`, found with `Rscript scripts/records.R todo plans/demo.md`:

- Demo films: the owner's own voice
- Demo films: where they are shown
- Demo films: a probe's mark
- Demo films: a whole screen filmed
- Demo films: the desk as an app

## What was asked

1. A film first of Sekai, made by code, so it is made again when the product changes.
2. A repository of its own, a folder for each product and one for what they share.
3. The lines said by a model, by a model with the owner's voice, or by the owner, each line changed for another by itself.
4. A desk to do it at, a page on the Mac for now, and perhaps an app later.

## What is so now

- **The way it is made:** `demo/docs/making.md`. The installed product does the steps of a script (`<APP>_GO`) past the screen's edge and its window is filmed at 60 frames a second; HyperFrames draws the camera, the pointer, the captions and the cards over it.
- **Where things are:** `apps/<product>/films/<film>/` has each film's script (`script.csv`, a person's: what is seen and what is said), its shots (`film.json`) and its MP4, `apps/<product>/files/` the files the films open, and `engine/` everything they are made with, the desk too. `demo.R` is the one way in.
- **Sekai:** `sekai/tour`, 46 seconds, five kinds of file in one window, and `sekai/change-a-number`, 19 seconds, a number changed in a workbook.
- **The desk:** watches a film, changes the rows of its script, their order and who says them, marks the rows still to shoot, follows the script when it is written elsewhere, records one line or a reading of them all, lays music under it on a track of its own, and makes the MP4. In English and Chinese, and opened by double-clicking `Run.command` or with `alka demo`.

## What is to be made, in order

1. **The owner's voice.** The owner listens to both films, records the sample (Clone Voice) or reads the lines (Read All), and says what to change in the words and the pace.
2. **Where they are shown.** The MP4 is not in git. To be settled: YouTube, the products' sites, a release of `demo`, or the README beside its moving picture.
3. **Short films of Sekai** for posts, 10 to 15 seconds each, one thing a film, as `sekai/change-a-number` is: export, a PDF signed, a notebook run.
4. **Emaki and Onyx,** whose probes say their marks already. Emaki's film needs sessions made up for it, never a person's own.
5. **The mark in the other four.** Kotoba, Mado, Tabflip and Toki have no step `cursor=`, by which the recorder knows when a step happened. It is a few lines in each probe, as Sekai's `shell/probe.rs` has it, and goes with their next release.
6. **A whole screen filmed.** Those four work over other apps' windows and the menu bar, and the recorder films one window. They are filmed in a virtual machine with a clean desktop, its whole display, so nothing of a person's Mac is in the picture.
7. **The desk as an app,** once films of several products have been made at it and what it lacks is known.

## When it is done

Every product has a film its site and README can show, made again by one command after a release that changes what it shows.
