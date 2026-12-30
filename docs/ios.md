# iPhone and iPad

Only for a product the person has said goes to the App Store for an iPhone and an iPad. The person decides it once, at any point in the product's life, often after the product has run on a computer for a while; until then this doc is not read, and the template's own process is the whole process. From the decision on it holds for every round: the product gets an iPhone target and a `docs/ios.md` of its own, written from this one; its `AGENTS.md` says that what a person sees is looked at on an iPhone and an iPad too and gets a row for the files of theirs; and each release sends the App Store's version from the tagged commit.

How a product goes to an iPhone and an iPad: what it adds to the template, what is set up once, how it is built and run in a simulator and on a device, what differs under a finger and what is gated, how it is checked, and how a version goes to the App Store and through its review. The template builds for macOS, Windows and Linux and has no iPhone target, so the product adds what follows.

## Rules

- **The same app, not a second one.** gpui has a backend for iOS (`gpui_ios`: UIKit, Metal, Core Text) from the same repository and revision as the rest of gpui. The product builds for `aarch64-apple-ios`, and `aarch64-apple-ios-sim` for a simulator, from the same crates, with what cannot be done there gated with what happens instead, as for any system (`docs/platforms.md`).
- **The backend is carried in `vendor/`**, `vendor/gpui/crates/gpui_platform_ios`, in the template and patched in by a product that has an iPhone's version (`[patch.crates-io]`), each change marked `(Studio addition.)` and listed in `vendor/gpui/UPSTREAM.md`. It needs changes: its display link asked for 60 frames on a 120 Hz screen, and its frames waited on the layer for a drawable, sleeping out the rest of each frame once one fell behind (a `CAMetalDisplayLink` a window brings the drawable with the frame).
- **Every per-system call has a body for iOS** in `sys.rs`, and the release check type-checks `aarch64-apple-ios` with everything else, so a line that builds only on a Mac is found before a tag.
- **What is gated is gated in the manifests too.** A dependency nothing on a phone uses (a typesetter, a document writer) is a dependency off iOS alone, so it is not compiled or carried there; a stand-in file under the same module name gives the window what it calls.
- **No face of the system's is asked for by name** on iOS as a run's family. gpui there cannot read the traits Core Text gives the system's named faces (Optima, Helvetica, PingFang SC): it skips each, falls back to its own last face (`.ZedSans`, which is IBM Plex Sans), and where one passes its check core-text unwraps a trait that is not a number and panics. So the product carries the faces it sets, IBM Plex Sans among them, and names a system face only in a fallback cascade, which Core Text reads itself.
- **Nothing on the window's thread reads a file that may not be on the device.** A file in iCloud may be there by its name alone, and its first read waits for the network, a second and more on a phone. Whether a file's contents are there is one `lstat` (the `SF_DATALESS` flag); what is not is asked for (`startDownloadingUbiquitousItem`) and read off the thread.
- **The download stays under 200 MB** (The size, below): nothing large is built into the executable.
- **A build's number is taken once for a version.** The commit count makes a new one at every commit; a second upload of the same version needs a commit of its own.
- **Nothing goes to review without the person's word**, and nothing is uploaded that has not been tried on a device first.

## What a product adds

