# Running it

The dev build, the relaunch after a change, and the clean-up after a release.

```
cargo test -p starter-core -p starter-app -p file-browser -p icons -p cursors
cargo build -p starter-app && scripts/dev-app.sh
```

One dev build at a time. After a change to the app, build it and run `scripts/relaunch.sh` as the last command.
