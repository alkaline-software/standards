# Git

How a piece of work on a product begins and ends in git: from `main` to a branch named for the version it will be, and back to `main` once that version is out. It is the same in every product. These standards themselves are worked on in `main`, with no versions.

## Rules

- **A plan makes no branch.** The person may want a thing thought through and written down, or may want it made. Where they have not said which, ask before the first git command. Where they said to begin, begin.
- **One branch is one version.** The branch's name says which version its work is to be released as, so the list of branches is the history of the releases. Plans change: the version or the words may turn out wrong, and the branch is renamed when the person says so. It is theirs to bring up, and never a question at the end of a task.
- **Nothing is left behind on a branch.** Work not committed or not pushed is on one computer alone, and is forgotten once another branch is in front of it.
- **A branch begins from `main` as GitHub has it.** One begun from an old `main` meets the missing commits at the release, when `main` no longer fast-forwards to it.
- **The person's word to begin covers the steps of Beginning, the push of the new branch among them, and their word to release covers the steps of Ending.** Any other commit or push waits for their word.

## Beginning

Once, on the computer at hand: the folder the repositories stand in has its `AGENTS.md`, a link into these standards. `Rscript scripts/studio.R --check`, run in the standards, says whether it is there. Where it is not, as on a new computer, tell the person, and make it with `Rscript scripts/studio.R` on their word.

For each product the work is in:

1. **See where it stands.** `git fetch --tags`, then `git status -sb` and `git branch -vv`.
   - On another branch than `main`: everything there is committed and pushed before it is left. Where something is not, say what it is and ask; it is never stashed, dropped or committed unasked. Where the branch's own version is not out yet, its work is unfinished: ask whether to go on in it. Then `git switch main`.
   - On `main` with changes not committed: say so. What belongs to the new work goes along to its branch; the rest is asked about.
2. **Bring `main` level with GitHub.** `git pull --ff-only`. `git status -sb` then says neither ahead nor behind. Where the two have parted, stop and say so.
3. **Find the version.** The latest is the highest tag, `git tag --list 'v*' --sort=-v:refname | head -1`, and `Cargo.toml` agrees with it.

   | The person says | What changes | From v1.2.3 |
   |---|---|---|
   | a small version (小版本) | the last number, one more | v1.2.4 |
   | a big version (大版本) | the middle number, one more, and the last back to 0 | v1.3.0 |

   The first number changes only when the person names the version themselves. Where they have not said small or big, tell it from the work: mended faults and small improvements are a small version, something new a person would notice is a big one. Ask where it could be either.
4. **Name the branch** `vX.Y.Z-<what it is about>`: one word or two, in kebab case, from the work itself (`v1.2.4-shared-vaults`). A vague one (`improvements`, `more-features`) tells nobody anything later. Where the work is not known, ask. The name is never the version alone: a branch and a tag of one name stop `git push` with "src refspec matches more than one".
5. **Make it, switch to it and push it.**

   ```
   git switch -c vX.Y.Z-<what it is about>
   git push -u origin HEAD
   ```

The reply says which branch each product is on. The version in `Cargo.toml` stays as it is until the release (`docs/workflow.md`, Each release).

## Ending

A piece of work ends when its version is released, by the product's own `docs/release.md`. `main` on GitHub is brought to the branch before the tag, in the step that pushes and tags, so the tag is on `main`. What is left comes last, once the release is out and the compiled files are deleted:

1. **The branch is whole.** `git status --short` prints nothing. What the release taught, written in a document after the tag, is committed too. Then `git push origin HEAD`.
2. **`main` has all of it, and is the branch in front.**

   ```
   branch=$(git branch --show-current)
   git switch main
   git pull --ff-only
   git merge "$branch"
   git push origin main
   ```

   The merge is a fast-forward, or has nothing to do. The commits it brings after the tag are documents alone: code goes out with a version.
3. **Look.** `git status -sb` says `## main...origin/main` and nothing else.

The branch stays, here and on GitHub.
