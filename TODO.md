# To do

What the studio shares and which product has it: `records/todo.csv`, a row for each thing in each product (`docs/docs.md`, Records).

```
Rscript scripts/records.R todo                 what is still to do, and what waits for a person's hand
Rscript scripts/records.R todo onyx            everything of one product
Rscript scripts/records.R todo "The cursors"   one thing in every product
```

| Status | What it says |
|---|---|
| `done` | the product has it, its tests passing and the window looked at |
| `todo` | it is still to move |
| `hand` | it is made, and only a person can try it: a microphone, a trackpad, a second account |
| `none` | it is not wanted there, or cannot be made, and the note says why |

## Rules

- **A session that moves a product asks for its rows first** and does what is `todo`. What is `done` is not looked at again.
- **It writes its own row the moment the thing is done** (`--take <row>`), in the same session, and no other product's. A thing done in part stays `todo`, and its note says what is left.
- **A row is filled from the product's code**, never from what a session remembers.
- **A thing added to the standards that the products do not all have** gets a row for each of the seven, `todo` where it is wanted, and a paragraph in its document headed Moving a product to it. The note names the document where the thing's name does not lead to it.
- **How a file is shown and written in is settled by Sekai** where the products differ; everything else a person sees, by Emaki.
- Nothing goes to the App Store without the person's word.

Everything the seven share was in all of them on December 29, 2026.
