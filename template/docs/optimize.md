# Optimization

About keeping Starter fast and light: the three aims of a pass, how one is done, and the record that makes each pass start where the last one stopped: `records/optimize.csv`, read and written with `scripts/records.R` (the standards' `docs/optimize.md`, The record).

## Rules

- **A pass has three aims:** the best speed; the least use of the computer (CPU, memory, power, wakeups, disk, network, processes); and nothing the app does lost. The third is never traded for the other two.
- **Measured before and after,** with a stopwatch in a copy or a throwaway test, taken out when done (`docs/probing.md`, Measuring). The numbers go in the record.
- **Incremental.** A pass asks the record for the last one and looks only at what changed since its commit, plus what is `left`. With no row, the pass covers everything.
- **A row's call runs once a row a frame,** and a lookup made at every frame is answered from memory: the app's own writes go into the memory as they go to the disk, and the disk is looked at no more than every half second for another process's write.
- **Made only when it is looked at.** What grows with a file (blocks, rows, pages, their pictures) is made for the pane and a little round it, its places kept as numbers. A new view of a long thing is opened with a long sample before it is done.
- **A window at rest does nothing.** What moves by itself is a `live` on the window's clock (`ambient.rs`), and a list whose length the person's things decide builds the rows in sight (`scroll::rows_in_sight`). A debug build says where either is not so (`gpui: waste: …`, on the standard error): look for the line in every probe's.
- **Many is tried before it is met:** five thousand of whatever the list holds, before the view is done.
- **What a key changes is drawn, and no more.** A page made into a picture keeps the list it was drawn from, and the next list beside it says which rows are to be drawn.
- **A big file that is only read is mapped,** and what holds its bytes shares them.
- **What is written again and again is written apart where it is long:** once for the same words, and with a rest after it by what it weighs.
- **A path is a name, not a look at the disk.** Whatever the path's root once did to the disk is done once a run.

## A pass

1. `Rscript scripts/records.R optimize`: the last pass's commit and what is left. With none, take everything.
2. List what is new since its commit.
3. Find the hot paths: what `render` and each row call, clocks that wake with nothing to move, waits on the main thread, loops and what each turn costs, what grows with use.
4. Time each suspect.
5. Fix the cause where every caller goes through.
6. Time it again.
7. Check nothing is lost: `cargo test -p starter-core -p starter-app -p file-browser -p icons -p cursors`, and a probe copy of each part changed.
8. Write the rows (`Rscript scripts/records.R optimize --add …`), and what was learned as a rule above.
