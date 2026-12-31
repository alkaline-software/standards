# Workflow

How an Alkaline Software product is built, run while it is made, and released on three systems: the rules, the assets a release carries, the scripts, the dev build, the disk image, the update inside the app, signing, the stores, and what went wrong before. The steps themselves, command by command, are the template's `docs/release.md`, which a new product carries as its own, and the scripts are in `template/scripts/`. The lessons at the end are why each guard is there: a release went wrong without it.

## Rules

- **Everything is built and tested on the studio's Mac.** The dev build, the tests, a release's builds, its signing and its publishing: all of it here, and nothing waits for GitHub. The Mac has 14 cores and 64 GB; a runner GitHub lends for a Mac has 3 and 7 GB, is waited for when there are few, and took 2 to 3 hours and more over a link the Mac did in minutes. What the Mac cannot build natively it builds in a virtual machine or a container on it. `rust.yml` and `release.yml` stay for a stranger's pull request and for a day with no such Mac, and run by hand.
- **A virtual machine is lent memory for a build, and gives it back.** Linking a large product whole takes up to 37 GB, and a machine short of that builds from the disk. The person's machines stay at 16 GB, since the Mac has 64 and one takes what it is given for as long as it runs. For a release each is raised to 48, one at a time and with the other shut down, then shut down and set back, whatever came of the build (Emaki's `scripts/release-vm.sh`). The machines are there for this work alone, so one that is running is shut down first, as its own Shut Down does, and nobody is asked. (The owner's decision, December 30, 2026.)
- **A step that makes the person wait, or does a thing twice, is said the first time it is met,** with the faster way beside it, whatever the document says to do. Until December 30, 2026 every release built its Mac images twice, once here and once on GitHub, waited for the second and threw it away. Each session followed the steps as written, and none told the person, who asked more than once why it took so long. A written step is there to be questioned: before waiting on anything more than a few minutes, ask what the wait buys, and whether the thing is here already.
- **A release is a tag.** A `v*` tag names the commit a release is built from. `release-publish.sh` makes the GitHub Release from this Mac's installers as a **draft**, checks what arrived, and makes it public; `releases/latest`, which the app's own update check follows, names only published releases. A release left as a draft is not out.
- **The version lives in one file**, the workspace `Cargo.toml`, and the tag must agree with it; `release-check.sh` refuses otherwise. `Cargo.lock` is refreshed after a bump and committed with it, since a release is built with `--locked`.
- **The changelog is the release's notes** (`docs/docs.md`, The changelog). `release-check.sh` refuses a version with no section.
- **Everything a tag will be held to is checked before it is pushed** (`scripts/release-check.sh`): the version, the changelog section, the notary credential, a lock that builds `--locked`, a clean tree, no tag of that name yet, every test of the workspace (the core's once more with Windows' one-megabyte stack), the build, and the Windows type check. It writes down the commit that passed, and `release-publish.sh` publishes no other.
- **Where a product is published, its tests run before the tag.** On the Mac for all of them; on Windows and Linux in the virtual machines, for a product with installers there. A product published for the Mac alone is type-checked for Windows and tested nowhere else; `gh workflow run rust --ref <branch>` runs its tests on every system before it is published for another.
- **The installers are tried on the other systems before the release is public**, in VMs, from the files that will be uploaded (step 6).
- **Stable asset names.** Each installer is attached under a name that never changes, so `releases/latest/download/<name>` stays valid and the app fetches its own update without an API.
- **Nothing personal is in the repository.** The scripts find the signing identity in the keychain and the notary credential in a keychain profile, or take them from the environment.
- **The Mac images on a release are signed with the Developer ID, notarized and stapled.** A release published with ad-hoc images is one macOS refuses after an update.
- **A release ends with nothing compiled left.** `target/` and `dist/` are deleted (`scripts/release-clean.sh`), the installed copy is the only bundle on the disk, and the dev build hands over to it.
- **A release ends with the virtual machines emptied,** every product's, one published for the Mac alone too. `release-clean.sh` runs `scripts/vm-clean.R`, which deletes the installers tried there, the builds, the trash and the system's old updates and restore points, and the machines' snapshots, and gives the room back to the Mac: a machine's disk grows with what is written in it and never shrinks by itself, and the two had come to 225 GB. The machines hold nothing of the person's. The system, the installed app and the build tools stay. The script is the same in every product. (The owner's decision, December 30, 2026.)
- **A tool installed for the work stays if the work will want it again.** A toolchain, a command, a package or a browser fetched to build, test or measure is left in place when a later session would fetch it again, and what it is for and how it is had is written in the doc whose step needs it. What is taken away is what served once: a second copy of a tool already here, a toolchain another project's own files asked for and no product builds with, a scratch checkout. The reply says what was installed and what was left.
- **A fault seen on the way is mended,** though nobody asked for it and it is outside the task. It may be met anywhere: in a picture, a log, a test, the code read for something else, a figure that is larger than it should be. A picture taken to check one thing shows others: a word cut, two controls that meet, a color wrong, a line of the log that says error. Whoever sees it mends it in the same piece of work, though it has nothing to do with the task, and then looks for the same fault in the other pages, languages and appearances, since the one seen is seldom the only one: a title that nearly met its buttons in French had buttons past the window's edge in Spanish. The reply says what was found and mended. Only what would change how the product is meant to work, or would need another product's code, is asked about first. A fault that is reported and left is met again by a person.
- **A page is designed on what a person has, not on a sample that flatters it.** Before it is called done it is looked at holding: nothing, one thing, and hundreds; a name longer than its line; something empty; a picture very tall, very wide, tiny, and one that cannot be read; a kind of file with no look; words that are a table, a list or code; and each beside the others, at the least and the widest window. Such a sample is made with the page and kept with its probes. Onyx's front page was shown on seven tidy pictures, and broke on the first real vault. And what is asked of one part is asked of all of it: the person names the fault they saw, and the page they go to next has its like.
- **What writes a person's files is audited before it is shared.** Six readers of the code, one to a kind of file, each with a copy of the app that a script drives, found 102 faults in a day in code that had passed its tests and been looked at in a hundred pictures (December 24, 2026). What found them: doing what a person does with a sample of each kind and comparing the saved file with the first, byte by byte outside the change; the rules of the sister products gone through one by one; gestures from other hands (a drag over cells, a word composed, ⌘S during a save, another app in front); files from other programs, other systems and other years. Do it again when a kind of file is added, and before another product takes the code.
- **A large piece of work is shared out, and one session conducts it** (Work shared out). What goes to one pair of hands is what one can finish without waiting for another.
- **Nothing a file has is lost without a word.** What a reader passes over is written back as it was; where it cannot be, the save asks for another name and says why. A reader's warning is never dropped, a save never answers done for a write that was not done, and an untouched part of a file is the same bytes after a save (`docs/components.md`, Showing files, and the crates' own docs).
- **One copy of a menu bar app runs at a time.** A copy opened while another runs, release or dev, asks it to quit and makes it a few seconds on; the one opened last stays. Two would each take the key.

