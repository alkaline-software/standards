# To do

What is still to be done, in every product and here: `records/todo.csv`, a row for each thing in each product (`docs/docs.md`, Records). It is where work goes on from: what is made and waits for a release, what was left unfinished, what was thought of or agreed in a conversation, what waits for the owner's answer, and which product has what the studio shares.

```
Rscript scripts/records.R todo                 everything open, by what it waits for
Rscript scripts/records.R todo onyx            everything of one product
Rscript scripts/records.R todo "The cursors"   one thing in every product
Rscript scripts/records.R todo --add item="…" product=onyx status=plan note="…"
Rscript scripts/records.R todo --take <row>    it is done; with status=release, made and waiting
Rscript scripts/records.R todo --shipped onyx  after a release: what waited for it is done
Rscript scripts/plans.R                        the plans too long for a row, and how their rows stand
```

| Status | What it says |
|---|---|
| `done` | the product has it, its tests passing and the window looked at |
| `release` | it is made and on `main`, and people have it with the next release |
| `todo` | it is still to move, or was begun and is not finished |
| `plan` | it was thought of or agreed, and nobody has begun |
| `ask` | it waits for the owner's answer; the note says what is so until then |
| `hand` | it is made, and only a person can try it: a microphone, a trackpad, a second account |
| `none` | it is not wanted there, or cannot be made, and the note says why |

## Plans

A row holds 400 letters. What needs more (a design, what was found in the code, the choices and why, how it is known to be done) is a plan, `plans/<name>.md`, and the row leads to it.

1. **Write the plan** from the code as it stands: what was asked, what is so now, what is to be made, in what order, when it is done, and what is still to be answered. `plans/fonts.md` is one to go by.
2. **Give it its rows**, one for each product and piece, `plan` as their status. Each note begins with the plan's path and says in a sentence what is that product's own.
3. **Name the rows' items in the plan**, a list under `## Rows`. So the row leads to the plan and the plan to its rows; `Rscript scripts/records.R todo plans/<name>.md` lists them.
4. **`Rscript scripts/plans.R --check`** stops where one does not lead to the other. Run it after a change to either.
5. **Before work on a row whose note names a plan, read the plan whole.** What changes on the way is changed in it.
6. **When its last row is done the plan goes.** What stays true is moved to the documents first.

## Rules

- **A session begins with what is open and leaves it true.** What a conversation agrees on, puts off or thinks of, and does not do in the same session, gets its row before the session ends, so nothing is kept in a chat alone. A thing done in the session it came up in needs none.
- **A release empties its `release` rows.** They are read as its changelog is written, and `--shipped` marks them done once it is out.
- **The list is public,** as the repository is: no name of a person, no private file, no credential.
- **A session that moves a product asks for its rows first** and does what is `todo`. What is `done` is not looked at again.
- **It writes its own row the moment the thing is done** (`--take <row>`), in the same session, and no other product's. A thing done in part stays `todo`, and its note says what is left.
- **A row is filled from the product's code**, never from what a session remembers.
- **A thing added to the standards that the products do not all have** gets a row for each of the seven, `todo` where it is wanted, and a paragraph in its document headed Moving a product to it. The note names the document where the thing's name does not lead to it.
- **How a file is shown and written in is settled by Sekai** where the products differ; everything else a person sees, by Emaki.
- Nothing goes to the App Store without the person's word.

