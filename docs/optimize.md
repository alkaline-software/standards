# Optimization

How a product is kept fast and light: what a pass of optimization aims at, how one is done, the rules passes have left, and the record each product keeps so the next pass starts where the last one stopped. The frame rules (the window's clock, kept views, nothing slow while a frame is built) are in `docs/design.md`, Frames; measuring from a script is in `docs/structure.md`, Probing.

## Rules

- **A pass has three aims:** the best speed; the least use of the computer (CPU, memory, power, wakeups, disk, network, processes); and nothing the product does lost. The third is never traded for the other two. A change that saves time and changes what a person sees or can do is not made, and every pass ends by checking that it was not.
- **Measured before and after.** A stopwatch in a copy or a throwaway test, taken out when done, timing the real call the same way both times. The first guess is often wrong: a change that looked right saved nothing until it was timed. Two builds are run turn about, two or three times each, and on a busy computer their ratio is what to read. `ps` counts hundredths of a second, so 0.05% of a core over twenty seconds is one of them. A measure is looked at while it runs, or its last picture is: a wheel turned the wrong way timed a page that never moved. The numbers go in the record.
- **Incremental, by a record.** Each product keeps `records/optimize.csv`, whose rows name the commit a pass covered to. A pass asks it for the last one (`Rscript scripts/records.R optimize`) and looks only at what changed since that commit, plus what is `left`. A product with no record, or an empty one, gets a pass over everything. A pass that is not recorded is lost to the next one, which then does it again.
- **A row's call runs once a row a frame.** What a list's row asks for while it is drawn is asked, in a list of 300 rows at 120 frames a second, 36,000 times a second. A lookup that costs two microseconds is then most of a frame. Count what a row asks, not only what the view asks once.
- **A lookup made at every frame is answered from memory.** A small file the window reads per row or per frame (a list of saved things, a record of what another machine said) is held in memory. The process's own writes go into the memory as they go to the disk, so nothing it writes is ever shown stale. The disk is looked at no more than every half second, for another process's write, so nothing waits long on that either. A read hands out a shared list (an `Arc`) and copies nothing; a lookup by id copies the one item, never the list.
- **A view that keeps one layout is asked for one width a frame.** A box given a width wider than its room and a percentage to cut it (`max_w_full`) has what is in it laid out twice, at the width asked and again at the width cut to; a view that keeps its last layout then loses it at every frame, and lays its whole content out twice at every blink of a caret. It shows only with a long document, and idle. The width is figured within the room where it is figured, and the percentage stays only as a guard. Count the widths a measure is asked for in a frame, not only how long it takes.
- **Made only when it is looked at.** What grows with what a person opens (a document's blocks, a line's rows, pages, their pictures) is made for the pane and a little round it. It is laid out whole once, each part's place is kept as a number, and the pictures of parts far off are let go. A toolkit's text view and its editor may each make the whole at every frame, which shows only in a long file: twenty thousand lines took a quarter of a second a frame, and one line of two megabytes had thirteen thousand rows shaped. What holds something of its own out of sight (a table's side scroll, a fold, the ends of a selection, a find's count) is kept outside the part.
- **One marked among many costs one.** A ring round a thing just saved, a row lit for what is showing: the one is looked for only while there is one, and by its id. Toki asked each of a day's thousands of events its name at every frame, for a ring that stood two seconds.
- **What is only counted is counted once.** A number at a list's foot, and the list under it while it is shut, are kept until what they are of changes.
- **A page that turns after a write leaves the reading to the write,** or the same days are read twice.
- **A slow motion is painted as often as it changes.** The wave of a ten-minute recording moves a point a second, and has a clock of its own beside the window's.
- **An app asked by accessibility has a limit on every element.** The limit is the element's it is set on: what that element hands out has the system's own, a second and a half, and an app that stopped answering held a paste up for as long.
- **A measure that touches the disk refuses to run without a scratch home.** What prunes and sweeps would otherwise run on the person's own things.
- **Several apps are asked at once.** Asked one after another they cost the sum of what each needs; a thread each, they cost what the slowest does. Mado's tiling of eight apps went from 273 ms to 35.
- **Nothing more is sent to an app that has not answered.** A question that timed out is answered all the same once the app wakes, and what was sent after it too.
- **What a sort goes by is looked up once a row** (`sort_by_cached_key`): a comparison that looks things up does it again at every comparing.
- **One pass over the matches and what they are in.** A letter looked for in a long block of code is thousands of matches over thousands of runs: gone over once a match, it held Emaki's window for a second and a half.
- **Only the few that can say yes are asked.** Which of five thousand sessions is at work was asked of all of them, four times a frame.
- **The first ask of a thing is timed by itself.** The first pause in typing read the spelling's dictionary, a fifth of a second, once a run, and no average showed it.
- **What begins open now is timed open.** A fold, a tab or a card that began shut hid what its insides cost. When a design opens it from the start, its insides are made for what is in sight, by a row's own asking, before the design is done. Onyx's assets began open, and every picture of the vault was read for the fourteen that showed: four seconds of the processor for 600 small ones, and far more for photographs.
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
- **A question to the system is timed as it is met,** once in a turn of the run loop. Asked again at once, AppKit answers from what it keeps for the turn: which of a Mac's two hundred processes are apps (`NSRunningApplication.activationPolicy`) read 0.15 ms that way in Tabflip's record and cost 8 ms at each press. Off the main thread, with whatever else a press asks.
- **What the person's finger waits for runs at the person's priority.** gpui's `Priority::High` for the task, and `pthread_set_qos_class_self_np` in a thread of one's own, which starts at the default one, behind every build on the Mac.
- **What is moved off the main thread arrives late,** and what stood there at once is gone meanwhile: a list remembered from the last look has no row for what was opened since, and an answer may come to a page the person has left. Each is tried by a script, in that order.
- **What is said of a choice is worked out when the choice is another.** A count of the words chosen, a sum of cells, a language at the caret stands in a bar that every frame draws. Each is kept with what it was worked out from; one that takes longer than a frame can spare waits until the choice stands still, or a drag works it out at every move. With all of a 300-page document chosen, the count alone was 7 ms of each frame.
- **Another's code is given a piece at a time.** What a library does with a text may grow with the square of it, which no short test shows. A text is given to a checker, a parser or a highlighter in pieces with an end, and where a piece ends goes by its words and not by how far it is from the top, so that a key changes one piece. A log with no empty line in it was one paragraph of 770 KB, and kept a core busy for minutes.
- **A menu is made when it is asked for.** What a button drops is made at the press, from ids the button holds: a narrow row has six buttons with a list each, and made at every draw they were all thrown away.
- **One crate at one version.** `cargo tree -d` names what is linked twice: a second SVG engine, with its fonts and its shaper, was 1.9 MB of a product of 25.
- **A path is a name, not a look at the disk.** The function every path starts from runs many times a frame. Whatever it once did to the disk (a folder moved from an old name, a directory made) is done once a run, not at every call. What it asks of the system then (another copy running, a process to run) is asked only when the answer can change what it does: a new install with no old folder to move asks nothing.
- **A loop off the main thread costs on both ends.** A watch that polls another machine or a folder is timed by what one turn costs there and here, and how often it turns. A clock or a check that runs only while its section shows stops when it is hidden.
- **What can be read again is written now and then, and news of one is a look at each in memory.** A count kept of a growing file is held in memory and written with the others every half minute; a launch reads on from where the last writing ended. An index told of every session at each row compares sizes and times it holds. Asked of the disk or the database, that question took longer than the row.
- **What is freed is not given back.** The allocator of macOS keeps a large block's written pages for as long as the app runs. What needs megabytes for a moment takes pages from the system and returns them, or works in parts.
- **What replaces a reader is held to it.** A faster way to read or build a thing is easily another way: what the code gives before and after is compared, byte for byte or pixel for pixel, over many real things and many put together at random.
- **A frame costs what it lays out.** Many small parts (a year's days, a heat map's cells) are painted on one canvas, and what is out of sight is a box of its size.
- **What the system answers is kept until it says the answer changed.** Asked at every frame it is a system call a frame, and asked by a clock it is late as well.
- **A piece copied out of a file holds the piece.** One page of a PDF, copied, held the whole 30 MB file.
- **What is kept ready to paint has a bound,** by its weight and not only by how many: 80,000 pieces of one chart were over a gigabyte.
- **Pictures are decoded two at a time.** The allocator keeps what is freed, so a folder's photographs decoded at once hold that much for as long as the app runs.
- **A simulator says nothing of a device's waits:** for the screen's next buffer, for a file that is in iCloud and here by its name alone, for a clock that wakes the processor. Those are timed on one.
- **Many files in a row are written in order and flushed once.** Each is told to be down before its name (`F_BARRIERFSYNC`), and the last is flushed for all.
- **A window behind others is drawn once.** A probe out of the person's way measures its first frame unless the script draws. A picture or a memory figure from it says nothing of what comes after.

## A pass

1. Ask the product's record for the last pass's commit and what is left: `Rscript scripts/records.R optimize`. With no record, the pass covers everything.
2. List what is new since that commit (`git log`, `git diff`): the files, and the parts of the window they draw.
3. Find the hot paths in it. What `render` and each row call: a disk read, a system call, a lock, a copy of a list, a parse. Clocks and timers: does anything wake while nothing moves. The main thread: does it wait. Loops off it: how often they turn, and what each turn costs. What grows with use: memory, a list drawn whole, files kept.
4. Time each suspect as it is now, the way the record has it timed where it was before (`Rscript scripts/records.R optimize <part>`).
5. Fix the cause, in the place every caller goes through, not in each caller.
6. Time it again, the same way.
7. Check that nothing is lost: the tests, and a probe copy of each part changed, in each state it has.
8. Write the rows, and what was learned as a rule.

## The record

`records/optimize.csv` in the product, a row a thing (`docs/docs.md`, Records):

| Column | What it holds |
|---|---|
| `date`, `version` | the day of the pass and the version it was made in |
| `commit` | the last commit the pass looked at: the next one starts there |
| `part` | the part of the product, by one or two words that stay the same from pass to pass (`transcript`, `sidebar`, `launch`, `rest`) |
| `item` | what was timed or looked at, said so that the next pass times the same |
| `unit`, `before`, `after` | the measure; a thing timed once has its number in `after` |
| `status` | `done` (changed), `checked` (looked at, and well as it is), `left` (for a later pass) |
| `note` | how it was timed, on what, or why it was left: a sentence |

- A pass that found nothing has a row all the same, `checked`, or the next one starts too far back.
- What is `left` is one row until it is done. The pass that does it takes that row up (`--take`), and adds none beside it.
- What a pass found out about how to make things fast is a rule above, in the document of the product it concerns or in this one.
- The engine, the toolkit and the shared crates are timed once, and their rows are in this repository's record, `version` naming the product they were timed in (`sekai 0.2.2`) and `commit` that product's. A product's pass that covers them says so in a row of its own.