| file | what it is |
|---|---|
| `vendor/gpui_ios/` | the backend, carried (Rules) |
| `ios/Info.plist` | the whole of it, since no packager writes one from a Cargo manifest: gpui's scene delegate (`GPUIIosSceneDelegate`), the launch screen as a color, the orientations, `CADisableMinimumFrameDurationOnPhone` (the screen's own pace on an iPhone), the device families (iPhone and iPad), the languages, Files' access to the app's Documents (`UIFileSharingEnabled`, `LSSupportsOpeningDocumentsInPlace`), the iCloud container when there is one, and `ITSAppUsesNonExemptEncryption` false, so no upload asks about export compliance |
| `ios/<Product>.entitlements` | the iCloud container, the Mac's own, so what is kept there is on every device |
| `ios/PrivacyInfo.xcprivacy` | the privacy manifest: no tracking, nothing collected, and the reasons for the APIs Apple asks reasons for (a file's dates, the time since the system started) |
| `ios/Assets.xcassets` | the app icon, one 1024 square with no alpha channel, and the launch color, light and dark, compiled by `actool` |
| `ios/store/<locale>/` | the store's words a language: the name, the line under it, the description, the keywords, the promotional text, the support and privacy pages, and from the second version the release notes |
| `scripts/ios-bundle.sh` | the bundle: the executable, the plist with the version and the build's number written in, the manifest and the compiled catalog |
| `scripts/ios-app.sh` | the bundle installed in a simulator (signed by nobody) or on a device (signed for development), and started with the probe's variables handed on |
| `scripts/release-ios.sh` | the bundle signed for the store, zipped as an `.ipa`, checked and uploaded by `altool` with the App Store Connect API key |
| `scripts/store-ios.R` | the store's page written through the App Store Connect API (Each version, below) |
| `scripts/store-shots.R` | the store's pictures taken in simulators of its own |
| `.cargo/config.toml` | `IPHONEOS_DEPLOYMENT_TARGET`, the oldest system, for the compiler and every C dependency's build; the bundle script writes the same as `MinimumOSVersion` |

## One-time setup

### On the Mac

- Xcode with the iOS platform and its simulators (`xcodebuild -downloadPlatform iOS` when a new Xcode comes without them). From Xcode 27 the simulators' window is DeviceHub, in Xcode's own folder, where Simulator.app was; nothing needs it open, since every script drives a simulator from the command line.
- `rustup target add aarch64-apple-ios aarch64-apple-ios-sim`.
- XcodeGen (`brew install xcodegen`), for a UI test that gives the app real touches (Checking, below).
- R's `httr2`, `jose`, `openssl` and `jsonlite` for the store's API, and `png` for the pictures.

### In the developer account

At developer.apple.com, Certificates, Identifiers & Profiles, with the team that signs the Mac's release: the Mac's app and the iPhone's are one App ID. An account of a person shows the person's name as the store's seller; a company's name there takes an organization's account, with a legal entity and a D-U-N-S number.

1. **The App ID**, explicit, the bundle identifier the Mac's app has, with iCloud on and the product's iCloud container assigned to it, when it keeps files there.
2. **Two certificates**, which Xcode makes (Settings, Apple Accounts, the team, Manage Certificates): Apple Development and Apple Distribution.
3. **Each device a build is tried on** (Devices, +), by its UDID, which `xcrun devicectl list devices` gives with the device joined. A new phone with an old one's name is a second row: compare the UDIDs. A hundred iPhones a year may be registered; Disable takes one out of new profiles.
4. **A development profile** (iOS App Development) for the App ID, the development certificate and the devices, with no Macs and Offline support No (it then lasts a year). A device added later needs the profile made again.
5. **A store profile** (App Store Connect, under Distribution) for the App ID and the distribution certificate.

The profiles are kept outside the repository, in `~/Library/MobileDevice/Provisioning Profiles/`, where the scripts look for them by name, with a variable to name another.

### In App Store Connect

1. **The app's record** (Apps, +, New App): iOS, the bundle identifier, a SKU (a label for the account's own reports, shown to no one) and a name. The store takes a name once across every country, so a short name is often taken; the record's name may carry a word more (by the studio, a word of what it is), while the name under the icon is the bundle's own and need not be unique.
2. **An API key** (Users and Access, Integrations, App Store Connect API, Team Keys) with the App Manager role. Its `.p8` file is offered once: it goes in `~/.appstoreconnect/private_keys/AuthKey_<key id>.p8`, where `altool` looks, and the key's ID and the Issuer ID in the shell's profile as `ASC_KEY_ID` and `ASC_ISSUER_ID`, never in the repository. An agent's shell does not read `~/.zshrc`, so the scripts that need them run through `zsh -ic`.
3. **What the API sets once**, kept from a version to the next: the category, the age rating's answers, the content rights, the price, the countries, and the notes for the reviewer (whether an account is needed; what to press first). Mainland China wants a filing number and the European Union's countries a trader's status declared under the Digital Services Act; a product with neither leaves them out of its countries, and the banners App Store Connect shows about them block nothing elsewhere.
4. **What the API does not take**, set by the person on the app's page:
   - App Privacy: a product that collects nothing answers "No, we do not collect data from this app" and publishes it, with the privacy page's address (a `PRIVACY.md` on the default branch).
   - App Review Information, on the version's page: the contact's name, phone and email, and Sign-in required off for a product with no account.
   - Pricing and Availability: iPhone and iPad Apps on Apple Silicon Macs off for a product that has its own Mac app, or Mac users find the iPad copy beside it; Apple Vision Pro off until the product has been tried there. Both are on for a new record.
   - The release of a version, at the foot of its page: as it is, a version goes on the store once approved; by hand, the person chooses the day.

