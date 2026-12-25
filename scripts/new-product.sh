#!/bin/sh
# A new product from template/: copied to a folder of its own, with every
# name Starter has made the product's.
#
#   scripts/new-product.sh <folder> <Name> <bundle id> <owner/repo> [--files]
#   scripts/new-product.sh ../tabflip Tabflip com.alkalinesoftware.tabflip alkaline-software/tabflip
#
# <Name> is the app's name as a person reads it (one word, a capital
# first). The crates become <name>-core and <name>-app, the binary <Name>,
# the data folder ~/.alkaline/<name>, the environment's variables <NAME>_*, the
# Velopack pack id AlkalineSoftware.<Name>. The vendored crates are copied
# as they are. The folder must not exist yet.
#
# --files is for a product that shows files (docs/components.md, Showing
# files): it keeps file-core, file-view and the engines under them, which any
# other is made without.
set -eu

files=
[ "${5:-}" = --files ] && files=1
[ $# -eq 4 ] || [ -n "$files" ] || { sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }
dest=$1 Name=$2 bundle=$3 repo=$4
case $Name in [A-Z][A-Za-z0-9]*) ;; *) echo "new-product: the name is one word with a capital first: $Name" >&2; exit 2;; esac
[ -e "$dest" ] && { echo "new-product: $dest exists already" >&2; exit 1; }

name=$(printf %s "$Name" | tr '[:upper:]' '[:lower:]')
NAME=$(printf %s "$Name" | tr '[:lower:]' '[:upper:]')
here=$(cd "$(dirname "$0")/.." && pwd)

mkdir -p "$dest"
(cd "$here/template" && tar cf - --exclude ./target --exclude ./dist --exclude .DS_Store .) | (cd "$dest" && tar xf -)
cd "$dest"

# Names in paths first, deepest first, then in the text of every file but
# the vendored crates and pictures.
find . -depth -name '*starter*' ! -path './vendor/*' | while read -r p; do
    mv "$p" "$(dirname "$p")/$(basename "$p" | sed "s/starter/$name/g")"
done
# Only the files that have the name: the icons are thousands that do not.
LC_ALL=C grep -rlIi starter . --exclude-dir=vendor --exclude-dir=.git | while read -r f; do
    LC_ALL=C sed -i.bak \
        -e "s#com\.alkalinesoftware\.starter#$bundle#g" \
        -e "s#alkaline-software/starter#$repo#g" \
        -e "s/AlkalineSoftware\.Starter/AlkalineSoftware.$Name/g" \
        -e "s/Starter/$Name/g" -e "s/starter/$name/g" -e "s/STARTER/$NAME/g" "$f"
    rm -f "$f.bak"
done

# What shows files, taken out whole: the two crates, the engines they are
# built on and the lines that name either. Cargo then drops from the lock what
# nothing asks for any more, and moves nothing that is left.
if [ -z "$files" ]; then
    rm -rf crates/file-core crates/file-view crates/copilot
    for v in vendor/*/; do
        case $(basename "$v") in block|gpui|gpui-component) ;; *) rm -rf "$v";; esac
    done
    awk '
        /^# files: begin/ { off = 1 }
        !off { print }
        /^# files: end/ { off = 0 }
    ' Cargo.toml | sed -e 's/, "crates\/copilot", "crates\/file-core", "crates\/file-view"//' > Cargo.toml.new
    mv Cargo.toml.new Cargo.toml
    cargo metadata --offline --format-version 1 > /dev/null 2>&1 || cargo metadata --format-version 1 > /dev/null
fi

git init -q
echo "made $dest: $Name ($bundle, $repo)"
echo "next: cargo test --locked -p $name-core -p $name-app -p file-browser -p icons -p cursors${files:+ -p copilot -p file-core -p file-view}, then draw the icon (scripts/icon/icon.html) and run scripts/make-icon.sh, and Rscript scripts/licenses.R for the notices"
