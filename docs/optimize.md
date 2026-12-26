# Optimization

How a product is kept fast and light: what a pass of optimization aims at, how one is done, the rules passes have left, and the log each product keeps so the next pass starts where the last one stopped. The frame rules (the window's clock, kept views, nothing slow while a frame is built) are in `docs/design.md`, Frames; measuring from a script is in `docs/structure.md`, Probing.

## Rules

- **A pass has three aims:** the best speed; the least use of the computer (CPU, memory, power, wakeups, disk, network, processes); and nothing the product does lost. The third is never traded for the other two. A change that saves time and changes what a person sees or can do is not made, and every pass ends by checking that it was not.
- **Measured before and after.** A stopwatch in a copy or a throwaway test, taken out when done, timing the real call the same way both times. The first guess is often wrong: a change that looked right saved nothing until it was timed. A measure is looked at while it runs, or its last picture is: a wheel turned the wrong way timed a page that never moved. The numbers go in the log.
- **Incremental, by a log.** Each product keeps `docs/optimize.md` with a log of its passes, each entry naming the commit it covers to. A pass reads the last entry and looks only at what changed since that commit, plus anything an entry left for later. A product with no log, or an empty one, gets a pass over everything. A pass that is not logged is lost to the next one, which then does it again.
- **A row's call runs once a row a frame.** What a list's row asks for while it is drawn is asked, in a list of 300 rows at 120 frames a second, 36,000 times a second. A lookup that costs two microseconds is then most of a frame. Count what a row asks, not only what the view asks once.
- **A lookup made at every frame is answered from memory.** A small file the window reads per row or per frame (a list of saved things, a record of what another machine said) is held in memory. The process's own writes go into the memory as they go to the disk, so nothing it writes is ever shown stale. The disk is looked at no more than every half second, for another process's write, so nothing waits long on that either. A read hands out a shared list (an `Arc`) and copies nothing; a lookup by id copies the one item, never the list.
- **A view that keeps one layout is asked for one width a frame.** A box given a width wider than its room and a percentage to cut it (`max_w_full`) has what is in it laid out twice, at the width asked and again at the width cut to; a view that keeps its last layout then loses it at every frame, and lays its whole content out twice at every blink of a caret. It shows only with a long document, and idle. The width is figured within the room where it is figured, and the percentage stays only as a guard. Count the widths a measure is asked for in a frame, not only how long it takes.
- **Made only when it is looked at.** What grows with what a person opens (a document's blocks, a line's rows, pages, their pictures) is made for the pane and a little round it. It is laid out whole once, each part's place is kept as a number, and the pictures of parts far off are let go. A toolkit's text view and its editor may each make the whole at every frame, which shows only in a long file: twenty thousand lines took a quarter of a second a frame, and one line of two megabytes had thirteen thousand rows shaped. What holds something of its own out of sight (a table's side scroll, a fold, the ends of a selection, a find's count) is kept outside the part.
- **What a key changes is drawn, and no more.** A page that is made into a picture is made from a list of what is on it. The list it was made from, laid beside the one it has now, says what differs and how far up and down that reaches: that band is drawn and put over the picture, and the rest is neither drawn nor handed to the GPU again. A page of Word drawn whole at every key was most of what the key cost, and cost two fifths more the day pages were shown larger. A test holds the patched picture to one drawn whole.
- **A picture is shown on the pixels it was drawn for.** One made for its size stands on whole pixels of the screen, at its own count of them, and a border goes over it: inside the border it is pressed a few pixels narrower, which softens every letter and shows a patch's edge.
- **A big file that is only read is mapped,** and every engine that wants its bytes shares the one map. System and Office faces run to seventy megabytes a file: read whole, and copied for each engine, they held 850 MB for one deck.
- **What a frame left behind is looked for.** A layout tree, a pool and a cache keep the room of their largest use. One frame of a long document held 150 MB for as long as the app ran.
- **What is written again and again costs what its largest part does.** A list of drafts written each second someone types is written whole, a table of 170 MB in it too: 170 MB a second to the disk, for one key in another file. A long one has a file of its own, written once for the same words, and rests after each writing by what it weighs (four megabytes a second at most, two minutes at the longest).
- **Many is tried before it is met.** What a person's own things decide the number of (files changed, commits, branches, sessions, rows) is opened with five thousand of them before the view is done: a commit of 4,920 files held Emaki's history at 190 ms a frame, and a question about discarding eight thousand compared every one with every other at each. What is done to each of many (a program started, a path looked for in a list) is done once for all of them, and paths handed to a program go to its input past a few hundred, since a command's arguments have a limit, on Windows a short one.
- **What is written already is not written again.** A state saved at every change of something near it says mostly what the file says. The words are compared with the file's before they go to the disk, which has to wait for them.
- **A caret is painted, and the window is not drawn for it.** One left blinking in a field, a page, a cell or a terminal had each window laid out and painted whole twice a second for as long as it stood there. The toolkit's fields, `file_view` and the template do it as a `live`; a product's own terminal or canvas does the same.
- **An optimization that quiets a window is followed by a look at everything in it.** What drew too much had also been drawing what others forgot to ask for (`docs/design.md`, Frames, What changes says so).
- **A folder shown is followed.** Where the system says what is written in it, neither git nor the disk is asked while nothing is; what the question itself writes is passed over, or each asks for the next. Emaki's files panel started some fifteen processes every two seconds beside a repository nobody touched (`watcher::Follow` in its core).
- **What goes with something that grows is read again only where it changed.** A file beside it is kept by its size and time, a table's rows by where they are, and a write touches what differs. A long session had all its side files read, and its thousands of rows in the search index put back, at each line added.
- **A question to the system is timed as it is met,** once in a turn of the run loop. Asked again at once, AppKit answers from what it keeps for the turn: which of a Mac's two hundred processes are apps (`NSRunningApplication.activationPolicy`) read 0.15 ms that way in Tabflip's log and cost 8 ms at each press. Off the main thread, with whatever else a press asks.
- **What the person's finger waits for runs at the person's priority.** gpui's `Priority::High` for the task, and `pthread_set_qos_class_self_np` in a thread of one's own, which starts at the default one, behind every build on the Mac.
- **What is moved off the main thread arrives late,** and what stood there at once is gone meanwhile: a list remembered from the last look has no row for what was opened since, and an answer may come to a page the person has left. Each is tried by a script, in that order.
- **One crate at one version.** `cargo tree -d` names what is linked twice: a second SVG engine, with its fonts and its shaper, was 1.9 MB of a product of 25.
- **A path is a name, not a look at the disk.** The function every path starts from runs many times a frame. Whatever it once did to the disk (a folder moved from an old name, a directory made) is done once a run, not at every call. What it asks of the system then (another copy running, a process to run) is asked only when the answer can change what it does: a new install with no old folder to move asks nothing.
- **A loop off the main thread costs on both ends.** A watch that polls another machine or a folder is timed by what one turn costs there and here, and how often it turns. A clock or a check that runs only while its section shows stops when it is hidden.

## A pass

1. Read the product's log: the last entry's commit, and what it left for later. With no log, the pass covers everything.
2. List what is new since that commit (`git log`, `git diff`): the files, and the parts of the window they draw.
3. Find the hot paths in it. What `render` and each row call: a disk read, a system call, a lock, a copy of a list, a parse. Clocks and timers: does anything wake while nothing moves. The main thread: does it wait. Loops off it: how often they turn, and what each turn costs. What grows with use: memory, a list drawn whole, files kept.
4. Time each suspect as it is now.
5. Fix the cause, in the place every caller goes through, not in each caller.
6. Time it again, the same way.
7. Check that nothing is lost: the tests, and a probe copy of each part changed, in each state it has.
8. Write the log entry.

## The log

Newest first, in the product's `docs/optimize.md` under `## Log`. An entry is:

- the version and the date;
- the commits it covers, as `<last entry's commit or tag>..` the commit that adds the entry;
- what was looked at, by file and by part of the window;
- what was found and done, with the numbers before and after in a table;
- what was looked at and left as it is, with why, so the next pass does not look again;
- what was left for later, or "nothing".

A product that had passes before it kept a log starts it with one entry, "Before the log", naming the version those passes covered to; the first logged pass starts there.