### The device

A device takes a development build only when it is registered and named in the profile, and with Developer Mode on (Settings, Privacy & Security, Developer Mode, offered there once a build has been sent to it; the device restarts and asks to confirm once unlocked). A build is installed and starts only while the device is unlocked.

## Building and running

```
cargo build -p <app> --target aarch64-apple-ios-sim && scripts/ios-app.sh "iPhone 17 Pro"
cargo build --release -p <app> --target aarch64-apple-ios && scripts/ios-app.sh --device
```

A simulator's build is signed by nobody, under the dev build's own identifier, and keeps its files in the app's own folder. A device takes the release build, signed for development under the product's own identifier, so it stands where the store's copy would, with the person's files: the debug build is too slow in the hand to say anything, and nothing on a device is a probe's to change. A simulator for a device or a system the Mac does not list yet is made once (`xcrun simctl create <name> <device type> <runtime>`, the two from `xcrun simctl list devicetypes` and `runtimes`).

## What differs there

Each was met, and each is the product's to handle; a product's `docs/ios.md` says how it does.

- **The window is the whole screen**, and the system keeps parts of it: the status bar, the home indicator, the sides of a turned phone, and the keyboard while it is out (`window.insets()`). The window's parts are laid out in what is left, and anything that measures the window reads that room, never `viewport_size()`. A page that covers the window carries its ground past the room, under the status bar and the home indicator.
- **The system's parts wear the product's appearance**: the window's `overrideUserInterfaceStyle` is the product's Light or Dark, set before the system's appearance is read, so the keyboard and the edit menu follow a dark product on a light phone.
- **The app's own folder moves** when the app is updated or restored (a new id in its path): every path kept is read against the folder of this launch. Settings go in `Library/Application Support/<Product>`, backed up and not shown in Files.
- **No folder panel and one folder**: the app's own Documents, which Files shows as On My iPhone, or its iCloud container. A choice of folder is not offered.
- **A watcher that holds a descriptor a file runs out**: an app may hold a few hundred. One a folder, listing it again when it changes, and every folder listed again when the app comes to the front, since a file written in place changes no folder.
- **The trash** is `NSFileManager.trashItem`, which has one only for the app's Documents and iCloud.
- **The keyboard comes out only for a handler that says it takes text and how long its text is** (`accepts_text_input`, `text_length_utf16`): a handler missing either shows a caret and no keyboard. A text kept from typing says no, so a page being read brings no keyboard out, and focus is given to words only by a press in them. gpui's default turns off correction, capitals and suggestions; a field of words turns them on.
- **gpui acts on a touch only once it knows what it is**, a tap at the lift and a scroll at the first move, and draws no hover after a touch. So what a finger presses lays a light of its own a moment after the finger lands (90 ms, as the system's lists wait, so a finger that lands to scroll lights nothing), and the pointer gpui leaves where a tap ended is sent off the window, or a hover under it stays on and its tooltip with it.
- **A fling counts on after its scroller has stopped**, a second and more, and a touch while it counts stops the fling and is never a tap: a list flicked to its end took no press for that long. The scroll router says when an event moved nothing, and the window ends the fling there.
- **A press that rolls is a pan to gpui** (ten points), and a thumb stretched to a corner rolls. A pan begun on a thing a finger presses, over nothing that scrolls, and lifted within a short reach is pressed all the same.
- **Nothing is reached by a hover alone**: what a pointer's hover brings on a Mac comes there by what is selected, and what scrolls inside a page scrolls only once it is selected.
- **The system's glass is a view of UIKit's over gpui's layer**: gpui draws the window into one layer and cannot blur what is behind an element. Liquid Glass (`UIGlassEffect`, iOS 26 on) blurs what is under it, its own icons included, so a plate's icons are drawn by the system in the plate, and a plate holds icons, never words gpui sets; a field on glass is the system's own (`UITextField`). What gpui draws over a plate says so, or the plate shows through it. A plate on a row that scrolls is not clipped by gpui's scroll, so it stays gpui's own drawing there.
- **A finger held still is the right button**, so every menu a right click opens is there; words are selected as the system's text views select them, with its loupe, handles and edit menu.
- **The swipe from the left edge goes back**, the page going with the finger and the one under it in sight, since everyone on an iPhone means back by it; what else might come from that side (a drawer) has a button. A page with nothing over it claims no swipe.
- **The edge swipe** sends every step to where it began, and what claimed it has moved by the second: the steps after the first are heard by the window.
- **A hand's sizes**: type made for a pointer is small in a hand, so on an iPhone and an iPad the sidebar, the menus, the settings and the sheets take 13 points to 16 and everything of theirs in proportion, a row 40 high and a menu's 44. A window narrower than 720 is one column.
- **The person's name is not given to an app** on an iPhone; a Mac's copy can leave it in the iCloud container, outside what iCloud Drive shows.

## Checking

A simulator is booted and driven from the command line, with no window on the person's screen: the probe's variables go through `ios-app.sh` (simctl hands a variable on as `SIMCTL_CHILD_<name>`), a picture is `xcrun simctl io <simulator> screenshot <file>`, and the app's own picture of itself does not show the system's glass. The probe's steps for a finger go into gpui as the screen's touches do: a tap, a pan, a hold, the edge swipe, a roll, and typing by UIKit's `insertText:`. They skip UIKit, so the glass under a finger, the system's edit menu and loupe and the keyboard's own keys are checked by a UI test (an XcodeGen project built once) whose XCTest touches go the whole way a finger does. Look at an iPhone and an iPad both, each in its states, and a small iPhone on an older system (an iPhone SE: 375 points wide, a home button, 60 frames). A device says what a simulator cannot, a simulator running on the Mac's processor and disk: speed in the hand, iCloud, a real finger. A trace written to a file (a UI test's app has no console) times each frame there.

## Each version

From the commit the Mac's release is tagged at, with the same number, before the compiled files are deleted:

1. **The device's build, tried on the device**: it opens, a document shows, it takes typing.
2. **Uploaded**: `release-ios.sh --upload` through `zsh -ic`. `altool` prints lines about `SSZipArchive` and a resume file on the way; the last lines say whether it was sent. Apple processes the build in a few minutes to half an hour, and its email says when, or what is wrong.
3. **The pictures**, when what they show has changed: the two sizes the store asks for are an iPhone's 1320 by 2868 (`APP_IPHONE_67`) and an iPad's 2064 by 2752 (`APP_IPAD_PRO_3GEN_129`), taken in simulators of those devices on a sample made for them, in the first language, at 9:41. Their taps are places in points, so a change of sizes moves them: every picture is looked at before it is sent.
4. **The page**: `store-ios.R` writes the version being prepared (its number, a version not yet out renamed to it), the newest build of it Apple has finished, the words of each language and the pictures; it runs again without harm, and stops while Apple has not finished a build.
5. **Review, on the person's word**: `store-ios.R --submit`. Waiting for Review, In Review, then Pending Developer Release or Ready for Distribution; half of apps are reviewed within a day and nine in ten within two, and the version is on the store a few hours after. A question or a rejection comes by email and under App Review on the app's page. `--withdraw` takes a version out of review so a new build can be chosen for it.

## The size

Apple's limit for a download over a phone's network is 200 MB, counted on the package as Apple sends it: the executable encrypted, which no longer compresses, and the rest compressed. Anything built into the executable counts whole: faces for Chinese alone are about 90 MB. So the app carries only what a new install uses and fetches the rest when asked (`docs/fonts.md`). Apple's email after an upload says the size when a build is past the limit.

## When something fails

- **Every launch panics at the first word**: a face of the system's was asked for by name, or IBM Plex Sans left the carried faces (Rules).
- **The device refuses the build**: Developer Mode is off, or the device is not in the profile.
- **The build installs and does not start**: the device is locked.
- **The upload is refused for its build number**: that number was taken for the version; commit, or set the number higher.
- **The scripts say the API key's variables are not set** while they are in `~/.zshrc`: run them through `zsh -ic`.
- **Apple's email says the build is over 200 MB for a phone's network**: something large went into the executable.
- **A crash notice on the Mac names the product after a simulator's run**: the simulator's copy, stopped by a probe; not the Mac's.