## Work shared out

Several agents at once, for work that falls into parts: a review of every kind of file, a library moved up beside a feature, the same change in five products. A thing done in a few steps, or whose parts wait for each other, is one session's.

- **The conductor does first what every part rests on** (a rule, a shared function, one kind done as the example), and writes it down. Shared out before that, each part makes its own.
- **Each part has files of its own**, named in its brief, and no file is in two. A change it needs in another's it asks for in its report. Words tables and documents are the exception: lines are added there, and none of another's moved.
- **Each works in a copy of the repository**, made with `cp -Rc <product> <scratch>/<part>`, which takes no room on a Mac's disk and brings the compiled files along. Never in the person's own folder, and never two in one copy. Each has a home of its own for its probes (`<APP>_HOME`).
- **No part commits, pushes, relaunches the app or writes in the to-do list.** It gives its changes as a patch against the commit it began from.
- **The brief says**: the aim, the files, what to read first, what is settled already, how to look at the window, the checks that have to pass, and the form of the report. A finding is looked at in the running app before it is called one, and mended in the same part.
- **As many at once as the machine builds for**: four or five on 14 cores, each with `CARGO_BUILD_JOBS=3`, so the person can still use it.
- **The person's Mac is left as it was.** A part ends every process it started, stand-ins and their children too, by their process ids, and says so in its report. The conductor looks for itself before the last word: the processes whose parent is gone (`ps -axo pid,ppid,etime,command`), the Dock, the menu bar and the windows.
- **The conductor takes the patches in one at a time**, reads each, builds and runs every test after the last, and looks at the window itself. A part's word that a thing works is not the check.

