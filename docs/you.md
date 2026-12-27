# You

The person's name and picture, kept once for every app of the studio: `~/.alkaline/you/`, and in the template `you.rs` (core). A name or a picture set in one app is the one every app shows, at its sidebar's foot, its rail and its settings.

## Rules

- **There is one person.** No app keeps a name or a picture of its own: each reads and writes `~/.alkaline/you/` through `you.rs`, so two apps never show two people.
- **An app takes what it kept before, once.** At its first launch with `you.rs`, an app that had a name and a picture of its own hands them to `you::adopt`, which takes them while the person has neither, and the app forgets its own either way. The first app to move brings the person; the others find them there.
- **An app may show the name alone.** Sekai has the name in its greeting and on what a person says in a file, and no picture (the person's word, December 27, 2026); it leaves the one the others show where it is.
- **A change shows where the person looks next.** An app reads the person at launch and again when one of its windows comes to the front; a change made in another app is there then. Nothing watches the folder.
- **A picture is kept square, with a copy for each size it is drawn at** (`you::SIZES`, 28 and 40), twice the points across and scaled down with a filter that averages: handed a whole photograph, the GPU samples a few of its pixels for each one it draws, and the disc came out harsh. Each picture has a name of its own, so an image cache never answers with the one before; the files of the picture before go when a new one is kept.
- **Cutting a picture is off the window's thread.** A large photograph takes a moment to decode.
- **A signature is the person's as their name is**: one set for every app that shows a PDF, made in any and taken out in any (`signatures.rs` in `file-core`). The folder and its files are readable by the person alone (0700, 0600), and what is in them goes into the file signed and nowhere else: no log, no report, no request.
- **A test or a probe never touches the person's own.** A copy whose own folder is overridden (`<APP>_HOME`) keeps the person in `<root>/you`; `ALKALINE_YOU` names another folder outright.

## What is here

```
~/.alkaline/you/
  you.json         {"name": "...", "picture": "<file>"}: the name they gave, and the picture's file in this folder
  <stamp>.png      the picture, square, 512 a side at most
  <stamp>@28.png   a copy for each size it is drawn at
  <stamp>@40.png
  signatures/      the person's signatures, a file each, for signing a PDF
```

An empty name is none: an app shows the account's first name (the system's full name, its first word, capitalized). No picture, an app shows the name's first letter on its accent.

## In a product

| File | What it does |
|---|---|
| `<app>-core/src/you.rs` | `read`, `set_name`, `set_picture`, `adopt`, `folder`, `sized`, and `You::picture_at` for a size's file. Copied from the template unchanged: it names no product |
| the app | where it shows the person, the picture and the name at the sidebar's foot and the rail's, the picture opening the settings; a group You at the top of the settings' first section with Picture (the disc, Choose…, Remove) and Name (a field whose placeholder is the account's first name, kept as it is typed); the person read again when a window comes to the front |

### Moving a product to it

1. Copy `you.rs` from the template into its core, with `image` in the core's `Cargo.toml` (no default features; png, jpeg, gif, webp, tiff and bmp).
2. At launch, before the first window, hand what the product kept to `you::adopt(name, picture)`, then empty its own fields and remove its own picture's files. Run it with a home of its own (`<APP>_HOME`) to see the person taken once and not twice.
3. Draw the picture from `you::read().picture_at(size)` and the name from `you::read().name`, with the account's first name where it is empty. Write through `set_name` as the field changes and `set_picture` off the window's thread.
4. Read the person again when a window of the app comes to the front.
5. Try it with two apps open: a name typed in one is in the other when it comes to the front; a picture chosen in one replaces it in the other; Remove in one takes it from both.
