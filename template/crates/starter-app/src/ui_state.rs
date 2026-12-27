//! What the window remembers between launches: its bounds, whether the
//! sidebar was open, the page showing. `<home>/state/ui.json`, written
//! when any of it changes (the bounds at most every two seconds), at
//! quit, and when the window's close button closes it: on Windows and
//! Linux closing the last window ends the app without a quit's save. It is
//! held in memory and written away from the window's thread, and the app's
//! end waits for the write (`finish`). An unreadable file means defaults,
//! never a refusal to start.

use std::sync::{Condvar, Mutex, MutexGuard};
use std::time::Duration;

use serde::{Deserialize, Serialize};
use starter_core::paths;

/// The window's bounds as `window.window_bounds()` gives them, never
/// `bounds()`: on Windows `bounds()` starts under the title bar while a
/// window is opened at a place with its frame above it, so a window
/// saved by `bounds()` opened half a title bar lower at each launch.
#[derive(Debug, Clone, Copy, Default, Serialize, Deserialize, PartialEq)]
pub struct Rect {
    pub x: f32,
    pub y: f32,
    pub w: f32,
    pub h: f32,
}

#[derive(Debug, Clone, Default, Serialize, Deserialize, PartialEq)]
#[serde(default)]
pub struct UiState {
    pub window: Option<Rect>,
    pub sidebar_open: Option<bool>,
    /// The settings' section last shown, where they open again.
    pub settings_section: Option<String>,
    /// What the file browser remembers: its view, its columns, its places.
    pub browser: file_browser::Kept,
}

/// The file; under test one of its own, away from the person's.
fn file() -> std::path::PathBuf {
    if cfg!(test) {
        return std::env::temp_dir().join(format!("starter-ui-state-{}", std::process::id())).join("ui.json");
    }
    paths::state_dir().join("ui.json")
}

/// What is remembered, as it is now, and how far its file is behind it.
struct Held {
    now: Option<UiState>,
    /// How many times it changed, and which of them the file has.
    changed: u64,
    written: u64,
    writing: bool,
    /// The last write failed: the same state is written when it is next
    /// saved.
    failed: bool,
}

static HELD: Mutex<Held> = Mutex::new(Held { now: None, changed: 0, written: 0, writing: false, failed: false });
static DONE: Condvar = Condvar::new();

fn held() -> MutexGuard<'static, Held> {
    HELD.lock().unwrap_or_else(|e| e.into_inner())
}

/// Waits for what is still to be written, a few seconds at most: wherever
/// the app ends, since a thread at work ends with it.
pub fn finish() {
    let _ = DONE.wait_timeout_while(held(), Duration::from_secs(3), |h| h.writing);
}

impl UiState {
    pub fn load() -> Self {
        held().now.get_or_insert_with(|| paths::read_as(&file())).clone()
    }

    /// Kept at once, and written by a thread of its own: a write waits for
    /// the disk to have it whole, and most come with a press that sets
    /// something moving. What the file says already is not written again,
    /// and of several changes one on the other the last is.
    pub fn save(&self) {
        let mut h = held();
        if h.now.as_ref() == Some(self) && !h.failed {
            return;
        }
        h.now = Some(self.clone());
        h.changed += 1;
        if std::mem::replace(&mut h.writing, true) {
            return;
        }
        drop(h);
        std::thread::spawn(write);
    }
}

/// The last state written, and again while it has changed meanwhile.
fn write() {
    loop {
        let (now, change) = {
            let mut h = held();
            if h.written == h.changed {
                h.writing = false;
                DONE.notify_all();
                return;
            }
            (h.now.clone().unwrap_or_default(), h.changed)
        };
        let done = serde_json::to_value(&now).map_err(std::io::Error::other).and_then(|v| paths::write_json(&file(), &v));
        if let Err(e) = &done {
            eprintln!("starter: ui.json: {e}");
        }
        let mut h = held();
        (h.written, h.failed) = (change, done.is_err());
    }
}

#[cfg(test)]
mod tests {
    use super::{file, finish, UiState};

    /// What is saved is what is read next, whatever the file has yet; once
    /// waited for, the file has the last of it. The same again is no write,
    /// and one that failed is written at the next save.
    #[test]
    fn what_is_remembered_is_written_away_from_the_window() {
        let at = |n: u32| UiState { sidebar_open: Some(n % 2 == 0), settings_section: Some(n.to_string()), ..UiState::default() };
        let dir = file().parent().unwrap().to_path_buf();
        let _ = std::fs::remove_dir_all(&dir);
        let on_disk = || starter_core::paths::read_as::<UiState>(&file());
        assert_eq!(UiState::load(), UiState::default());
        for n in 1..=50 {
            at(n).save();
            assert_eq!(UiState::load(), at(n));
        }
        finish();
        assert_eq!(on_disk(), at(50));

        std::fs::remove_file(file()).unwrap();
        at(50).save();
        finish();
        assert!(!file().exists(), "the same is not written again");

        // A file where the folder should be: the disk takes nothing.
        std::fs::remove_dir_all(&dir).unwrap();
        std::fs::write(&dir, "").unwrap();
        at(51).save();
        finish();
        assert_eq!(UiState::load(), at(51));
        std::fs::remove_file(&dir).unwrap();
        at(51).save();
        finish();
        assert_eq!(on_disk(), at(51));
        std::fs::remove_dir_all(&dir).unwrap();
    }
}