## The assets

| asset | built by | signed |
|---|---|---|
| `<App>-mac-arm64.dmg`, `<App>-mac-x64.dmg` | the signer's Mac | Developer ID, notarized, stapled |
| `<App>-windows-x64-setup.exe`, `<App>-windows-arm64-setup.exe` | a Windows VM (Velopack) | Azure Artifact Signing once its secrets are set |
| `<pack id>-<version>-win-<arch>-full.nupkg`, `releases.win-<arch>.json` | a Windows VM (Velopack) | the package and the feed a Windows copy updates itself from |
| `<App>-linux-x64.AppImage`, `<App>-linux-arm64.AppImage` | a Linux VM | n/a |
| `<App>-linux-x64.deb`, `<App>-linux-arm64.deb` | a Linux VM | n/a |

Every one is needed: each installer is a first install and the update for one kind of copy (`update.rs` picks by system, chip and how the copy was installed), and the `.nupkg` and its feed are how a Velopack copy updates. The Windows feed and package carry the version and are found through the feed, whose own name is stable. The Microsoft Store's `.msix` and the snaps are not on the release; they go to their stores.

## The repository

What a product's repository carries for this, as the template has it:

| Piece | What it is |
|---|---|
| `Cargo.toml` | the workspace; `[workspace.package] version` is the one version |
| `CHANGELOG.md` | one section per release, newest first; the release page shows it |
| `docs/release.md` | the steps in order, with the commands, and the product's own lessons |
| `.github/workflows/rust.yml` | the tests and an app build for a pull request, and by hand, on `macos-latest`, `windows-latest`, `windows-11-arm`, `ubuntu-24.04` and `ubuntu-24.04-arm`; the core's home folders pointed at the runner's temp |
| `.github/workflows/release.yml` | by hand on a tag, for when no signer's Mac is at hand: one package job per installer, then a draft release with the installers under their stable names |
| `scripts/dev-app.sh` | the build in `target/debug` as an app bundle of its own (`docs/platforms.md`, macOS) |
| `scripts/relaunch.sh` | quit the dev build and start the new one once the agent's turn is over (`--installed` starts the one in `/Applications`) |
| `scripts/make-icon.sh`, `scripts/icon/` | the app icon rendered from its page at every size (`docs/design.md`, The app icon) |
| `scripts/make-readme-gif.sh`, `scripts/readme/` | the README's moving picture rendered from its drawing, at `.github/readme.gif` (`docs/design.md`, The README's picture) |
| `scripts/dmg/background.py`, `background.png` | the disk image's background (below) |
| `scripts/splash/` | the Windows installer's splash |
| `scripts/windows-msix.ps1`, `scripts/windows-store-assets.py` | the Microsoft Store's package and its tiles |
| `scripts/linux-snap.sh` | the snap, from a Linux build |
| `scripts/release-check.sh` | everything a tag will be held to, checked before it is pushed |
| `scripts/release-notes.sh` | one release's section of the changelog, as the release page will show it; fails with no section |
| `scripts/release-mac.sh` | package, sign, lay out the disk image, notarize, staple |
| `scripts/release-publish.sh` | the installers in `dist/` onto a draft, held to GitHub's checksums, and the draft published |
| `scripts/release-install.sh` | the release put into `/Applications` beside the old copy, whose files are kept while it runs |
| `scripts/release-clean.sh` | the end of a release: `target/` and `dist/` gone, the virtual machines emptied, one bundle left, the dev build handed over |
| `scripts/vm-clean.R` | the virtual machines emptied of what releases left in them, their room given back to the Mac; run by `release-clean.sh`, and by hand at any time |
| `crates/<app>-core/src/update.rs` | the newest version, the installer, and putting it in place (below) |

## The dev build

