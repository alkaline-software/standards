# Probing

How to look at a state of the window from a script, without the person's hands.

## Rules

- Probe with a second copy, never the copy the person is using: `STARTER_HOME` at a scratch folder.
- A run with `STARTER_GO` copies and pastes on a clipboard of its own (`GPUI_OWN_PASTEBOARD`, `vendor/gpui/UPSTREAM.md`), so cut, copy and paste are tried like any key and the person's clipboard is never written over.
- A probe makes no sound and comes in front of nothing: `docs/structure.md` of the standards, Probing. Never a script that presses every tool.
- Say what was checked and what was not. A synthetic click does not reach a click handler in a background window, so a picture of the state a click leads to does not show the click works.

## A copy

```
cargo build -p starter-app
STARTER_HOME=<scratch>/home STARTER_GO=x STARTER_SHOT=<file.png> ./target/debug/Starter
```

| Variable | What it does |
|---|---|
| `STARTER_HOME` | the copy's own settings and state, and the person's name and picture in it (`you/you.json`), so theirs is never touched |
| `STARTER_APPEARANCE` | `light` or `dark`, for this launch only; never written back |
| `STARTER_LANG` | a language's code (`de`, `zh-Hans`), over the system's |
| `STARTER_SETTINGS` | open the settings on that section (`general`, `about`) |
| `STARTER_GO` | steps, `;` between: `wait=<ms>`, `shot=<path>` (a picture there and then, of the file browser while it asks, else of the settings when they are open, with the window left open), `fold`, `sidebar` (folded, or out again), `sidebar=<0 to 1>` (held that far out, for a picture of the fold part way), `empty` (the sidebar with nothing in its list), `picture` (the file browser, asking for the person's picture), `picture=<path>` (that file kept as it; no path takes it away), `work`, `menu`, `updatefound` (a newer version waits: the gear's and About's dots, the button and the link to its notes; nothing is fetched), `checking`, `uptodate`, `checkfailed`, `downloading`, `installing`, `installfailed` (each state the Updates row comes to, its button and the note beside its name; nothing is fetched), `check` (the button's own press: a real check, fetched), `languages` (the language's list, dropped from its pill in the settings), `size=<w>,<h>` (the settings, or with none open the window, made that size as a hand on its edge makes it); any value keeps the window over the others |
| `STARTER_SHOT` | a picture of the window (the file browser or the settings when they are open) after it is drawn, then quit; `STARTER_SHOT_FRAME=1` keeps the system's shadow and rim; `STARTER_SHOT_WAIT=<ms>` takes it that long after launch instead (7000 shows a note gone after its six seconds) |

A process may take a picture of its own windows without Screen Recording access, which a terminal running a probe usually lacks.

## A press, checked

A press moves nothing but what it changes (`AGENTS.md`, A press moves nothing), and a picture of each state alone does not show that: a row that grew by one line looks finished on its own. Each state a press leads to is shot beside the state before it, at the same section, language and appearance, and compared:

```
STARTER_HOME=<scratch>/home STARTER_SETTINGS=about STARTER_GO=x STARTER_SHOT=<dir>/rest.png ./target/debug/Starter
STARTER_HOME=<scratch>/home STARTER_SETTINGS=about STARTER_GO=uptodate STARTER_SHOT=<dir>/uptodate.png ./target/debug/Starter
Rscript scripts/press-diff.R <dir>/rest.png <dir>/uptodate.png
Rscript scripts/press-diff.R --split 268 <dir>/main-rest.png <dir>/main-work.png
```

It prints, for the left column (the settings' rail, 190 wide, or the sidebar with `--split 268`) and the page apart, the box in points that holds every pixel that differs. The box must sit inside the control pressed (the Updates button is 224 by 28 at the right of its row; Start is 104 wide, its mark beside it 31), in the room beside the row's name on its own line for a note (`line_noted`), or in the rail for a dot. A note that has gone leaves nothing: a shot of it after its six seconds is the same as the state before the press. A box that reaches a row's or a card's edge, or anything under the control, is a press that moved the layout. The traffic lights differ when the copy was not in front as it was shot; that is not the press. The copy checks for updates as it opens, and the answer draws over a step's state, so the shots come from a home whose `config.json` says `{"app":{"check_updates":false}}`. Done in English and in German and Japanese, whose words are longest; the fixed widths were measured with the text system (`window.text_system().shape_line`) over every label each control can show, in every language.

## Two things in one place

A debug build says on the standard error, once a place, what a picture hides until somebody happens on it (`gpui: clash`, `vendor/gpui/crates/gpui/src/clash.rs`): something drawn square past a round box's corner, with how far and which, a scroll bar whose column runs over letters or pictures, shown or not, and a plate that lit under the pointer on another that did, said once the pointer has rested there for a fifth of a second (a row and its button, a tab and its cross): the pointer is brought to the row first and then to what is on it. And what scrolls, down or sideways, and shows no bar, said once it has been drawn so for 0.4 seconds, with its place in the sources; one that has none on purpose says `.scrolls_bare()`. Every page, sheet, menu and card is opened once with content long enough to scroll, at the least width and an ordinary one, and the lines read:

```
STARTER_HOME=<scratch>/home STARTER_SETTINGS=general STARTER_GO=x STARTER_SHOT=<file.png> ./target/debug/Starter 2>&1 | grep 'gpui: clash'
```

With `GPUI_BARS=1` every scroll bar is drawn whole at all times, so a picture shows where it stands in its box, at the top and the foot of what scrolls. Pictures taken while the Mac's screen sleeps show no motion at all: the system gives a window no frames then.

None is the only good answer. What is meant (a page zoomed wider than its window runs under its bar) is written in the product's own document with the reason. The rest is looked at in a picture, enlarged: buttons over words, a label cut, a list that ends under a button are not told by it.

## What a press leaves undrawn

A window at rest draws nothing, so a change that asked for no draw is not seen until something else has the window drawn. A probe's own steps hide it, since each has the window drawn. So the thing is done as a hand does it, with an event given to the window and nothing told to any view (`Window::dispatch_event`, `dispatch_keystroke`), and once what moves is over the window is pictured, drawn anew (`Window::refresh`) and pictured again. The two are the same, or something changed and did not say so. A caret, a tooltip and a scrollbar on their way out differ too, so a difference is looked at once more after a longer wait: an icon moves for as long as 1.4 seconds, and pictured before it is done it reads as a fault. Every control is hovered and pressed so, and every menu, list and sheet opened and shut with Escape and with a click beside it, in the settings' window as in the main one. Emaki's `real:` steps are the pattern (`crates/emaki-app/src/workbench/probe.rs`).

## Every language

A page that fits in English may not in Spanish, French or German: a title and what stands beside it meet, a control leaves the page, a name is cut. A section of the settings is shot in all eight languages at once, on one sheet (`x` is no step, and another is any of `STARTER_GO`):

```
Rscript scripts/languages.R <dir>/sheet.png files
```

Run it after a change to what a page of the settings holds or to its words, and look at every one: nothing meets, nothing is cut, nothing passes the card's right edge.

## A line written in

An empty line, the same line with a letter, with what an input method is composing and with Chinese stand at one height, and nothing under it moves. A change to how lines, faces or carets are drawn is looked at so in every editor it reaches, at an empty line among others (`lit` keeps the caret drawn in every picture):

```
Rscript scripts/caret.R <dir>/sheet.png <a file> "click=600,135;wait=100"
```

It prints the box of what each state changed, which holds the line and no more. The caret is as tall as the letters, never the line; what is composed is underlined, and no mark of a spelling is on it. A Word document's line grows with a taller face, as Word's own does.

## A motion in frames

A picture of either end of a motion is right however it got there: a plate that starts over, a clock turned back, a ground dropped before the next one comes are all in the frames between. A control that can be pressed back and forth is taken three ways: there, back, and turned round before it arrives. `shot=` takes a picture and leaves the window open, so one run takes a frame, puts things back with a `wait=600`, and takes the next:

```
STARTER_HOME=<scratch>/home STARTER_GO="wait=800;sidebar;wait=70;sidebar;wait=1;shot=<dir>/f1.png;wait=600;sidebar;wait=70;sidebar;wait=30;shot=<dir>/f30.png;…" STARTER_SHOT_WAIT=5000 STARTER_SHOT=<dir>/end.png ./target/debug/Starter
Rscript scripts/film.R <dir>/film.png 0,0,450,90 <dir>/f1.png <dir>/f30.png <dir>/f60.png
```

Frames at 1, 30, 60, 100, 160 and 260 ms after the press cover the studio's motions. Each must go on from the one before it: nothing is farther along and then less far, nothing is bare that was lit before and is lit after, and the first frame of a motion turned round is where the last one was. The probe's window is in front and takes what is typed while it is up, so a run is kept short.

## A corner, checked

A sharp corner is a few pixels at a box's corner and does not show in a picture of the whole window. Each rounded box's corners are cut from the probe's picture and enlarged eight times with no smoothing, in both appearances:

```
Rscript scripts/corners.R <dir>/main.png <dir>/corners.png card-bl=266,700 card-br=1058,700 box-tl=372,578
```

Each `name=x,y` is a 20-point square from its top left, in points. A corner is round in the strip: nothing of what is inside the box (a fade, a strip, a row, a line) shows square past the curve.

## Measuring

A speed-up starts from a number and ends with another. The stopwatch goes in a copy and comes out when it is done; none is kept.

- **At rest:** `top -pid <pid> -stats cpu,idlew,mem`, with the window closed and open. A product at rest is at about 0% with a few wakeups a second. What is left to find is in what it does at work: go through each path, and read what runs on a timer.
- **A frame:** the time from the top of `render` to a `canvas` painted last. A hover draws the window whole, so a frame asked for by a timer costs what a hover costs. A frame has about 16 ms.
- **A wait outside a frame:** a timer of 5 ms on the main thread that prints any gap over 30 ms. It finds a lock, a sound or a file that no frame shows.
- **A pointer with no hands:** a sweep through `window.dispatch_event` (`PlatformInput::MouseMove`, and a press and a release on each section), so the person's cursor stays where it is.
- **A wait that comes and goes:** the same thing done twice running, and done after a pause of several seconds. A system that has gone quiet takes a moment to wake.
- **A rate:** the app's CPU time and the window server's over the same seconds, doing nothing, as it was, and as it is. Frames cost the window server too, and with no baseline to take off, a saving does not show.
- **Work on the GPU:** a call that hands it work returns before the work is done, and the wait shows up under whatever comes next. Wait for it (`llama_synchronize`) before the clock stops.
- **What grows with use:** rows made up for the purpose at a size the person has and at several times it, never the person's own words.
- **Memory:** the physical footprint (`footprint <pid>`), never the resident size `top` and `ps` give. A window's drawing surfaces are IOSurfaces, which those leave out: a leak of 2 GB read there as 207 MB. `heap <pid>` counts the live objects of each Objective-C class (`GPUIView`, `CAMetalLayer`).
- **A window opened and closed** many times by a task in the copy (`remove_window`, then the window opened again), the footprint read before and after. A closed window that keeps its surfaces shows only so.
- **Launch:** the time from `main` to the first frame painted, and to each step of start-up between. A bundle's launch differs from a bare binary's (the Dock icon, the app's own defaults), so it is timed in a copy of the dev bundle with the build put in it and signed ad hoc (`codesign -s - --force --deep`).
- **Nothing lost:** what the product gives is compared with the old build's, word for word, kept beside the new one.

## The core from a terminal

```
cargo run -p starter-core -- paths | config | update
cargo run -p starter-core -- --try-update <version> <copy of Starter.app>
```
