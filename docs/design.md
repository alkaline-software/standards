# Design

The standard every Alkaline Software product is held to, in everything a person sees: a window, its pages, sheets, cards, menus and controls, a settings panel, a menu bar item, a site, an icon. The bar is the work that wins Awwwards, the Webbys and the FWA: minimal, calm, intuitive, finished in every state. Every change meets it unasked.

This is the template a new product's `docs/design.md` is written from: the product copies what applies, in its own terms (its accent, its icon's subject, its window's size, the parts it has), leaves out what does not, and from then on its own doc is its standard. A new product takes what applies, in its own terms (its accent, its icon's subject, its window's size, the parts it has), leaves out what does not, and from then on its own doc is its standard.

The products are Rust and GPUI (Zed's toolkit) with the vendored `gpui-component`. The names in brackets are the helpers in `template/crates/starter-app/src/` that draw each pattern (`choice_pill`, `Motion::segmented`, `Motion::presence`), working in the template's window; a new product made from the template has them. A product on another stack draws the same thing by the same rule and names its own helpers.

## Rules

- **Calm.** One accent, for what is on, in use, chosen, or the one thing a page is for. Nothing else competes with it: a page with many of the same action (seven Downloads) draws them quiet. A color that stands for something else (an agent's own color, a model maker's mark) marks that thing and nothing else, and is never an accent.
- **Everything fits.** Every section of a settings page shows all it has without scrolling. The page still scrolls, for a window smaller than the panel, for what a fold opens or what is added later; a new row that would push a section past the panel means the section is reworked, not left to scroll.
- **Nothing jumps.** What appears, goes, opens, closes, grows, moves, fills or turns does so over a moment, with the pattern its neighbors use (Motion). A section's name fades with its page. A hover's ground and what a press lights fade too (Motion, A hover and a press). A jump is a bug.
- **A card that floats is solid before its shadow comes, and its shadow goes first** (`widgets::lift`): a tooltip, a menu, a list, a notice. gpui adds up the alpha of what it lays on something half clear, and in a window that lets what is under it through (a menu bar app's glass, a window with a transparent ground) the system lays the window on the desktop after, so a card half there over its own shadow came out darker than the page around it and turned light at its last frame: in Toki every tooltip went from gray to white with a snap.
- **A motion keeps no id.** A motion never puts an id over what it moves, so nothing inside changes its id when the motion starts or ends. In gpui an element with an id is part of the id of everything inside it, and everything gpui remembers between frames is kept by that id: a tooltip shown, a press held, a scroll, an animation's start. Add, drop or rename that element and everything inside gets a new id, gpui forgets what it kept, and a fade inside plays again from nothing: a blink. What comes and goes with anything inside it that has an id (a row, a button, a field, a tab's plate) is drawn off a clock of the product's own (`Motion::amount`, or the time the change happened) on the thing itself or on a box with no id, with `widgets::next_frame` in it while it runs (Motion, How a motion is drawn). `with_animation` is for a leaf (a plate, a dot, a ground, a picture, words) or a box that keeps one id for the whole life of what it holds (a page keyed on its page). Each of these blinked before the rule: a new pill of tabs, its plate fading in again as the box that let its track out was dropped; a find panel whose chevron turned again as the panel closed, its id keyed on the way it went; a settings window whose page rose in again under the fade of a new language, keyed on a count of languages chosen.
- **A press moves nothing.** A press on a button, a switch, a choice, a tile or a pick from a list changes what is in its own place and nothing else: no row, card, panel, pill or the page under it grows, shrinks or moves, by any amount, in any direction. What a press has to say goes into room that is there in every state: the control's own words (a check for updates says "Checking…" on its button), the empty room beside a row's name on the name's own line (`line_noted` in `settings.rs`), a line that is under its row in every state, a mark in the empty room before a control, a tooltip for a reason. What a press found is a note that passes: after a check the button says "Check for updates" again, and what the check found ("Up to date.") stands beside the row's name for six seconds (`NOTE_FOR`), fading in and out where it stands (`passing`). The fade out runs its whole 400 ms from the frame that starts it, since the system wakes a timer up to a tenth of its wait late to gather wakeups. A refusal passes the same way: a switch the system would not take (Launch at login) goes back off, and the mark that says why, its reason in the tooltip, stands six seconds; the switch, back off, says it did not take. A note of something still going on, a download's progress, stays while it goes on, and so does a control the person needs for a state still waiting on them (the way to Login Items while the system waits for an approval). A result left on the button stayed there until the next press, and the button no longer said what it does. A control whose words change with its state is one width in every state and every language (Every language). A line that came under a row after a press, and a pill that took the width of its new words, moved the card and everything under it; at a press that reads as unfinished. The one control that opens room is a fold, whose chevron asks for it, and it opens over a moment (Motion). Checked by a picture before the press and after it, compared (Checking); a picture of each state alone does not show it, since a row that grew by a line looks finished on its own.
- **No sharp corners.** A rounded window, panel, card or box is round at every corner, whatever is drawn in it, in every state and at every scroll. A clip in gpui is a rectangle, `overflow_hidden` too, so anything that reaches a rounded box's corner (a strip along an edge, a lit edge, a row's ground, a fade, a line, a list scrolled under it) is drawn square past the curve: a sharp corner, which the person sees as a defect at the window's edge. Something near a corner is rounded at least to the box's radius less its inset, so its own corner stays inside the curve. Where what is in the box reaches its corners, the box lays `widgets::round_corners` last (The main window, A clip in gpui). Checked enlarged, every corner, both appearances (Checking).
- **Nothing meets the traffic lights.** On a Mac the close, minimize and zoom buttons stand over the window, and nothing of the app's is ever under, behind or against them, at any width, in any state and at every step of a motion: a row at the window's top begins after them, a column at its left under them. The window is looked at at its least width, and under it, where a tool that places windows may put it.
- **No pause at the end of a motion.** It runs into its place and stops, with no crawl, hesitation or second step in its last frames. Every new animation has had one until it was looked for, so look for it (Motion, No pause at the end).
- **What is cut says so.** Content that runs past an edge fades out at that edge, and can be reached.
- **Only what is on top answers the pointer.** A hover lights what the pointer is over and nothing under it: on a sheet, a menu or any card over the window, nothing of the page under the card lights, shows its bar, changes the cursor or slides out a tooltip. Beside the card, the page answers the pointer as it always does, sheet open or not; a press there puts the card away and presses nothing. A page that lit under a sheet read as the sheet being glass the pointer passed through; a page dead to the pointer beside a sheet read as the window having frozen (The pointer).
- **A gesture stays where it began.** A scroll, its momentum included, moves only the scroller it started in and stops at that scroller's edge; it never carries over into the scroller the pointer reaches next (Scrollers).
- **A motion that repeats runs on the window's clock** (Motion, Frames), never at the display's rate for as long as it runs.
- **Words are few.** A row's name says what it is. A line under it is there only where the name does not say it all, in a few plain words, and never repeats what the control shows. Say what to do once, to someone who can use a computer: no line on how to paste or type a password.
- **Words are for everyone.** A product used in many languages says nothing of how it does in one of them: a model's line says what it is for all, never "weaker Chinese".
- **One way to draw each thing.** A setting is a row on a card; on or off is a switch; a choice among a few is a segmented control; a list of many drops down; a button is a pill with an icon before its word; a face is a tile drawn in itself; a list of many on or off is ticks; a key is a cap. A new control is a new pattern for every page of every product, or it is not made.
- **Things line up.** Names start on one line, controls end on another, and the widest controls on a page start and end together. Every field, button and choice in a row is one height. In a sidebar, every card and row stands on one grid of columns, with the same air before its first icon as over and under it (The window, The sidebar's columns).
- **Every language.** A label never depends on English being short, and a page that fits in English fits in French and German. A control whose words stay grows to them; one whose words change with its state (a button that says where a check stands, a badge, a pill naming the language chosen) takes the width of its longest words in every language, measured with the text system and fixed, so a press never moves its edges (A press moves nothing). A line whose words change holds the same number of lines in every state. Each language is written as its own Mac writes it, in its own punctuation and with the system's names for its settings.
- **Both appearances, every state.** Light and dark are designed together, never one inverted: every color has a value in each. A change is looked at in both, and in every state it has: empty, full, refused, waiting, off, hover, pressed, mid-motion, a note after it has gone, a narrow window. Each state a press leads to is looked at beside the state before it, for what it moved.
- **Readable.** Words read on their ground at 4.5 to 1 or better, a control's edge at 3 to 1. A key is drawn as a key, never as code. A focus is visible, and every control is reached by the keyboard.
- **Look before saying it is done.** At all the change shows, hides or moves, in both appearances and in a narrow window (Checking).
- **The app's own things are chosen in the app.** A note, a folder, a vault, a document the app already knows is picked from the app's own list or tree, and something new in it is named in place; the system's open and save panels are only for reaching outside what the app knows (opening a folder as a new vault, saving an export somewhere). A system panel there drops the person out of the app's look into the file manager's, and loses the app's order, icons and context.

## The palette

### The neutrals

One set, kept in the app's theme file (`themes/<app>.json`); the site's tokens copy it. Three things are kept apart by more than a shade, because a window of creams a step from each other tired the eye and gave it nowhere to rest: the frame, the page, and the accent.

| Role | Light | Dark |
|---|---|---|
| The page | `#FBFBFA` | `#1A1918` |
| Words (the ink) | `#1F1E1D` | `#F3F1EA` |
| Muted: a line under a name, a date, an icon at rest | `#77746B` | `#A09D94` |
| Panel: a card, a tile, a block of code | `#F0EFED` | `#222120` |
| Border: every hairline | `#DFDFDC` | `#32312E` |
| Frame: the window's ground, the sidebar, a navbar | `#3D3A36` | `#3A3733` |

- **The frame** is a warm graphite in both appearances. Beside a light page it is near black (the ink's own near black was tried and was too heavy); in the dark appearance it is lighter than the page, so the page is a well in a lighter shell and the sidebar is the same thing in both. The sidebar stands on it with no edge of its own and draws with a theme that says it is dark, whatever the page is, and whose ground is the frame's: a color measured against the theme's ground to stand out from it (a calendar's, a tag's) was measured against the light page's white in Toki, and every one came out white.
- **The page** is near white with a trace of warmth, its grays (panels, tracks, bubbles, lines) the old creams with most of their color taken out. In the dark appearance the page is the darkest ground there is.
- **A card** is a shade off the page: the muted color at 40% in the light appearance, the sidebar's in the dark. A control on a card takes the muted shade, never the sidebar's, since the dark card is already the sidebar's shade.
- **A track of buttons** (a segmented control, a strip of tabs) is lighter than the page and than a card on it in the dark appearance, or a control has no edge.
- A color that is not in the theme file is a mistake.

### Code's inks

One set of inks an appearance (`look::Inks`) colors everything that colors code or a terminal: the editor, a block of code, a terminal's sixteen named colors. Two sets of colors for one job read as two products.

- The hues are Rosé Pine's (pine, iris, gold, rose, foam, love) with a sage green beside them, each taken darker or lighter until it reads at 4.5 to 1 on the window's own page in either appearance, the gray for comments a step quieter. VS Code's Light+ and Dark+ were the first, and their crimson and pure blue were loud on the page.
- Keywords, tags and a markdown title blue; control keywords, numbers, constants and attributes violet; strings and a code span gold; functions rose; types and properties teal; comments and markdown's marks gray. Variables, operators and brackets stay the page's ink, so a line is not all color.
- Green and red are for a terminal's "added" and "failed"; code does not use them.
- The theme file names an ink where it wants one (`"@l-blue"`, `"@d-rose"`), and the inks are put in before the file is parsed.
- **Inline code** is the accent on a wash of itself: the letters in the link color, on a thin plate of the accent with a border, so both follow the accent the person chose.

### The accent

A product wears one accent at a time, the one color the window has of its own, which is why it stands out. A product with a settings window offers the seven and the person chooses (`look::ACCENTS`); a menu bar app with one window may wear one and have no setting. A product that needs an accent of its own makes one by the same rule.

| Accent | Light: base, hover, active | Dark: base, hover, active |
|---|---|---|
| Periwinkle | `#5061B3` `#4A5BAC` `#4050A0` | `#94A7ED` `#A0B3FB` `#879AE0` |
| Orchid | `#845293` `#7E4C8D` `#724181` | `#C498D2` `#D1A4DF` `#B78BC4` |
| Rose | `#9C4A66` `#954360` `#893856` | `#DA93A9` `#E79FB5` `#CC879C` |
| Amber | `#A86003` `#A05B00` `#905203` | `#DD9B5F` `#EAA76B` `#CF8E52` |
| Moss | `#5A723A` `#556C34` `#4A6129` | `#9CB67C` `#A7C288` `#8FA86F` |
| Jade | `#327860` `#2B725A` `#1E6750` | `#77BCA1` `#83C8AD` `#6AAE95` |
| Teal | `#277580` `#1F6F79` `#0E646E` | `#6FB9C4` `#7BC5D0` `#61ACB7` |

- **One family.** Periwinkle is the icon's navy lifted to read on either page: OKLCH lightness 0.52 and chroma 0.13 in the light appearance, 0.74 and 0.105 in the dark. The other six are other hues at that lightness, so every accent weighs the same on the page. Hover is 0.02 darker in the light appearance and 0.04 lighter in the dark; active is 0.06 and 0.04 darker. A link is the hover shade in the light appearance and the base in the dark.
- **Soft.** At one chroma the greens and the cyan are loud, so their chroma is eased, by most for teal and jade. An orange at 0.52 is brown, so amber's light shade is 0.56, as light as keeps white on it at 4.5 to 1.
- **Even steps, two gaps.** The hues go round the wheel 40 to 66 degrees apart (272, 318, 0, 62, 128, 168, 208) and leave out two places on purpose: the red-orange around hue 40, which is Anthropic's (terracotta `#D97757`, Crail `#C15F3C`), and the blues between teal and periwinkle, which periwinkle stands for.
- **On an accent.** White on the light shade, the ink on the dark one: 4.8 to 5.9 to 1 and 6.9 to 7.5 to 1 across the seven.
- **On the frame.** The light shade is 2 to 1 on graphite, so an accent on the frame (a sidebar's wordmark, a navbar's name) wears its dark shade in both appearances.
- **A new accent** is a hue in a gap that keeps the steps even, at the same lightness, its contrast checked on and off it in both appearances. Graphite was dropped as too pale to mark anything; brass, a gold at 0.52, read as olive.
- **Others' colors.** An agent's own color (Claude's terracotta, Codex's green) and a model maker's mark are shown beside that thing's name and nowhere else. Amber is never text.

A product's own accent is in its `docs/design.md`.

## The type

Faces, each with one job:

- **The chrome** is the system's face: every control, label, tab, chip, cap, date and heading of the window, and what is typed in the window's own fields.
- **The content** of a product whose content is words (a conversation, a document) is in a face of the person's choice, chosen in a Fonts section where each face is a tile drawn in itself. A set that has served, in the order every product's tiles stand in: the serifs Source Serif, Literata, Newsreader and Lora, and under them the sans serifs Source Sans, Inter, IBM Plex Sans and Geist, each row under its kind's name and the machine's own faces in a column past a line (the system's, and under its own label, Custom, the one the person chose, or "Not chosen"), the Source pair first so the two rows begin alike; the first serif to begin with. A product that begins with another names it by its key, never by its place in a row, so the order can change without the default changing. A page's title and the greeting are in that face too, so a title and what is under it agree.
- **Chinese, Japanese and Korean** in the content are in a CJK face of the person's own choice, set apart from the content's face: the content's runs are cut where the writing changes between CJK (Han, kana, Hangul, Bopomofo, their punctuation and full-width forms) and the rest, and each stretch set in its own face, so a Latin face that holds Chinese sets none of it and a face wanted for both is chosen for both. Fallbacks alone are not enough: a face sets every character it has, and the CJK face behind it only fills in. Each of the content's faces, the CJK one and the code one, ends in a Custom tile that opens a searchable list of the system's families (the CJK families for the CJK face, the monospaced for code), each named in its own writing and in English. A text field's runs are cut the same way where it shows the content (a note's title). Whatever caches laid-out text is keyed on every face it is set in: keyed on some, a change of another showed only when the text was laid out afresh.
- **Code** is in one monospace face of the person's choice, the same everywhere the window shows code: a block of code, the editor, the terminal. A set that has served, in the tiles' order: JetBrains Mono to begin with, Geist Mono, then Monaco on a Mac and IBM Plex Mono elsewhere (one choice, whichever face a system has in that place, so a settings file carried between systems keeps its meaning), and Maple Mono. A terminal also carries the Nerd Font symbols (`SymbolsNerdFontMono`), for what a prompt draws.
- **Code among words** is a smaller cut of the monospace face: the same face as a family of its own, made at launch from its bytes with more units to the em, which is what `size-adjust` does in a style sheet. A monospace face is large on its body and stood over the words at their size, and gpui lays a paragraph out at one size, so a smaller code span can only be another face.
- **The name**, in a sidebar's wordmark or an About card, is Optima where the system has it, else Avenir Next (the Mac's own, never carried), else Belleza, a free face with the same flared strokes, carried for Windows and Linux. Optima has only regular and bold, so the regular is drawn twice half a pixel apart for a weight between. A Japanese name's kanji beside it is in the system's own Mincho, never carried (`fonts::kanji_family`): Hiragino Mincho, else Yu Mincho, else Noto Serif JP.
- **Digits and symbols** belong to no script. Where the content mixes a Latin face with a CJK one, a setting says which of the two sets them, the Latin one to begin with: a date in Chinese with its numbers in another hand reads as two texts. A link's address stays whole in the Latin face, and a digit that is part of an emoji is left to it.
- **Where the faces come from** is `docs/fonts.md`: every face is kept in this repository, a product carries what a new install is drawn with, and the rest is fetched when its tile is pressed. Regular, semibold, bold and an italic, and a medium for a mono. A face is a static file a weight: handed a variable font, gpui holds one face of it and draws every bold as regular. Apple's faces (Optima, Monaco) are used from the system and never carried. Anthropic's faces are theirs: not carried, not loaded from the Claude app, not fetched.
- **Sizes in the window**, in points: a section's name 15 semibold; a row's name 13; text in a control 12.5; a group's name 12 semibold in the muted ink; a row's line 11.5 on a line of 15 in the muted ink; a panel's title 13 semibold. Bold is 600, never 700.
- **The content's size** is the person's: a Text Size section with Small, Medium and Large presets for every place at once (the conversation, the composer, a file shown, the editor, the terminal) and Custom, each place its own, in whole points by a stepper and tenths typed. Medium is the Claude desktop app's body size and line height.
- **Sizes on a site**: body 17 px on a line of 1.6 (16 px below 600 wide), in a column of 60 to 75 characters; six sizes of type and nothing in a seventh (the hero's name, h1 2.25 rem, h2 1.5, h3 1.125, body 1.0625, small 0.875 for labels, captions and caps); code at 0.9 em of the words around it.

## Icons in the window

### Tabler for the window

- **Tabler's outline icons** (tabler.io/icons), from the `@tabler/icons` package (`icons/outline/<name>.svg`, and `icons/filled` for the few that are filled), MIT, with `TABLER-LICENSE` beside them. Drawn with a stroke of 1.75 where Tabler's own is 2: at the sizes a window uses, 2 reads heavy. Phosphor's were tried; their corners read as sharp.
- **Each file is under the name the toolkit asks for.** gpui-component ships Lucide's and asks for each by file name (`IconName::Close` is `icons/close.svg`), and the product's asset source answers for a path before the toolkit's own set does. So `assets/icons/` holds a Tabler icon under each toolkit name (`close.svg` is Tabler's `x`, `bot.svg` its `robot-face`), and the icons the toolkit draws by itself change too. Each is written on one line without Tabler's empty bounding path. The folder is built into the app whole (`assets.rs`, by rust-embed), so a file put there is served with no list to keep, and a test fails on an icon named in the code and not carried: one that is not there draws nothing, and nothing says so. No call site names Tabler.
- **Two of Tabler's put together** are still Tabler's: a New File icon is the sheet of one and the plus of another, so New File and New Folder carry the plus in one place.

### Catppuccin for files

- **A file or a folder in a tree** wears Catppuccin's icon for its kind (the VS Code icon theme, `catppuccin-vsc-icons`, MIT, copied from the extension's `dist/`): Latte in the light appearance, Mocha in the dark, with the theme's table cut down to what is used, in `assets/catppuccin/`. Looked up by the whole file name, then the extensions from the longest, a folder by its name, open or closed.
- An icon of this set has its own colors, so it is drawn as a picture (`img`), not as the one-color `Icon`.
- A newer release of the theme is copied over the folder, and the product's own icons and table lines are put back after it.

### Drawing one that neither set has

When neither Tabler nor Catppuccin has the icon a thing needs, it is drawn by hand, in the product's `assets/`:

- **After the thing's own mark, in the hand of the set it stands among**: Tabler's 24-unit box, its line, round ends and 1.75 stroke in the window; Catppuccin's 16-pixel line and fills in a file tree. The template's Quarto icon (`assets/catppuccin/*/quarto.svg`) is Quarto's circle of four quarters drawn as Catppuccin draws, each quarter with a light fill: the line alone read as a wheel, the fill alone stood heavier than its neighbors.
- **Two colors at most, and one is better**, with an accent that fits what it is (a Quarto file takes Markdown's, since it is markdown and more). A mark the window already colors wears that color: an agent's its own.
- **A mark that only looks like the thing is not enough.** Quarto's first, two quarters filled in a ring, read as BMW's.
- **A config file keeps its format's icon** (`_quarto.yml` is YAML's); a name gets a mark of its own only where the file is a kind of its own (`README.md`, `AGENTS.md`).
- It is added to the set's table under its names, and the product's doc says it is its own.

### Others

- **Every button has an icon before its word.** No button has a word and no icon (Controls).
- **A choice in a menu has an icon** too, by what the choice does.
- **The app's own icon** in the window is drawn from the size nearest its use (a 128 for a sidebar, a 512 for About), never one stretched to the other: the 128 at the larger size drew a hairline at the picture's right and foot.
- **Others' marks** (an agent's, a model maker's) are their own, under their own license beside them, and wear their own color beside that thing's name and nowhere else.
- **A flag** is drawn as a picture so it keeps its colors; the flags are drawn by hand in `assets/icons/flags/`.
- **A key is drawn on a cap** (`key_text`): small plates of one height, none narrower than that, each key in its plate's middle, a sign (⌘ ⇧ ⌥ ⌃ 🌐 ↩ ⇥ ↑ ↓) as an icon and a letter as a letter, both of one size. The signs as characters stood at two heights, and as icons on the words' line they were neither the size nor the height of the letter beside them. Three ways in: beside what the key does (`kbd_hint`), in a hover's label (`tip`), and in a line of words (`key_text`). A hover's label names the key that does the same after its words, as the Mac writes it ("Search (⌘K)"); off a Mac ⌘ and ⌥ are the words Ctrl and Alt on their caps. A string with a sign in it is never handed to the window as it is.

## The app icon

Every product's icon is one drawing in one manner, so the Dock reads them as one studio's.

### The manner

- **The ground** is the Alkaline Software cream with a fifth of the product's accent in it, so the Dock tells the studio's icons apart by their grounds while the drawings stay one hand. A fifth reads as the product's own without losing the cream. The cream is a diagonal gradient from `#fdf8ee` at the top left to `#f1e4d0` at the bottom right; each end is mixed with the accent's base shades' mean (the light appearance's and the dark's, averaged, `ground()` in the template's `icon.html`), 16% at the top left and 24% at the bottom right, so the wash deepens toward the shadowed corner. Periwinkle gives the template `#e7e5e9` to `#d3cdd0`. The gradient is computed per pixel: a canvas gradient fill is dithered by the browser, and that noise makes the PNG about ten times larger.
- **The lines** are navy (`#2b2556`), with one amber stroke (`#ffb83e`). These two are the studio's and the same in every icon.
- **The violet four-point spark** (`#6a3fd9`) is the mark of a model at work, and only a product with one wears it (`AT_WORK` in the template's `icon.html`): an agent's window, a dictation run on the machine. A product with no model in it (a window manager, a calendar) leaves it out, since a spark there says something the product does not do.
- **The product's accent** takes the one place the subject has for a color of its own: periwinkle's dark shade (`#94a7ed`) for the template's folded corner, or a green (`#8cc992`) for a leaf. It stands clear of the navy at 16 pixels (6 to 1 for periwinkle).
- **The subject is one thing**, the product's own, seen plainly: a handscroll from the front with a conversation on its sheet; a leaf that is also a speech bubble, its veins the bars of a sound wave. Lines only, few of them, no words.
- **It is one icon everywhere.** No dark variant: a dark drawing for the dark appearance was made and dropped.

### The drawing

- `scripts/icon/icon.html` is the source: a page that draws the icon on a canvas in a 100-unit box, with proofs of every size beside it, zoomed and at true pixels, on the light and the dark menu bar, and the studio's own icon beside it for the manner. The page is the place to look at it, and the renderer runs the same page.
- **Every size is drawn on its own pixels**, never scaled down from a larger one. The drawing takes the size it is asked for and simplifies as it must: upright strokes land on whole pixels so 32 px stays crisp; below 24 or 32 px across, fine detail (the veins, the lines of a conversation) gives way to the three or four strokes that still read. A treatment that looked the same as the flat fill below 32 px is not worth its weight.
- **Two bodies.** `bleed` fills the whole canvas as a square, opaque to its corners: the `.icns`, since macOS 26 masks every app icon to its own rounded square over a gray backing and shows anything transparent (a margin, rounder corners) as a gray border. Otherwise the body is an inset squircle with a margin and a shadow (`rgba(20, 16, 50, 0.28)`, blur 4.5% of the size, offset down 2.2%): the PNGs the window and the site show.
- **The menu bar's image**, for a menu bar app, comes from the same page and has one job: a person who glances at the bar knows what the product is. It is as abstract as that asks and no more, and need not be the icon's own drawing. Where the subject reads at 18 points as one black silhouette with one feature cut out of it (the midrib of a leaf), it is that (`silhouette` and `cut`); where it does not, the image is drawn for the bar (`template`), from what anyone knows the thing by (a calendar's head, its rings, its days) with at most one detail of the icon's. An icon of a landscape with days in its sky, put in one color, read as a deer's face: two rings for antlers, three dots for eyes and a nose. So every candidate is looked at in the bar at its true size, light and dark, for what else it could be taken for. It is drawn on a grid of 36, a pixel each at 2x, so its edges are sharp, on a transparent square that it fills. The system tints it, so only its alpha counts.
- **Chosen from candidates.** The page holds a `VARIANT` switch and draws each candidate in the subject's place; the one in use is named in the product's `docs/design.md` with what the others were and why they lost (a symmetric upright leaf read as too stiff; a 45 degree one with slanted veins as too far from the first drawing).

### Rendering

`scripts/make-icon.sh`, on a Mac, runs `scripts/icon/render.swift`, which loads the page in a windowless `WKWebView` and writes what `exportIcon(size, bleed)` or `exportTemplate(size)` returns, once per job, as `<out>.png:<size>:<margin|bleed|template>`:

| Output | Sizes | Body |
|---|---|---|
| `assets/icon/icon-<s>.png`, for the window and the site | 1024, 512, 256, 128, 32 | margin |
| `assets/icon/icon.ico`, Windows, through `scripts/icon/ico.py` | 256, 128, 64, 48, 32, 16 | margin |
| `assets/icon/icon.icns`, macOS, an iconset through `iconutil` | 16, 32, 128, 256, 512, each at 1x and 2x | bleed |
| `assets/icons/menubar.png`, `menubar-1x.png`, a menu bar app's item | 36 (18 pt at 2x), 18 | template |
| `assets/icons/menubar-open.png`, `menubar-open-1x.png`, the item while its window is open, where it shows that | 36, 18 | open |

Nothing else is needed for the icon. A change to it is made on the page, looked at there, rendered again, built, and the assets committed. The other pictures a release carries are drawn by scripts of their own in the studio's cream and the product's accent, and committed: the disk image's background (`scripts/dmg/`), the Windows installer's splash (`scripts/splash/`, the icon and the name over the progress bar Velopack draws), and the Microsoft Store's tiles.

## The README's picture

Every product's README opens with one moving picture: what the product does, played as a person does it, in the hand of the studio's sites. It is a drawing, never a screen recording: a recording carries one machine's fonts, one appearance and whatever happened to be open, goes stale with every change of the window, and cannot be made again the same way. A drawing is made again in seconds when the product changes.

### The hand

- **Hairlines on warm paper.** The ground is `#F3F1EA`, a window or a screen a sheet of `#F8F6F0` with an edge of `#8E8A80`, words in `#1F1E1D` and `#77746B`, the sites' own neutrals. Each part is a pale wash of its color (9%) with an edge of it, its name in its color. Lines stand for words: a paragraph is three hairlines of different lengths.
- **The faces are the sites'**: Source Serif 4 for the name, the title and what a part is called, its italic for a line that says what something does, JetBrains Mono for a key, a command or a short label. They are loaded from Google Fonts, so the picture looks the same on every machine that renders it.
- **One layout.** In a 1920 by 1008 box: the icon and the name (with its kanji, where it has one) at the top left, the site or the system at the top right in the accent; under them the title, one line of what the product is for, in the site's words. The stage at the left (the product's window, or a screen with its windows); at the right, a list of what plays, a row each, its keys on caps, lit in its color while it plays and a shade darker once it has. The list is what makes the picture read without words under it.
- **The story is the product's, as its site tells it**, and shows what it has now: its parts, where they are, how each is brought in. Each move is what a person would do (a click on the button that does it, a drag, a key), with the pointer the Mac draws, slightly smaller while pressed. A part comes in from where it lives and moves what is beside it, as the window does.
- **The product's own curves.** A move runs on the curve the window uses for it (the studio's ease out quint for what slides in, the window's own where it has one), at the length the window gives it.
- **The loop never runs backward.** At its end the stage fades out where it stands and fades in as it began, so the first frame follows the last without the story undoing itself in reverse.

### Making it

`scripts/readme/readme.html` is the drawing: one canvas page that plays in a browser, so it is looked at there, and draws any moment on its own. It keeps a script of times and works out every part's place from it for any moment, never from the frame before, so a frame can be drawn alone. It exposes `ready` (its faces and the icon loaded), `FRAMES` and `frame(i)`, which draws frame i and returns it as a PNG. Nothing in it is named `frame` but that: a drawing function of that name is the page's hook, and the two call each other.

`scripts/make-readme-gif.sh` renders it, on a Mac with ffmpeg and the network for the faces:

1. `scripts/readme/render.swift` loads the page in a windowless `WKWebView`, waits for `ready`, and writes every frame as a PNG. The icon is handed to the page as data (`README_ICON`, read into `ICON`): drawn from a file, it taints the canvas and no frame can be read back.
2. ffmpeg makes one palette from every frame (128 colors) and the GIF from the frames with it (Bayer dither, `diff_mode=rectangle`), looped, at `.github/readme.gif`. One palette for the whole loop keeps a color from shifting between frames.

| What | Size |
|---|---|
| Box, canvas | 1920 × 1008, drawn on a 1600 × 840 canvas |
| Frames | 30 a second |
| Length | 12 to 15 seconds |
| File | about 3 MB at most |

The template's drawing plays its own window and is a starting point: a new product keeps the hand, the layout and the machinery, replaces the story with its own, and renders its picture before its first release. `scripts/make-readme-gif.sh <dir> <first> <last>` writes those frames as PNGs instead, to look at before the GIF is made. The README shows it at the head, `<p align="center"><img src=".github/readme.gif" alt="…" width="100%"></p>`, the alt saying what plays in a sentence or two.

### Checking it

Look at frames, not only at the GIF playing: a sheet of every 45th frame for the whole story, then each move's middle, where two states cross-fade, and the loop's last and first frames side by side. Two things fading in one place (an old caption and a new one, the old contents and the new) stand over each other in a smudge, so the one goes before the other comes. A part pushed by another must stay inside the stage. The pointer at rest stands clear of what it is not pointing at.

### Keeping it true

The picture describes the product as its site does and shows nothing the product does not have. A release that changes what it shows (a part, its place, its keys, how it is brought in) changes the drawing in the same pass, and the GIF is rendered again and committed with it. The product's `docs/design.md` says what its picture shows and why, as it says what its icon is.

## The window

Laid out like the Claude desktop app, as the Mac's own settings are.

### The frame and the card

- The window's ground is the frame. The sidebar stands on it with no edge of its own, and the content is a card on it with rounded corners: a band of the frame shows over, under and right of the card, and at its left the sidebar, or the rail it folds to.
- The card's corner is the window's less the frame's band, so the two curves run side by side. A rounder window than card thins the frame at each corner. The window's own corner is the system's.
- **A clip in gpui is a rectangle**, `overflow_hidden` too: a ground (a fill, a hover, a chosen row, a header strip, a fade, a picture) that reaches a rounded card's corner stands square past its curve. Round it there itself, by the card's radius less its border (17 in a card of 18). What scrolls cannot be rounded, since its edge moves: keep room between the scroller and the corner outside the scroller, or, over a solid ground, paint the corner over. `widgets::round_corners(radius, ground, edge)`, laid as the box's last child, is that paint: a ring in the ground whose inside edge is the box's rounded edge, clipped to the box so only the corners' outsides show, with the box's border drawn again over what reached it. The ground is the color as it is seen around the box, opaque: a card ground thinned to 40% paints only a tint, and the square corner showed through it. The template's page card lays it in the frame's color, for its bottom fade and the page scrolled under the corners, and its box of rows in the page's, for a row's ground and line. A sheet or a menu floats over a page of many colors, so it cannot be painted over: what is in it keeps clear of its corners.
- The traffic lights and the buttons beside them are on one line over the sidebar, their centers on the top strip's middle, and one over the other at the rail's head while the sidebar is folded (The sidebar, below). The top strip is the app's to drag by, and a tab or a button on it takes its press before the drag region does.
- **The card's top strip is there on every page, with its buttons at its two ends**: the first page, a page of settings or lists, one with nothing open. Its middle may be empty (no tab open, a page that shows none). A button with nothing to act on in the page showing stands pale in its place, at 0.4 of the quiet ink, with no hover, no tip and no press, its key deaf too, and it fades to its full ink where it has something. A press on it moves no window. A strip that came and went with the page, or buttons that did, moved the window's top at every change of page, and a person could not learn where a button is. `Motion::strip_button` is the button: an icon alone, gray, in the ink while what it shows is there, with a short line of the accent under it that grows out from its middle.
- Everything readable sits in one column, centered in what is left of the window.
- A floating card (a composer, a palette, the settings) lifts with a shadow in the ink's own hue, not a gray halo. Nothing casts a shadow at rest.
- Radii: 8 for a tile, a block of code and a cap; 12 for a card; 18 for a sheet; a full round for a pill.

### The sidebar

One sidebar in every product, to the point: a person who goes from one window to another sees the same parts stand still and only what is in them change. Its parts, from its top:

| Part | Where and how large |
|---|---|
| The sidebar | 268 wide to begin with; its right edge drags it between 264, the least that holds the title row, and 440, and left of 170 folds it |
| The title row | 48 tall under the frame's 4; the traffic lights from 17 in, then from 87 in the strip's two buttons, the sidebar's own and the one a person looks for most (the search), each 26 with an icon of 16; at its right end, 16 in, the app's icon at 31 and its name in the wordmark's face at 23.5, one button that goes home. Its empty room drags the window |
| The cards | 8 of gutter around each (The sidebar's columns, below), rounded 10, with a hairline edge in the frame's ink at 0.1 and a ground a shade off the frame. The main one takes the room there is, a band at its head; a small one under it names what is shown and switches it |
| The foot | a hairline across the sidebar, then 10 of air over and under the person's picture, 28 and round; their name after it, 10 further, in the wordmark's face at 16; at its right end, 14 in, a gear of 26 where the strip has none. The picture and the gear open the settings |

- **The picture stands under the icons.** Its middle is the middle of the cards' icon column, so its left edge is 13 in: the gutter, the card's border, the column's 7 and half its 22, less half the picture. It is written as that sum and never as the number (`render_sidebar` in the template): written as a round 14 in one product and as the sum in another, the two stood a point apart, which is seen at once by anyone who goes from one window to the other.
- **What two products share is measured, not judged.** A part that stands in every product's window is compared by a picture of each at one size, pixel by pixel, after a change to either.

**A sidebar with nothing in it** is never a blank card. Behind its list stand a drawing and, under it, a line that says what goes there ("Items go here…"), whenever the list is empty: a first launch, a place just switched to that holds nothing, the last thing gone.

- The drawing is the product's own, the one on its first page made to fit: smaller, or only a part of it, in the same lines and the same one or two colors. Two products' sidebars are alike in everything but this.
- It answers the pointer as the one on the first page does, on a spring (`widgets::Fig`), each with a place of its own; a frame is asked for while it moves and none at rest.
- It stands in the middle of the list's room, a little above it, as the eye has the middle, and grows with the sidebar up to a limit. The line under it is in the quiet ink.
- It is the ground the list is on: it takes no press, and what the card does with a press or a right click on its empty room it still does.
- It waits until the list has been read. Drawn before that, it blinks at every launch over a list that is about to come. It fades in, and out as the first thing comes.
- A place that cannot be read (a computer not connected, a folder with no permission) is not empty: the card says what stands and what to do.
- It is in every place the list is, the card a rail flies out too.

`empty.rs` in the template is the pattern, with a drawing of the sample's.

**Folded, the sidebar is a rail**, never nothing: a column 56 wide at the window's left, on the frame, with what the sidebar has as icons. At its head on a Mac the traffic lights stand one over the other, then the strip's two buttons from 92 down, each 36 with an icon of 18, on a pitch of 40; a short rule; the sidebar's own entries on the same pitch, each a square of 36 with its name in a tip at its right; and at its foot the person's picture, its middle on the rail's and 18 from the window's foot. Off a Mac, with no lights to clear, the buttons begin on the strip's own row. The card starts at the rail's edge, so nothing of the page is ever under the lights, and the page's strip keeps no room for them. Tried and dropped: a sidebar that slid out past the window's edge and left the lights and the buttons over the card, which had to keep room for them at its own corner.

How it goes from one to the other is in Motion, A sidebar folds to its rail.

### The sidebar's columns

A sidebar is cards on the frame, and everything in them stands on one grid, counted from a card's inner edge, the same in every card and row: the cards at the sidebar's top and foot, the main card's band, the tabs under it, the rows of its list, the small cards at its foot, and a menu bar window's tree, whose columns are counted from the card at its foot. Lines run down the whole sidebar: an icon over an icon, a name over a name, an end button over an end button.

| Measure | Size |
|---|---|
| The gutter: between the sidebar's blocks, and between them and its edges | 8 |
| The icon column: where a row's first drawing is centered (an icon, a mark, a chevron, a file's icon) | 22 wide, 7 in from the card's inner edge |
| The name: where a row's words start | 6 after the icon column, so 35 in |
| The end columns: where what can be pressed at a row's right end is centered (a band's buttons, a row's own, a count, a dot, a small card's arrows) | 22 wide, the last 7 in from the card's inner edge at the right, each one before it 28 further in |
| A band, the head of a card | 36 tall, so its icon has the same 7 of air over and under it as before it |
| A row's plate, lit or hovered | 4 in from the card at either side, its own padding putting its icon in the column |
| A level deeper in a tree | 16 |

- **The air is one measure.** The 7 before an icon column is the air over and under the band's icon and after the last end column, so a card's head breathes the same on three sides, and a card at the foot that names the same thing (a switch of what is shown) puts its icon exactly under the head's. Moving one element in to line it up with another breaks this: the grid moves everything, or nothing.
- **What has no icon stands in the name's column.** A note in a tree of folders has no icon; its name stands where a folder's icon does, so a folder's icon and a note's name start on one line. A tree of folders that keeps a chevron puts the chevron in the icon column and the folder's icon in the name's.
- **A tab between views of a card** (Notes and Assets) is a row of tabs under the band, each its icon in the icon column and its word after it, the open one in the foreground's ink, semibold, and a line of the accent, 2 tall, on the row's hairline under the open one's icon and word, which slides to the other at a press. Each tab is as wide as its word in the open weight, measured with the text system as the frame is built, so a press moves no tab in any language. What belongs to one view stands in the end columns of that row and is pale and deaf in the other (Controls, A control that does not apply). A segmented control is for a setting; tabs are for what a card shows.
- **A band carries what acts on the whole card**, in its end columns: in a tree, Collapse All alone, the same in every product's band. A band's button is a 22 plate that lights in the sidebar's accent shade under the pointer; while it can do nothing (no folder open) it stands at 0.45 and takes no press and no hover, its tip there either way.
- **No hover inside a hover.** A row lights under the pointer, so a button on that row (a folder's New Note, shown while the pointer is on the row) has no plate of its own: its icon goes from the muted ink to the foreground's. A plate lit on a lit row read as two layers of hover. A button on a ground that does not light (a band, a tab row) keeps its plate.
- **A sidebar for a finger** (an iPhone, an iPad) keeps its own measures, a hand's, and is not on this grid.

### The settings

The settings are a window of their own, as the Mac's own settings are, opened by ⌘, the app menu's Settings…, a gear, a menu bar app's item, and any other way in; opened again, the window comes forward on the section asked for. A rail of sections at the left, the section's page at the right, the section's name standing in the window's top level with the traffic lights, both fading in as the section changes. No close button: the window closes as any window does, and with the main window where there is one. Its top and the rail's empty room drag it. Tried and dropped: the settings as a sheet over the main window, which covered what it set.

The window opens at 860 by 600 in every product, whatever its sections, so the studio's windows are one size. The width is what a row of five tiles needs to show each face's name whole (JetBrains Mono, IBM Plex Sans, a custom face's name beside its mark): at 820 the longest names were cut. It is never narrower than that, since its rows are laid out for that width (narrower, names broke mid-word), and goes down to 460 tall, where the page scrolls. Every section fits without scrolling (Rules): a section that would not is split, and two that read as one are merged (Updates goes into About).

| Part | Size |
|---|---|
| The rail | 190 wide; its rows start under the traffic lights; a row a section, 30 tall, an icon and a name, the chosen one on a plate |
| The page's margin | 36 at either side |
| The top band | 52 tall; the section's name 15 semibold |
| Groups | 18 apart |
| A group's name | 12 semibold in the muted ink, 6 over its card, in line with the rows' names (14 in from the card's edge) |
| A card | rounded 12, a hairline edge in the border's color, the card's ground (The neutrals); rows parted by the same hairline; 14 of padding in place of rows when it holds tiles or ticks |
| A row | at least 46 tall, 14 in at either side, 8 above and below; its name 13; its line 11.5 on 15 in the muted ink; its control at the right |
| A control | 28 tall, its text 12.5; the widest 336 (`CONTROL_W`): a field of 160 and two pills of 80, or a field and one pill filling the rest |
| A switch | 36 by 20, its knob 16; the track the switch color off and the accent on, both over a moment |

- The rail stands on the muted shade at half in the light appearance and the sidebar's in the dark. A section with something waiting (an update, a permission not given) wears a dot in the accent on its rail row. The gear that opens the settings, in a sidebar's foot or on the strip, wears the same dot at its top right while a newer version waits, so an update is seen with the settings shut, coming and going in motion (`waiting_dot`). A menu bar app has no gear.
- What belongs to a whole group (a lane's switch, whose sessions are shown) stands at the group's name's right, in line with the controls.
- What a row says of itself later (a key not taken, a guide) folds open under it, across the card, in motion.
- A row that paints its own ground (the one in use, washed with the accent) rounds it where it meets the card's corners.
- An accent's swatches are discs of one size, the chosen one marked by a ring inside it in the card's ground, its name the row's line.
- A new row is made with `line` in a `group` (`settings.rs`), or with `line_noted` where a press leaves a note beside its name, never laid out by hand.
- **One state, two windows.** The settings window draws the main view's own state, so every listener is the main view's and a change shows in both windows at once. A list or a menu opened in it is drawn in it, and a field made for it is made with it, since an input watches the window it was made in.
- **The last section, About, is the same in every product.** A card holds the title card, set as a film's first one is: "Alkaline Software presents" at 14 points, the studio a link; the app's icon at 88; its name at 42 in the name's face and the accent; the version at 12.5 in the muted ink. The icon and the name each open the source, as the GitHub pill does, and dim to 0.82 under the pointer: they are what a person clicks first. Under the card, pills to the source (GitHub) and the release's notes, with one to the product's site first where it has a site (`SITE` in `settings.rs`), and no pill to a site it does not have. Then, a little further down, the updates: a card of two rows, Updates and Check automatically, with no line under either. Updates is one button, as wide as its longest words in every language, and a note beside the row's name (`line_noted`). The button says "Check for updates"; "Checking…", pale and with no press, while it runs; "Update to x", primary, once a newer version waits; and "Updating…", pale and with no press, while it downloads and installs. After a check it says "Check for updates" again. The note says "Up to date." after a check the person asked for, "Could not reach GitHub." when one failed (the reason in its tooltip), "The update did not go through: …" when an install failed, and "Release notes", a link to the new release's page in the muted ink, underlined, in the accent's link shade under the pointer, when a version waits and nothing else is said. Each stands six seconds from when it is first drawn and fades. "Downloading… n%" and then "Installing… <App> restarts by itself." stay while the update runs. A note cut to the room there is has its whole words in its tooltip. The daily check says only that GitHub could not be reached, so a failure is known without a press; a version it finds is on the button and the rail's dot. What a check found was once a line under the row's name, which grew the card at every press, and then the button's own words, which stayed until the next press. The studio is the only name About gives: a sentence naming its owners stood under the card and was taken out. No gradients.
- **A name has two forms on About.** A product with a Japanese name shows its English name and its kanji side by side, the kanji after the name in a Mincho at 0.78 of its size, in the accent (`KANJI` in `settings.rs`, `widgets::kanji`). A product with an English name shows English alone. The kanji is on About alone: in a sidebar's top it crowded the strip, and with the app's icon beside it the name ran under the strip's buttons.

### Controls

- **A button** is a pill with an icon before its word (`choice_pill`), in one of three kinds (`Press`): quiet, the default, for one of several and for the way out; primary, filled with the accent, for the one thing a page waits on (Allow, Update to x); danger, for what cannot be taken back (Remove, Delete All), which asks once more where much is lost. On a strip or a foot line it is the smaller pill (`small_pill`). Every choice on a card that asks something is one, and so is every new button. The toolkit's `Button` is used only for a button that is an icon alone (a sheet's close); with a label it is never used, since its outline style sets its own ink under the pointer and turned a danger's red black.
- **A switch** is for on or off, at a press anywhere on it. It took the place of two words as a choice, On in green and Off in red.
- **A segmented control** is for a choice among a few: a muted track, the choice on a raised plate that slides from the old choice to the new. The three looks in Appearance have an icon each.
- **A list of many** drops down from a pill, from under it and at least as wide as it (`Menus::show_under`, `widgets::anchor`), never from where the pointer pressed, so the list stands in one place whatever part of the pill was pressed; the one list that opens downward only is the one at a page's foot. The toolkit's popover has no way out but at once, so the list is the product's own.
- **A second press closes it.** The control that opened a list or a menu puts it away when pressed again, whatever opens: a pill's list, a tile's, a button's menu, a list with a search field. `widgets::press_off` under the card does it: the press off the card closes it and stops there, so the control never hears it. Never close a list with `on_mouse_down_out`: the press goes on to the control, whose click opens the list again at the release, and the person sees a list that will not shut. Checked by a probe: the control pressed three times, and the list open, shut and open.
- **A menu a button opens** (a More, a file's actions) drops from under the button the same way, its right edge at the button's for one at the window's right; the button is lit only while its own menu is open, not while the same menu stands open from a row. Escape puts the menu away first, and the sheet it dropped from at the next.
- **A control that does not apply** is dimmed in its place, never taken out, and takes no press (`widgets::dimmed`): a layer over it occludes, since an element's own `occlude` hides only what was drawn before it, never its children; a dimmed pill that occluded itself still opened its list.
- **A tick** is for a list of many on or off, where a switch a row would be too much.
- **A field** sits in a wrapper that tracks the focus and carries the text role, so keys and assistive apps reach it. A field that grows with what is typed changes the page's length: a long text scrolls inside itself at a height the page leaves it.
- **A hover's label** is the toolkit's managed tooltip, which comes in and slides to the next element on the row, never the plain tooltip that jumps in and out; a row with both read as two kinds of control.
- **A scroller**, every one, has the toolkit's bar and keeps its own gesture (Scrollers).
- **A notice** (something refused, a model to download first) takes no room from the page: it stands in room the window has in every state (the top bar between the section's name and its right end), or hangs over the page as a pill that pushes nothing. It goes after eight seconds or at a click, fading in and out over a moment, errors too; a note beside a row's name, an answer to the press beside it, goes after six. It is two lines at most, the whole of it in its tooltip. Opened down from the section's title, it pushed the page down at the press that asked for it (A press moves nothing).
- **A sheet over the window** (a list to edit, a history, a rename) is smaller than the window both ways, on a scrim any click or Escape puts away, rising in as it fades in and fading out where it was. The sheet occludes and its scrim does not (The pointer): a press in the sheet let go outside it does not close it, and the page beside the sheet still answers the pointer's hover.
- **One menu for one thing.** A thing's right-click menu (a vault, a folder, a note) is the same wherever the thing shows, in every window: its head, its switch, a tile, a block in a list, a rail. Two menus for one thing, each with a part of the other's, read as two things.
- **A menu** at a right click is the product's own card at the pointer, kept inside the window, over a clear sheet any click or Escape puts away: each choice with an icon before its words, choices of one kind together with a line between the groups (what opens the thing, what it gives the clipboard, what changes it), the card as wide as its longest choice and no wider, so the room at its right is the room at its left. A text input offers Cut, Copy, Paste and Select All the same way, each with its icon. A place that draws only its own menu asks `Menus::drawn` whose the one drawn now is, never `open` and `gone` apart: the one gone is kept long after it went, and asked apart, once one window's menu had closed that window drew every later menu, another window's right click standing in both (Onyx, then Toki).
- **A key** shown anywhere is on a cap (Icons in the window).

### The pointer

What the pointer is over is what it hovers, and only that (Rules, Only what is on top answers the pointer). gpui hit-tests the pointer against the hitboxes of a frame from the last drawn down: an element that occludes (`.occlude()`, `HitboxBehavior::BlockMouse`) takes the pointer, and nothing drawn before it under that point is hovered. Its own hover styles (`.hover`, `on_hover`, `group_hover`), its tooltips and its cursors follow that test, and need nothing more. Three things do not.

- **A scrim that occludes the window** takes the pointer from everything beside its card. The layer under a sheet's, a menu's or a list's card is `widgets::press_off`: a press off the card, either button, puts the card away and stops there, so nothing under it is pressed, and it takes no hover. The card occludes; the layer does not. A full-window viewer of one thing (a picture over the whole window) is the card and occludes the window.
- **A listener that reads the pointer's place, or a press's** (`window.on_mouse_event` for a move, `window.mouse_position()`, `bounds.contains(position)`) hears every move in the window, whatever is drawn over it. A hover it sets goes only where a hitbox of its own is hovered: `hitbox.is_hovered(window)`, else it is cleared. An element that draws pieces of its own over its area (a canvas with frames laid in it) lays a hitbox over its whole room after them that blocks nothing: it is hovered where nothing foreign occludes, its own pieces included, so a card over it hides it and its own pieces do not. A drag already begun follows the pointer anywhere; only a hover is gated. The toolkit's scrollbar was one of these, and lit its bar under a sheet.
- **A hover kept as state** (a row the pointer is on, a link to underline) set by `on_mouse_move` is cleared by `on_hover(false)`: a move listener on an element hears only moves over it, so the pointer carried onto a card over it never told it to let go.

Checked by a probe: a sheet open over a page, the pointer moved onto the sheet over something of the page that answers a hover (a picture's bar, a row, a link), and then beside the sheet onto the same thing; it lights the second time and not the first. A menu open, the same with a row under the menu and one beside it.

### Scrollers

Every scroller in the window, now and later (a list, a box, a card, a menu, a page), has the same bar and keeps its own gesture.

- **The bar** is the toolkit's `vertical_scrollbar` on the scroller's handle, from the vendored `scrollbar.rs`, and nothing else: no scroller goes without one and none draws its own. It shows while the scroller moves, stays one second after the last movement and fades over half a second. Off a Mac its thumb keeps its length at the ends, and on Windows it is a thin line until the pointer is on it (`docs/platforms.md`).
- **A gesture belongs to the scroller it began in, its momentum included.** macOS goes on sending wheel events after the finger lifts, addressed to wherever the pointer is by then, and gpui hands each to the scroller under it; a momentum event is only `Moved`, so a flick in one pane followed by a move to another scrolled the second. A router runs in the capture phase (`Scrollers::route` in `scroll.rs`, from a raw listener a zero-size `canvas` registers at paint, before any scroller), and the scroller under the pointer at the gesture's `Started` phase, or at the first event after a short gap (a mouse wheel sends no phases), owns it. An event that lands anywhere else is applied to the owner and stopped. At the owner's edge the gesture stops; it never passes to the scroller around it.
- **A scroller names itself to the router** as it is drawn (`Scrollers::name`): a pane beside another, a box inside a page, a list on a sheet or a menu over the window. Of those under the pointer with something to scroll, the one drawn last is on top and takes the gesture. A scroller that does neither leaks: a flick in it scrolls whatever the pointer reaches next.
- **Anything that takes the wheel is a scroller to the router**, not only a list with a `ScrollHandle`. A place that scrolls by a count of its own (a terminal's rows back, a code editor that keeps its own offset, a canvas) names where it is and what moves it (`Scrollers::name_own`) and owns a gesture begun over it as a handle's scroller does: while the pointer stays on it the wheel is its own listener's, and carried off it each event is handed to what moves it (`Route::Give`) and stopped. Each of these was missed once in turn, because it has no handle to name, and its momentum scrolled the pane beside it.
- **A gesture begun over nothing that scrolls** (a toolbar, a path bar, a margin, a short page with nothing to move) moves no scroller it is carried onto: the router stops it over every named scroller. Let through, a flick that ended on the toolbar went on into the page under it. What is not named, a sideways strip, still has the events over it.
- **Each window has its own router.** A second window (a note hung from the menu bar, a palette of its own) keeps its own `Scrollers` and its own capture listener, and a view that names itself (a frame in a note) names itself to the router of the window drawing it, which that window sets as it begins to draw. With one router for the app, a view drawn in the second window named itself into the first window's list, at the second window's coordinates.
- **Checked by a carried flick.** Every new scroller, and every new pane that takes the wheel, is probed with a gesture that begins in it and whose momentum ends over its neighbor, and one the other way: the one it began in moves and the neighbor does not. A wheel turned over a scroller alone shows nothing of this.
- **A scroller inside a scroller** (a tool call's body in a conversation) is chained: a stroke that begins at its edge going outward is the outer one's, and one that moved the inner stays with it. The template's router does not chain; a product that nests scrollers adds it there.
- **A sideways scroller** (a strip of tabs) is not named: a sideways flick moves nothing else. What runs past its edge fades into the ground (Motion).
- **A scroll a click starts** glides (Motion), never jumps.
- Rows inside a scrolling flex column go in a column of their own and never shrink: as direct children each gave up height once the list was longer than its room, and the spacing changed at a click.

### What the window remembers

Its bounds, the sidebar and its width, the open tabs and the active one, the open folders, the panels: written when any of that changes (bounds at most every two seconds), at quit, and when the window's close button closes it (on Windows and Linux closing the window ends the app without a quit's save). The bounds are reused only when their center is still on a screen, and are what `window_bounds()` says, never `bounds()` (`docs/platforms.md`, Windows). The page is saved but not restored: a launch opens on the first page. Scroll positions are not saved.

## The menu bar

For a product that lives in the menu bar, and for one with a window of its own that also has an item there.

- **A menu bar app**, one that lives there, has `LSUIElement` in every bundle and asks the system to stay in the menu bar at launch, because gpui makes every app a regular one as it starts. While its window is open it is a regular app: in the Dock and ⌘-Tab, with its own menus. Otherwise its window, once another app was in front, stood under that app's windows with no way back to it but the menu bar.
- **The item** is at the menu bar's right: a template image that says what the product is at a glance (The app icon, The menu bar's image), 18 pt, drawn at 1x and 2x, which the system tints for the light bar, the dark one and the highlighted state. Where two parts of it cross, the one behind is cut back by a gap (an SVG mask), since one ink merges what overlaps; a state the item shows (a window open from it) is the same drawing turned inside out, what was solid cut and what was cut solid, so the item changes and nothing in it moves.
- **A left click opens the settings** where they were left; a right click, or Control and a click, shows the menu. The person can swap the two clicks and can hide the item; both change at once. Opened again from Finder or Spotlight while running, the app shows the settings, which is the way back with the item hidden. The system says it was opened again only to an app it sees with no window open (gpui's `on_reopen` hears it only then), so a window of the app's own drawn over everything (a footprint, a frame round the screen) is ordered out once it has faded, never kept ordered in at no opacity: kept there, the app opened again showed nothing, and a person with the item hidden had no way back.
- **The menu is the system's own**, never one drawn by the app: the settings' sections in the rail's order with the rail's icons, a line between the sections and Updates and About, another before Quit. The item has no menu set on it, or the system would show it for either click: the button sends both clicks to a target, which opens the settings or sets the menu, clicks the button and takes the menu off again once it closes.
- **Its icons are the window's Tabler SVGs** rendered at one and two pixels a point into template images, so the system tints them for the light, the dark and the highlighted line. An app built on the macOS 27 SDK has its menus' images hidden unless each item asks for its own (`preferredImageVisibility`); without that the menu shows names alone.
- **The menu is named again** when the window's language changes.
- **Launch at login** is the system's to keep (`SMAppService`): read from the system when the window opens or comes back, never written to the settings. The person may turn it off in Login Items. A refusal sets the switch back and passes as a press's note does (Rules, A press moves nothing).
- **Permissions** are asked when the person presses Allow, never on a timer, each row saying whether it is given and the one thing to do when it is not. When the system's question or System Settings are done, the settings come back in front, where the next permission is. Whether a permission is given is whether the thing it allows can be done (the tap made), tried after the press and at each change the system reports: `AXIsProcessTrusted` answers a running process with its launch-time value. For Accessibility, Allow first forgets the entry the system keeps for the app (`tccutil reset`): the system binds a grant to the signature, and an entry made for an earlier copy signed otherwise shows as on and counts for nothing.
- **A product with a window of its own may also have an item**, as a quick way in (a note at hand, a capture). It keeps its Dock icon and has no `LSUIElement`: the item is a way in, not its home, and with its window shut it stays in the Dock and ⌘-Tab. A left click on the item shows what it is for; a right click, or Control and a click, the system's menu (open the window, Settings…, Check for Updates…, Quit). What the menu asks of the main window opens that window first when it is shut.
- **A window hung from the item** is gpui's pop-up panel, which does not make the app the one in front, so the product's other windows stay where they were under the other apps. It floats at the floating level, not the pop-up menu's it is made at: an input method's list of candidates sits at that level or under it and showed behind the window. It is made borderless, with a clear ground under the toolkit's root: gpui's panel is titled, and the system drew a titled window's rim and a square shadow round the whole window, the arrow's strip too, while the root laid the theme's ground over it. Borderless and clear, the card and the arrow are its shape and the system's shadow follows them. A new style mask rebuilds the window's frame and makes the window its own first responder, so the toolkit's view is made the first responder again after it, or a click still lands and no key does. It hangs under the item by an arrow, centered on it and kept 8 in from the screen's sides, the arrow moving along its top to stay under the item; the item's place is its button's window frame, in AppKit's points from the first screen's bottom left, turned to gpui's from the display's top left. It comes and goes as a menu does. It goes when another window or app takes the keyboard (what it holds written first), unless it is pinned, and the click on the item that took the keyboard is not taken as a second click that opens it again. It is opened, focused and closed a moment later, never inside the update of the view it draws: gpui draws a window as it opens it, and a view drawn while it is being updated panics.
- **A window hung from the item stays on the desktop it was opened on**, over every app there and over a full screen app (`FullScreenAuxiliary` alone, never gpui's pop-up `CanJoinAllSpaces`), and goes once the person has moved to another desktop, pinned or not: the system's `NSWorkspaceActiveSpaceDidChangeNotification` says the move is done, after its motion, and the window is put away then. On every desktop, a pinned card came along to each one (Toki, December 21, 2026).
- **What opens over a main window is a part of it**: a pop-up made from the main window (a thing's details, an editor) is its child window (`addChildWindow`), at its level and on its desktop, behind another app's window with it. Made as the item's window is, it floated over every app and on every desktop (Toki, December 21, 2026).
- **An item a menu bar manager pushed off the screen is put back.** The system keeps an item's place in the app's own defaults under the item's autosave name, so an item hidden once stays out of sight at every launch. When the item's window is on no screen, the item is made again after its preferred position is written to a place in sight; this is checked once the bar has settled after launch, before its window opens, and when the app is opened again.
- **Something the app shows over every other app** (a pill while listening) is a borderless non-activating panel that ignores the pointer, so the app in front keeps the keyboard.

## Motion

Nothing in a window or on a page appears or disappears from one frame to the next. What follows is each pattern in use; a new thing takes the pattern its neighbors use, and a change that needs a new pattern writes it into the product's own doc, and here for the next product.

### Timing

Every motion eases with gpui's `ease_out_quint`; on the web the same curve is `cubic-bezier(0.23, 1, 0.32, 1)`.

| What | ms |
|---|---|
| A menu or a list coming in | 140 |
| A menu or a list going out | 110 |
| A hover's label, a link's color (web) | 160 |
| A hover's ground, a link's color, a tile's edge, in and out (window) | 180 |
| What a press turns on or off: a tab's wash, a section's plate, a chosen tile | 180 to 200 |
| A fold, a row that comes or goes, something small that is there or is not, a panel's width, a sidebar's folder | 200 |
| A tab, a floating sidebar, a segmented control's plate, a sheet rising in | 220 |
| A page's content fading and rising in (window) | 240 |
| A page's content fading in (web) | 400 |
| A note a press left: coming, and going after six seconds (`passing`) | 400, 400 |
| A scrollbar: stays after the last movement, then fades | 1000, then 500 |

A fade's curve must fit its length: a curve made for a longer fade held the scrollbar at full strength and then cut it.

### Three rules of every pattern

- **The first sight plays nothing.** A folder drawn for the first time, a fold first seen, the window's first draw: nothing moves. A change is played once, from when it changed (a menu's first draw, a presence's change, the new choice of a segmented control), so a control drawn again later does not play its change over.
- **Going is drawn from what it last showed.** What was closed is kept for the moment of its going (the menu, the card, the row, the line's last words) and drawn once more, taking no click meanwhile.
- **The room moves with the thing.** The gap under a card, the air over a line, the column's gap around a fold are inside what opens and closes, so what is around it slides and does not jump. A column's gap outlives a box shut to nothing.

### The patterns

- **A hover and a press.** gpui's `hover` and `group_hover` styles are there or not from one frame to the next, so no product uses them. An element that lights under the pointer lays `widgets::hover_layer(key)` among its children (absolute, an id of its own, a hover listener that takes no press and blocks nothing, so an element whose one hover listener is its tooltip's has it too) and colors itself by `widgets::lit(key)`, which runs from wherever it stood to 0 or 1 over 180 ms, so a pointer passing over turns back with no jump. Where the pointer's wash and a chosen state color the same ground (a tab, a section's row), the two are one ground: a press takes the one into the other. Toki's tab blinked at its press before: its hover wash fell away a frame before its chosen wash rose. What a press turns on or off fades by `Motion::amount`, or `widgets::chosen` in a helper with no view; words a plate leaves go quiet as it goes. `widgets::mix` takes one color to another through how they cover what is under them, so a half clear ink and a whole one meet with nothing darker between them. A window that opens forgets what lit in it last (`widgets::forget_hovers`), and so does a menu that opens.
- **A menu or a list over the window** comes in rising a few pixels into place as it fades in, and goes out fading where it was.
- **A sheet over the window** rises as it fades in and fades out where it was. Something that lies over the window with no way out of its own (a rename, a lightbox, a question) fades in once each time it appears and goes at once.
- **A choice that moves** (a segmented control, a strip's buttons, a row of tabs): one plate slides from the old to the new, placed by sum and never measured, on the same clock the row's widths use so it keeps its tab while they move. Between two tracks a plate fades out of one and into the other: a plate does not leave its track.
- **A switch**: the knob slides as the track fills with the accent.
- **A fold** (what opens under a row, a tool call's body, a thought): the box's height runs up from nothing and back, the content fading with it. The content keeps its own height, cut by the box, and says how tall it is as it is drawn.
- **A card whose height is its content's** measures itself as it is drawn and takes no room until that is known. Held by its foot, it opens up from the end and closes back to it.
- **A panel at a conversation's side**: its width opens and closes. One put away for want of room goes the same way, through the call its button makes, never by its flag alone, which left the button lit and the panel gone between two frames.
- **A sidebar folds to its rail**, and comes back from it, whoever asked: its button, the key, a window dragged narrower, a panel that needed its room. **Only what the two states share moves; everything else stays where it is and fades.** One eased clock (`side_t`, from 0, the rail, to 1, the sidebar, over 220 ms) draws all of it, at every frame, and nothing in it is an element's own animation, because the card's left edge, the lights and the buttons all stand by the same number:
  - **The traffic lights** go from a row to a column and back, each on a straight line from its place in one to its place in the other, so part way they stand on a slant. They are the system's own buttons, moved (`sys::fold_lights`), and the system puts them back in their row at a resize, a change of the key window or of the appearance, and more: each is watched and placed again whenever anything moves it, and the title bar that holds them is made as tall as the column, since a button outside it takes no click. In full screen they are the system's.
  - **The strip's two buttons**, the sidebar's and the search, go with them, each on its own straight line to its place under the lights, growing from 26 to 36 and their icons from 16 to 18 as they go. They are drawn once, over the window, and are in neither the sidebar nor the rail: two copies, one fading as the other came, read as a blink, and the button a person has just pressed is the one thing that must not leave the pointer by a jump. Their tips go from under them to their right half way.
  - **The sidebar** keeps its own width and its place while the room it has in the row grows, the card's edge passing over it, and fades in over the last five eighths of the way. Tried and dropped: sliding it, which dragged every word of it sideways past the buttons, which were going the other way.
  - **The rail** fades out over the first five eighths, so the two are never both read. The person's picture is in both and goes with each.
  - **The card's left edge** waits at the rail's until the sidebar's room is past it, so the page is never wider than it ends.
  - A press while it moves turns it back from where it has got. Over a scrim in a narrow window, where the sidebar is a drawer, it slides whole and the scrim fades, and the lights stay in their row. Not played: a drag of its own edge.

  Looked at part way and not only at its ends: the template's probe holds it there (`STARTER_GO=sidebar=0.5`).
- **A row that comes or goes in a list**: one that was not there grows in; one that is no longer is drawn a moment more where it stood, shrinking. A row that only changes place is not moved in motion.
- **Something small that is there or is not** (a bar beside a row, a line under a group, an arrow at a strip's end): `Motion::presence`, asked at every draw, which plays a change and not the first sight, and `Motion::amount`, how far in it stands while it moves. Something whose room stays runs only its opacity.
- **A line under a conversation** (the agent at work, waiting, a card left behind) opens up from the composer and closes back, the air over it part of what moves, keyed by the session so a change of tab plays nothing.
- **A bar in the flow** (a find bar): its height opens with what is under it moving.
- **A scroll a click starts** (an arrow, "Show", "New messages") runs from where the scroller is, a share of what is left each frame, so it slows onto the place. Never a jump straight to it.
- **What runs past an edge of a sideways scroller** fades into the ground there, and the fade comes and goes with there being more that way. What is cut says so and can be reached.
- **Each page's content fades in** when it arrives, keyed on the page; a section's name fades with its page; a window changing its language fades into the new one.
- **A notice** fades in where it stands and fades out after eight seconds; nothing around it moves. A note beside a row's name does the same after six (`passing`).
- **A card on a site rises** as it comes into view, once; a figure winds under the pointer and follows on a spring, a little past and back, and goes to rest when the pointer leaves, asking for a frame only while it moves.

### How a motion is drawn

So that it never blinks (Rules, A motion keeps no id). A thing that comes and goes asks `Motion::amount(key, on, cx)` at every draw: how far in it stands while it moves, eased, from 0 to 1, and nothing at rest; the first sight plays nothing. That value goes on the thing itself (`opacity`, `h`, `top`) or on a box with no id around it, and `widgets::next_frame()` goes in it while the value is there, so the window keeps drawing until the motion is done; `next_frame` asks for the next frame the way `with_animation` does, and asks for nothing once it is not drawn. A motion with a clock of its own reads that clock the same way: a menu from its first draw (`Menu::born`) and its close (`Menus::gone`), a language from when it was chosen (`Shell::lang_at`). At rest the box is left out or drawn plain: with no id, whether it is there changes nothing inside.

Wrong, and both blink: `match moving { Some(..) => el.with_animation(id, ..), None => el }`, which gives everything inside new ids as the motion ends; and an id that carries the state (`format!("{key}-{open}")`, `(key, serial)` around rows), which does it as the motion starts. To check one, print its value at each frame through the change and after it: it runs once from where it was to where it goes and stays there, and nothing asks for frames once it is still.

### No pause at the end

A motion runs into its place and stops there. A crawl, a hesitation or a second step in the last frames is a bug, and every new animation has had one until it was looked for. What made them:

- **A box whose width went under its padding.** Layout keeps padding and border as a floor, so the last pixels closed at a crawl. Scale the padding with the width.
- **A term clamped at zero** (`.max(px(0.))`) while the others still ran, so the sum changed slope near the end. Every term of what the element takes up (width, padding, the gap with it, a margin) goes to its end in proportion to the one eased clock.
- **A gap or margin outside the box** that outlives it.
- **Neighbors that make room only once the element is gone**: a second move after the first. They start when it does.

**Never an animation of no length.** gpui divides by the length to know how far one is, and the debug build stops on a value that is not finite: `Animation::new(Duration::ZERO)` took the app down. An element that animates only sometimes keeps a real length and does nothing in its closure when nothing moves.

### Frames

The window is one view, and gpui lays out and paints the whole of a view at every frame it draws. Whatever moves costs the window whole, at the rate it asks.

- **The window's clock** (`ambient.rs`). What moves for as long as something works (a mark turning, dots, a spinner) is drawn where the clock stands (`ambient::phase`), and while one was drawn the window asks for the next step after the frame: about 30 a second, 20 while another app is in use. Never `Animation::repeat` for it: that asks for every frame the display has, and a mark of 14 points turning held a window at 60 frames a second, a fifth of a core and as much again of the window server's, for as long as it turned. A transition (a fold, a card coming up) still asks for every frame while it runs, and is over in a moment. A small window of its own that moves while a long job runs, such as a pill at the screen's top, keeps to about 30 a second too: at the display's rate it cost twice as much, in the app and in the window server alike.
- **Views the window keeps** (`AnyView::cached`): a long list, a sidebar, a document as it reads. A frame that changes nothing in one replays its last layout and paint. What it is drawn from must reach it: gpui draws a kept view afresh only when it or something drawn in it notifies, never when the view around it does. It keeps the opacity it was painted at, so one painted during a fade stays faint unless it is drawn afresh at every frame of the fade.
- **A frame that is not a change** (a cursor's blink) goes through the clock's view, which draws the window and tells the main view nothing.
- **Nothing slow is asked while a frame is built.** A hover draws the window whole, so whatever `render` calls runs at every hover. What the system has is asked once and kept: listing every installed face takes about a tenth of a second on a Mac with many fonts, and asked at every draw it held each frame that long, 105 ms against 2. The faces are found at launch (`fonts::install`), each asked for by its family's name (`sys::has_font_family`, under a millisecond for several): the list took 120 ms of every launch, and everything after it waited. A list of every family is made only where one is shown (a Custom tile's list). The native window is told its ground only when it changed (`sys::set_window_ground`). Nothing reads the disk or waits on the system at a draw. An event tap on the main run loop waits with the frame, and every key and click on the Mac waits with it.
- **A clock runs only while it has something to move.** A timer that ticks for the life of a window wakes the main thread at every tick whether or not anything moves. The toolkit's notifications ticked every 50 ms in every window, from its `Root`, in windows that never show a notification: twenty wakeups a second for as long as a window was open. They tick only from a notification's arrival to its going (`vendor/gpui-component/UPSTREAM.md`). A clock of the product's own starts with what it moves and stops with it.
- **What the system announces is heard, never polled.** A change the system tells of comes when it happens, and a check on a clock is late by up to its interval and wakes at every turn for a change that comes once a day: a new day (`NSCalendarDayChangedNotification`, which also comes at waking when the day changed in sleep), a time zone (`NSSystemTimeZoneDidChangeNotification`), a move to another desktop (`NSWorkspaceActiveSpaceDidChangeNotification`), a change to the calendar's store (`EKEventStoreChangedNotification`). Toki asked the clock every 30 seconds whether the day had changed: 2,880 wakeups a day, and still up to 30 seconds late (December 21, 2026).
- **The main thread never waits.** Frames, events and whatever hangs on its run loop stand still behind it. What can wait goes to a thread of its own: a lock a model holds for all of a run (a timer that only means to look at it waits for the run), a large file deleted, a sound played. Quit is the one exception: what must be let go before the process exits is waited for.
- **A motion runs on the clock, so a held thread is a motion lost.** Its first frame is drawn at nothing and, after a wait longer than the motion, the next at its end: it appears whole, and nothing says so. Look for a wait that comes and goes. A sound's `play` waits for the sound output to wake, about 450 ms once it has been quiet for a few seconds and about 10 while it is awake, so the motion was right when tried twice running and lost after a pause. What came after such a wait may lean on it unawares: a microphone opened a moment after a chime, so as not to hear it, is counted from when the chime began, which the sound's thread says, not from when it was asked for.
- **A list that grows with use draws what is in view.** A history, a log, anything added to for as long as the product is used: it costs nothing on the first day, and every row at every hover after a year, 33 ms a frame at 300 rows and 274 at 2,000. The rows near the box are drawn, with a margin for a fast scroll, and those above and below stand as one empty box each, so the list keeps its length and the scroll its place. Rows of one height are a sum. Rows whose height depends on their words, in a box of one width, are all drawn once to learn it, and again when the list changes. No box around a row for the sake of measuring it: that level of layout made the first draw half as long again.

### Left as they are, on purpose

A page's content changing (the content is the thing, and a cross-fade of two long lists is a blur); text arriving in a live reply; a row changing place in a list when its content is written to; a drag of a sidebar's edge. On the web, nothing moves for someone who asked the system for less motion.

### Traps

- A hover style that changes the text's color is set whatever state the element is in, never under a `when`: gpui keeps the "over" flag only while a hover style is set, and a segment came back to rest lit.
- A measuring `canvas` laid over an element is `.absolute().inset_0()`; with `.size_full()` alone it stands after the element in the flow.
- A wrapper that clips a track let out with its tab has no id (Rules, A motion keeps no id): an animation's box, taken off once the track was out, made the plate under it a new element, and the plate played its move again.
- gpui holds an inactive window's animations to 30 frames a second to save energy. A window that animates while never active (a list over every other app, which must not take the keyboard from the app in front) opts out with `inactive_frame_interval: None` on its `WindowOptions`; at 30 a 150 ms slide was a jump with one smeared frame.
- `ease_out_quint` over a short slide is a jump: over 150 ms it does most of the travel in its first 40. A short motion of a plate takes a cubic ease, and words whose color changes with it take the color only as far as the plate covers them.
- A border is inside the box. A scroller given exactly its rows' room overflows by its hairline, and `scroll_to_item` then nudges the whole list by that much at the first and last row: count the edge in the height.
- A transition is placed by time, its start against now (gpui's `with_animation`, or `Motion::amount` and a clock of the product's own, with `widgets::next_frame`), never moved a step at each frame drawn: a list did that first and the slide was rough. A motion that repeats runs on the window's clock (Frames).
- A sheet on a scrim that closes at a click occludes (`.occlude()` on the sheet, not only on the scrim): gpui counts a click where the press and the release are both in an element's bounds, and a scrim's bounds take its sheet in, so a press in the sheet let go outside it closed the sheet.
- A click the window swallows ends the toolkit's text drag (`swallow_click`): the selection layer begins a drag on every left press and ends it on the release, and a handler that stops the release leaves every later move extending a selection.

## Languages

For a product used in many languages.

- The window speaks English, Chinese (Simplified and Traditional, told apart by script or region), Japanese, Korean, French, German and Spanish, and follows the system by default: the first of its preferred languages the product has, else English.
- Only the window's own words change. What another program says (an agent, git, the system), names, paths and keys stay as they are, and so do the AI era's terms in every language: model, agent, subagent, token, prompt, context, mode, effort, thinking, tool call, MCP, hook, skill, plugin. A label that is the term is the English ("Model"), and a translated sentence holds the English word ("切换 model"), never 模型 or Kontext. Older words (session, file, branch, terminal) are translated.
- A sentence is never built from translated pieces: one sentence is one phrase, its values in named blanks.
- English is the key. A phrase is written in the code in English inside `t("…")`, with blanks for what varies and a plural form where a count is said, and one table holds its other languages. A sentence with links in it is woven from its translation, so each language puts the links where its order wants them. A test fails on a phrase asked for and not in the table, one in the table no longer asked for, a language missing, or a blank that differs from the English.
- On a Mac the choice is the app's own `AppleLanguages`, the setting System Settings writes, so the two are one, and the bundle declares its languages so the system offers them. The system's questions (the microphone's) are asked in the chosen language.
- A language is chosen from a list at the right of the first section's title: System first, then each by its flag and letters.
- French and German run longest: a control holds them by growing to its word, never by a width its English fits. Check a change in French, German and Chinese.
- A choice takes at once: the words are read from the table at every phrase, the menus are made again, and the settings window fades into the new language.

## Checking

Shoot every state a change touches, in both appearances and in a narrow window, and look at it whole and close up (each product's `docs/probing.md` says how to drive its window from a script). Every press is shot before and after, at the same size, and the two compared pixel by pixel (`scripts/press-diff.R`): what differs must sit inside the control pressed, and a box of difference that reaches a row's or a card's edge is a press that moved the layout. Every rounded box's corners are cut out and enlarged eight times (`scripts/corners.R`), in both appearances: a sharp corner is a few pixels and does not show in a picture of the whole window. Typing is checked with real keys: a script's step that calls the editor directly skips the window's key path, and a window can take every such step while no key reaches it. A key posted to the copy's own process (`CGEvent.postToPid` on the Mac) stays in the copy and goes the whole way. Then go round again: what is out of line, louder than it needs to be, or not consistent with its neighbors is fixed and shot again, until nothing is left to change. A page that reads well but breaks a rule here is not done.