- **One dev build at a time.** Two copies share the app's home folder and both write what the window remembers. The installed copy beside it is expected; a second dev build is a mistake. A probe copy has a home of its own (`docs/structure.md`, Probing).
- **After a change to the app, build it and relaunch it** (`cargo build -p <app>-app`, then `scripts/relaunch.sh`) as the last command of the task, without being asked. The script returns at once and does the swap some seconds after the agent's turn is over, so the person can read the reply first. A change to documents alone needs no relaunch.
- **An agent working inside the app is the app's child.** Quitting the app ends the agent's session, so nothing quits it by hand (`pkill`); the relaunch script waits while the session is busy.

## Each release

The template's `docs/release.md` has each step's commands. In short, and why each is there:

1. **Bump the version** in `Cargo.toml` and in the lock's entries for the two crates, by hand, since a release is built `--locked` and Cargo left to itself fetches gpui again (When something fails).
2. **Write the changelog section**, which is the release's notes. A release that changes what the README's picture shows draws the picture again in the same pass (`docs/design.md`, The README's picture), and one whose dependencies, faces or icons changed gathers the notices again (`scripts/licenses.R`).
3. **Keep the display on and run `release-check.sh`.** The notary credential is out of reach while the screen is locked, and the check holds the commit to everything the tag will be held to, so a tag is not redone for a mistake a minute's check finds.
4. **Push and tag.** The branch is pushed and `main` fast-forwarded to it, then the tag. The tests ran in step 3, on the commit tagged.
5. **Build, sign and notarize the Mac images**, from the tagged commit, both chips in one `cargo build` with two `--target`s: the last step of each runs on one core, so the two take the time of one. A product published for Windows and Linux builds theirs in the VMs at the same time.
6. **Install and run the installers on Windows and Linux**, in VMs, since nothing else installs what a person downloads.
7. **Publish with `release-publish.sh`**, which puts the installers on a draft, holds each to the checksum GitHub has for it, and makes the draft public.
8. **Install the release build** with `release-install.sh`: beside the old bundle and renamed into place, never copied over a running app, and a running app's old files are kept until the next install. Deleted under it, the system no longer knows the copy that runs, and every app that reads or moves windows is refused at its window.
9. **Delete the compiled files and empty the virtual machines** with `release-clean.sh`, every time, without being asked. A product the person has sent to the App Store sends its iPhone's and iPad's build from the same commit before this (`docs/ios.md`, Each version).
10. **Go back to `main`**, with what was written after the tag merged into it, so the next piece of work begins from there (`docs/git.md`, Ending).

Redoing a release under the same tag deletes the release and the tag on both sides and repeats from step 3 with the new commit.

## The disk image

The Mac installer is a disk image the person opens and drags from, laid out so that the first sight says what to do.

- **The window** is 660 by 420 points: the app icon at the left (165, 260), the Applications link at the right (495, 260), both at 128 points, over a background that says "Drag <App> to Applications" with an arrow between them. The volume is named `<App> vX.Y.Z`.
- **The background** is `scripts/dmg/background.png`, 1320 by 840 at 144 dpi (the window at 2x), drawn by `scripts/dmg/background.py` with Pillow: the words in LXGW WenKai Medium, auto-sized to 85% of the width, in the ink on the app's page color, and the arrow in the product's accent, its shaft ending at the arrowhead's base so it does not poke through. The PNG is committed; the script runs only when the picture changes.
- **The layout** is Finder's. `release-mac.sh` makes a read-write image, mounts it, and has Finder (by AppleScript) set the window's bounds, icon view, icon size, background and the two positions, then converts it to a compressed read-only image. Only Finder writes a `.DS_Store` Finder honors, so the layout is not generated offline. Housekeeping items (`.background`, `.fseventsd`, `.Trashes`, `.DS_Store`) are placed far outside the window. This works on the GitHub macOS runners too.
- **The bundle** inside is signed with the Developer ID and the hardened runtime (`--options runtime --timestamp`, `--deep` for helpers), the image signed after it, then notarized and stapled.

## The update inside the app

A product keeps itself current from the release's stable asset names, with no API and no server of the studio's own.

- **The newest version** is the tag `releases/latest` redirects to, asked once a day while Check automatically is on and whenever the button is pressed. Drafts are not seen. The check runs off the main thread; a product with no HTTPS client in it asks through `curl`, which every Mac has.
- **One button in one place.** Updates has a button that is "Check for updates" until a check finds something and "Update to x" after, filled with the accent, and beside the row's name a note of what a check the person asked for found, or that the daily check could not reach GitHub, or a link to the new version's "Release notes". Nothing is fetched or installed without that press. The daily check says nothing beside the name; the rail's section wears a dot while a newer version waits.
- **The download** goes to the app's cache folder under its stable asset name, reporting bytes so far and the total when known, which the row says beside its name as "Downloading… {p}%", then "Installing… <App> restarts by itself." while it is put in place; a download that ends short of the total is discarded.
- **On a Mac:** the image is mounted at a mount point of the app's own, `<App>.app` copied out beside the running bundle with `ditto` (which keeps the signature and the attributes), the running bundle moved aside and the copy renamed into its place (two renames, the first undone if the second fails), the old one deleted; then the app quits, and a shell of its own, waiting on the old process's pid and not on a length of time, opens the new bundle once it has ended. Never two at once: opened beside the old one, the new app was a second app to the Dock.
- **On Windows:** a Velopack copy reads its architecture's feed (`releases.win-<arch>.json` from `releases/latest/download`), fetches the package it names and starts Velopack's updater, which waits for the app to quit, puts the package in place and opens it. A copy from an older installer fetches the new `Setup.exe` and starts it.
- **On Linux:** an AppImage is replaced in place (`APPIMAGE` names the running file) and started again; a `.deb` install has apt install the new `.deb` behind the system's password prompt (`pkexec`), then starts the new binary.
- **A store's copy never updates itself** (the Microsoft Store's, known by its `WindowsApps` folder; a snap, by `SNAP`), and shows no Updates.
- **What can go wrong is said in the row**, in plain words ("The update did not go through: …"), and the button comes back.
- **A trial short of the relaunch:** the core's CLI (`<app>-core --try-update <version> <copy of the bundle>`) does the download and the swap on a throwaway copy, and on Windows `<APP>_UPDATE_FEED` names a feed of one's own, so the steps can be checked without replacing the installed app.

