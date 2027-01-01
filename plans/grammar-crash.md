# A fetched language's colors kill the app

Found on January 1, 2027, and not begun. In the released Emaki 0.9.0 on a Mac, a press on the pill that colors code in a fetched language kills the app, and it is killed again at every launch after. It is mended with Emaki's next release. Sekai 0.3.0 and Onyx 1.2.1 were released with the same code and the same signing.

## Rows

In `records/todo.csv`, found with `Rscript scripts/records.R todo plans/grammar-crash.md`:

- A fetched language's colors kill the app

## What is so now

- **The cause.** A fetched grammar is WebAssembly. wasmtime (36.0.25) makes it into machine code as the app runs and marks that memory executable with `mprotect`. The release is signed with the hardened runtime (`--options runtime`), and nothing in its entitlements allows such code, so macOS kills the process as the code is first run.
- **The crash reports say so:** `SIGKILL (Code Signature Invalid)`, `CODESIGNING`, code 2, Invalid Page, the topmost frame in no binary. The first was at the press, the later ones on the thread `grammars`, a second or two after launch.
- **Why it does not open again.** The pack stays on the disk, and `install_here()` (`crates/file-view/src/grammars.rs`) compiles every pack that is there at launch.
- **Why no check met it.** A dev build and one signed ad hoc have no hardened runtime. Only a build signed with the Developer ID shows it.
- **Which products.** Emaki's and Sekai's entitlements have `com.apple.security.device.audio-input` alone. Onyx's have the iCloud container's, and without a provisioning profile it is signed with none. The template is signed with none. All four have the code. The crash was seen in Emaki alone; in Sekai and Onyx it is read from the code and the signature, and was not tried.

## Until it is mended

An app that does not open is opened again by moving its fetched languages away, with the app's own folder in place of `emaki`:

```
mv ~/.alkaline/emaki/grammars ~/.alkaline/emaki/grammars.bak
```

The pill is not pressed again before the mended version, which fetches the language anew. `grammars.bak` can then go.

## What is to be made, in order

1. **The entitlement,** in each product's `.entitlements`, and the template's signing given a file with it:

   ```xml
   <key>com.apple.security.cs.allow-unsigned-executable-memory</key>
   <true/>
   ```

   `com.apple.security.cs.allow-jit` alone does not do: it is for memory asked for with `MAP_JIT`, which this wasmtime does not use. Onyx needs the key on both of its ways of signing, with the profile and without. The price is a weaker hardened runtime for the whole process. wasmtime's interpreter, Pulley, would need no such key and would color more slowly; whether it can be used here was not looked into.
2. **A guard at launch.** Nothing in the process can catch a SIGKILL, so it is a mark on the disk: `install()` writes one for the language before it compiles and takes it away after, whether it went well or gave an error. A mark still there at launch means the app died there, and the language is left out. `grammar_check` asks the mark too, or opening a file of the language kills the app again. The mark holds the app's version, and another version tries again. Quitting midway leaves a mark as well, so the person can ask for the language again by hand.
3. **The release stops without the key:** `scripts/release-mac.sh` reads the entitlements of what it signed, and `docs/release.md` has a step that fetches a language in the signed app and opens the app again.
4. **The standards:** the rule and its reason in `docs/grammars.md` and `docs/workflow.md`, the code in `template/`, a row in `records/faults.csv`.

## When it is done

In each product, with a build signed with the Developer ID:

1. `codesign -d --entitlements - <the app>` shows the key.
2. The pill is pressed, the colors come, and the app lives.
3. The app is quit and opened again, and the file still has its colors.
4. A `grammars` folder left by the version before is there at the first launch, and the app opens.
5. The package is notarized.
6. With a mark put there by hand, the language is left out at launch and can be asked for again.

## For the release notes

Someone whose Emaki no longer opens cannot update from inside it. The notes of the mended version say to download it by hand, or to move the folder away first.