## Signing in CI

For a release with no signer's Mac at hand. `release.yml`, run by hand on the tag, signs and notarizes the Mac images on the runner when five repository secrets exist (the Developer ID certificate as a base64 `.p12` and its passphrase, the Apple ID, an app-specific password and the team ID); what is left is taking the draft public. Without them its images are ad-hoc signed and are not published.

## Signing on Windows

SmartScreen stops an unsigned installer with "Windows protected your PC". `release.yml` has `vpk` sign the app, Velopack's programs and `Setup.exe` with Azure Artifact Signing when its secrets exist, and leaves them unsigned otherwise; the template's `docs/release.md` says how to set it up. A new certificate still meets SmartScreen's warning until downloads build its reputation; the same identity across releases keeps what was built. The client secret expires within two years.

## The stores

- **The App Store** takes an iPhone's and an iPad's build, with its page and review written through its API (`docs/ios.md`). Only for a product the person has said goes there, from that decision on. One with its own Mac app keeps the iPad copy off Macs there.
- **The Mac App Store** is the person's choice for each product. Its sandbox confines a shell and every folder the person has not opened through the app, and a product there leaves out its own update; a product sold from GitHub's releases alone does neither.
- **The Microsoft Store** signs what it sells, so its copy never meets SmartScreen, and updates it. Every release run keeps an `.msix` an architecture once the Store's identity is set; it is submitted by hand. It asks for `runFullTrust` and `unvirtualizedResources`, so a shell or a tool started in the app installs into the real AppData.
- **The Snap Store** installs with no warning, where App Center warns "Potentially unsafe" about every `.deb` opened from a file, whoever made it, and snapd keeps it current. Classic confinement is asked for on the snapcraft forum (days to weeks), since a product that runs the person's shell or reads their files in their home cannot be strict. Once its credentials are a secret, every release run uploads both snaps.

## When something fails

Every failure met while cutting a release gets a line in the product's `docs/release.md` once it is solved, with what would have caught it, and the steps are changed so it is caught before the tag next time. The ones met so far, worth carrying into a new product:

- **gpui's build fails, or the lock names other commits, after a version bump**: the crates name gpui by its repository alone, and a member's new version lets Cargo re-resolve the members' dependencies and fetch gpui's newest commit, which need not build. The bump writes the new version in the lock's two entries by hand, and `git diff --stat Cargo.lock` shows only those lines.
- **A tag pushed with the tests still running** went red on another system (a file name's trailing dot, ignored on Windows): wait for the test workflow before tagging.
- **"API rate limit exceeded" from `gh`** (two products released together): GitHub allows an account 5,000 requests an hour, shared by every tool signed in to it (`gh`, each agent's session, GitHub Desktop), and `gh run watch` asks every 3 seconds unless told otherwise, several requests each time, so two releases watched at once spent the hour and publishing was refused until it reset. Step 4 in a product's `docs/release.md` watches once a minute (`--interval 60`); keep to one watcher a run, and a loop of your own that asks GitHub waits a minute between asks too. `gh api rate_limit` says what is left and does not count against it.
- **A line that compiles only on one platform** (something gated for Unix used everywhere): the Windows type check in `release-check.sh`.
- **A test passes on a Mac and fails on Windows** on a line end (`core.autocrlf`), a drive letter read as a host, or a stack overflow (one megabyte to a thread): `docs/platforms.md`, Windows.
- **Round after round of the test workflow for one release,** forty minutes each: the first failure hides the rest, and a runner is not the only Windows or Linux there is. After a large change the whole suite is run in the studio's VMs before the push (the source packed with `git ls-files | tar`, `cargo test --no-fail-fast`), the workflow has `--no-fail-fast` too, and `.gitattributes` has `* text=auto eol=lf`. A test that needs a face, a program or a name the system may not have asks for it first.
- **The window opened lower at each launch on Windows**, saved from the wrong bounds: step 6 closes and opens the window twice.
- **`hdiutil create` fails with "Resource busy"** on a machine that has just built, a GitHub runner most of all: try it five times, and without `-quiet`, which hid why a job stopped. If it still fails, re-run only that job (`gh run rerun <run-id> --failed`).
- **Finder "AppleEvent timed out (-1712)"** while laying the image out: macOS asked whether the terminal may control Finder and nobody answered. Allow it under Privacy & Security, Automation, and run again.
- **"No Keychain password item found for profile"** while the profile is in place: the Mac's screen is locked. The notary profile is in a keychain that opens only while the screen is unlocked, and a Mac that locks when the display sleeps loses it overnight, in an agent's session or anyone's, while builds and CI go on. It is not the sandbox. Keep the display on (step 3) and notarize while the person is at the Mac; `release-check.sh` asks the notary service before anything is built, so it is known before the tag.
- **"src refspec vX.Y.Z matches more than one"**: a branch has the tag's name; push the tag by its full name and name a release's branch apart from its tag.
- **Published with ad-hoc images** because step 7 was skipped: the app updated itself from them and macOS refused it. `release-publish.sh` refuses unless the images are notarized.
- **A release left as a draft**: the app's update check finds nothing, since `releases/latest` names only published releases. Step 7 is the release.
- **Two bundles on the disk** (`dist/`, a scratch folder, an old dev build in `target/debug`): Launchpad and Spotlight list each. The dev bundle lives in a `.noindex` folder, and step 9 removes the rest.
- **The release-clean script did not see the running dev build**: `pgrep` leaves out its own ancestors, and the app is an ancestor of the session that runs the script. Find it with `ps`.
- **"Node.js NN is deprecated" on a run**: an action is a major version behind; move `rust.yml` and `release.yml` together.
- **A grant bound to an old signature:** macOS binds an Accessibility grant to the app's code signature. An entry made for an earlier copy signed otherwise shows as on in System Settings and counts for nothing for the new copy, and switching it off and on changes nothing; only removing it and granting again works. Allow does that itself: `tccutil reset Accessibility <bundle id>` (no `sudo`; the bundle must be on disk) before the system's question.
- **A grant read once:** `AXIsProcessTrusted` answers a running process with its launch-time value, so a permission given while the app runs went unseen until a relaunch. Whether a permission is given is whether the thing it allows can be done, tried after the person's press and at each change the system reports.
